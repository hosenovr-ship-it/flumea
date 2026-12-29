import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'bottom_navigation.dart';
import 'flumea_navigation_controller.dart';
import 'services/flumea_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'flumea_localizations.dart';
import 'language_controller.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  static const Color navy = Color(0xFF102A4C);
  static const Color blue = Color(0xFF1976D2);
  static const Color green = Color(0xFF18B77A);
  static const Color lightBlue = Color(0xFFEAF4FF);
  static const Color lightGreen = Color(0xFFEAF9F2);
  static const Color lightYellow = Color(0xFFFFF8E8);
  final SupabaseClient _supabase = Supabase.instance.client;
  int _selectedPeriod = 0;
  bool _loading = true;
  bool _hasLoadedProgress = false;
  bool _refreshInFlight = false;
  String? _error;
  _ProgressData _data = _ProgressData.empty();
  List<double> _weekTrendValues = const <double>[];
  List<String> _weekTrendLabels = const <String>[];
  List<double> _monthTrendValues = const <double>[];
  List<String> _monthTrendLabels = const <String>[];
  List<double> _weekTaskValues = const <double>[];
  List<String> _weekTaskLabels = const <String>[];
  List<double> _monthTaskValues = const <double>[];
  List<String> _monthTaskLabels = const <String>[];

  @override
  void initState() {
    super.initState();
    FlumeaNavigationController.dataVersion.addListener(_handleSharedDataChange);
    FlumeaNavigationController.taskCompletion.addListener(_handleCompletionBroadcast);
    FlumeaNavigationController.habitCompletion.addListener(_handleCompletionBroadcast);
    _loadProgress();
  }

  void _handleSharedDataChange() {
    // Refresh progress only after a real task/habit/goal mutation.
    // Keep the currently rendered snapshot visible while the refresh runs.
    _loadProgress();
  }

  void _handleCompletionBroadcast() {
    // React to the optimistic completion event itself, not only to the later
    // database-mutation notification, so the progress tab stays in sync.
    _loadProgress();
  }

  @override
  void dispose() {
    FlumeaNavigationController.dataVersion.removeListener(_handleSharedDataChange);
    FlumeaNavigationController.taskCompletion.removeListener(_handleCompletionBroadcast);
    FlumeaNavigationController.habitCompletion.removeListener(_handleCompletionBroadcast);
    super.dispose();
  }

  Future<void> _loadProgress() async {
    if (!mounted || _refreshInFlight) return;
    _refreshInFlight = true;
    // Never block the page with a full-screen spinner. Cached/current values
    // remain visible while Supabase refreshes in the background.
    if (_loading) {
      setState(() => _loading = false);
    }

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        if (!mounted) return;
        setState(() {
          _data = _ProgressData.empty();
          _loading = false;
          _error = FlumeaLocalizations.of(context).text('login_required_progress');
        });
        return;
      }

      // Restore the latest same-day snapshot first so returning users see
      // their progress immediately while fresh data is fetched in background.
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = 'flumea_progress_cache_${user.id}_${_dateKey(_dateOnly(DateTime.now()))}';
      final cachedSnapshot = prefs.getString(cacheKey) ??
          prefs.getString('flumea_progress_cache_${user.id}_${FlumeaLanguageController.languageCode}_${_dateKey(_dateOnly(DateTime.now()))}');
      if (cachedSnapshot != null) {
        try {
          final cached = jsonDecode(cachedSnapshot) as Map<String, dynamic>;
          final cachedData = _progressDataFromJson(cached['data'] as Map<String, dynamic>);
          if (mounted) {
            setState(() {
              _data = cachedData;
              _weekTrendValues = _doubleList(cached['weekTrendValues']);
              _weekTrendLabels = _stringList(cached['weekTrendLabels']);
              _monthTrendValues = _doubleList(cached['monthTrendValues']);
              _monthTrendLabels = _stringList(cached['monthTrendLabels']);
              _weekTaskValues = _doubleList(cached['weekTaskValues']);
              _weekTaskLabels = _stringList(cached['weekTaskLabels']);
              _monthTaskValues = _doubleList(cached['monthTaskValues']);
              _monthTaskLabels = _stringList(cached['monthTaskLabels']);
              _loading = false;
              _hasLoadedProgress = true;
            });
          }
        } catch (cacheError) {
          debugPrint('FLUMEA progress cache ignored: $cacheError');
        }
      }

      // Load independent Supabase tables and local preferences together.
      // The previous sequential requests added one full network round-trip
      // for every table, which made this page noticeably slower to open.
      final results = await Future.wait<dynamic>([
        _safeSelect(
          table: 'habits',
          columns: 'id, name, created_at, completed, user_id',
          userId: user.id,
        ),
        _safeSelect(
          table: 'habit_logs',
          columns: 'id, habit_id, completed_date, completed, created_at, user_id',
          userId: user.id,
        ),
        _safeSelect(
          table: 'tasks',
          columns: 'id, title, completed, due_date, created_at, user_id, tag',
          userId: user.id,
        ),
        _safeSelect(
          table: 'goals',
          columns: 'id, title, description, target_date, completed, created_at, user_id',
          userId: user.id,
        ),
      ]);

      final habits = results[0] as List<Map<String, dynamic>>;
      final habitLogs = results[1] as List<Map<String, dynamic>>;
      final tasks = results[2] as List<Map<String, dynamic>>;
      final goals = results[3] as List<Map<String, dynamic>>;

      // Merge locally saved daily states in one pass. Using a keyed override
      // map avoids repeatedly scanning the complete history for each record.
      final localPrefix = 'flumea_habit_done_${user.id}_';
      final todayKey = _dateKey(_dateOnly(DateTime.now()));
      final todayLocalStates = <String, bool>{};
      final localOverrides = <String, bool>{};
      final localKeyPattern = RegExp(r'^(.+)_([0-9]{4}-[0-9]{2}-[0-9]{2})$');

      for (final habit in habits) {
        final habitId = habit['id']?.toString();
        if (habitId == null || habitId.isEmpty) continue;
        final localValue = prefs.getBool('$localPrefix${habitId}_$todayKey') ?? false;
        todayLocalStates[habitId] = localValue;
        habit['completed'] = localValue;
        localOverrides['$habitId|$todayKey'] = localValue;
      }

      for (final key in prefs.getKeys()) {
        if (!key.startsWith(localPrefix)) continue;
        final localValue = prefs.getBool(key);
        if (localValue == null) continue;
        final match = localKeyPattern.firstMatch(key.substring(localPrefix.length));
        if (match == null) continue;
        final habitId = match.group(1)!;
        final dateKey = match.group(2)!;
        localOverrides['$habitId|$dateKey'] = localValue;
      }

      DateTime? logDate(Map<String, dynamic> log) =>
          _readDate(log['completed_date']) ?? _readDate(log['created_at']);

      habitLogs.removeWhere((log) {
        final habitId = log['habit_id']?.toString();
        final date = logDate(log);
        return habitId != null && date != null &&
            localOverrides.containsKey('$habitId|${_dateKey(date)}');
      });

      for (final entry in localOverrides.entries) {
        if (!entry.value) continue;
        final separator = entry.key.lastIndexOf('|');
        final habitId = entry.key.substring(0, separator);
        final dateKey = entry.key.substring(separator + 1);
        habitLogs.add({
          'id': 'local_${habitId}_$dateKey',
          'habit_id': habitId,
          'completed_date': dateKey,
          'completed': true,
          'created_at': dateKey,
          'user_id': user.id,
        });
      }

      final data = _buildProgressData(
        habits: habits,
        habitLogs: habitLogs,
        tasks: tasks,
        goals: goals,
      );

      // احفظ بيانات الشهر كاملة بشكل مستقل عن محدد اليوم/الأسبوع/الشهر.
      // تبقى كل نقطة مبنية على سجلات العادات الفعلية، مع إظهار كل أيام الشهر.
      final todayForMonth = _dateOnly(DateTime.now());
      final monthStart = DateTime(todayForMonth.year, todayForMonth.month, 1);
      final monthEnd = DateTime(todayForMonth.year, todayForMonth.month + 1, 0);
      final todayForTrend = _dateOnly(DateTime.now());
      final weekStart = todayForTrend.subtract(const Duration(days: 6));
      final todayFallbackIds = todayLocalStates.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toSet();
      final weekTrend = _buildTrendData(
        habits: habits,
        habitLogs: habitLogs,
        range: _DateRange(weekStart, todayForTrend),
        fallbackTodayIds: todayFallbackIds,
      );
      final monthTrend = _buildTrendData(
        habits: habits,
        habitLogs: habitLogs,
        range: _DateRange(monthStart, monthEnd),
        fallbackTodayIds: todayFallbackIds,
      );
      final weekTasksTrend = _buildTaskTrendData(
        tasks,
        _DateRange(weekStart, todayForTrend),
      );
      final monthTasksTrend = _buildTaskTrendData(
        tasks,
        _DateRange(monthStart, monthEnd),
      );

      if (!mounted) return;
      setState(() {
        _data = data;
        _weekTrendValues = weekTrend.values;
        _weekTrendLabels = weekTrend.labels;
        _monthTrendValues = monthTrend.values;
        _monthTrendLabels = monthTrend.labels;
        _weekTaskValues = weekTasksTrend.values;
        _weekTaskLabels = weekTasksTrend.labels;
        _monthTaskValues = monthTasksTrend.values;
        _monthTaskLabels = monthTasksTrend.labels;
        _loading = false;
        _hasLoadedProgress = true;
      });

      // Persist a compact local snapshot for instant rendering on next visit.
      final snapshot = <String, dynamic>{
        'data': _progressDataToJson(data),
        'weekTrendValues': weekTrend.values,
        'weekTrendLabels': weekTrend.labels,
        'monthTrendValues': monthTrend.values,
        'monthTrendLabels': monthTrend.labels,
        'weekTaskValues': weekTasksTrend.values,
        'weekTaskLabels': weekTasksTrend.labels,
        'monthTaskValues': monthTasksTrend.values,
        'monthTaskLabels': monthTasksTrend.labels,
      };
      await prefs.setString(cacheKey, jsonEncode(snapshot));

      await _maybeNotifyAchievement(data);
    } catch (e) {
      if (!mounted) return;
      final hadUsableSnapshot = _hasLoadedProgress;
      setState(() {
        _loading = false;
        _hasLoadedProgress = true;
        // If the network is temporarily unavailable, keep the cached values
        // visible instead of replacing a useful page with empty statistics.
        if (!hadUsableSnapshot) _data = _ProgressData.empty();
        _error = null;
      });
      debugPrint('FLUMEA progress refresh failed: $e');
    } finally {
      _refreshInFlight = false;
    }
  }

  List<double> _doubleList(dynamic value) => value is List
      ? value.map((item) => (item as num).toDouble()).toList()
      : const <double>[];

  List<String> _stringList(dynamic value) => value is List
      ? value.map((item) => item.toString()).toList()
      : const <String>[];

  Map<String, dynamic> _progressDataToJson(_ProgressData data) => {
        'activityDays': data.activityDays,
        'completedHabitLogs': data.completedHabitLogs,
        'goalsInProgress': data.goalsInProgress,
        'dailyRate': data.dailyRate,
        'chartValues': data.chartValues,
        'chartNames': data.chartNames,
        'trendValues': data.trendValues,
        'trendLabels': data.trendLabels,
        'periodLabel': data.periodLabel,
        'improvement': data.improvement,
        'improvementLabel': data.improvementLabel,
        'achievements': data.achievements
            .map((item) => {'title': item.title, 'subtitle': item.subtitle})
            .toList(),
        'timeSummary': {
          'totalTasks': data.timeSummary.totalTasks,
          'completedTasks': data.timeSummary.completedTasks,
          'inProgressTasks': data.timeSummary.inProgressTasks,
          'unfinishedTasks': data.timeSummary.unfinishedTasks,
          'topTags': data.timeSummary.topTags
              .map((entry) => {'name': entry.key, 'count': entry.value})
              .toList(),
        },
      };

  _ProgressData _progressDataFromJson(Map<String, dynamic> json) {
    final achievementItems = (json['achievements'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => _AchievementData(
              Icons.auto_awesome_rounded,
              green,
              item['title']?.toString() ?? '',
              item['subtitle']?.toString() ?? '',
            ))
        .toList();
    final summary = Map<String, dynamic>.from(json['timeSummary'] as Map? ?? const {});
    final tags = (summary['topTags'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => MapEntry(item['name']?.toString() ?? '', (item['count'] as num?)?.toInt() ?? 0))
        .toList();
    return _ProgressData(
      activityDays: (json['activityDays'] as num?)?.toInt() ?? 0,
      completedHabitLogs: (json['completedHabitLogs'] as num?)?.toInt() ?? 0,
      goalsInProgress: (json['goalsInProgress'] as num?)?.toInt() ?? 0,
      dailyRate: (json['dailyRate'] as num?)?.toDouble() ?? 0,
      chartValues: _doubleList(json['chartValues']),
      chartNames: _stringList(json['chartNames']),
      trendValues: _doubleList(json['trendValues']),
      trendLabels: _stringList(json['trendLabels']),
      periodLabel: json['periodLabel']?.toString() ?? '',
      improvement: (json['improvement'] as num?)?.toDouble() ?? 0,
      improvementLabel: json['improvementLabel']?.toString() ?? '',
      achievements: achievementItems,
      timeSummary: _TimeSummary(
        totalTasks: (summary['totalTasks'] as num?)?.toInt() ?? 0,
        completedTasks: (summary['completedTasks'] as num?)?.toInt() ?? 0,
        inProgressTasks: (summary['inProgressTasks'] as num?)?.toInt() ?? 0,
        unfinishedTasks: (summary['unfinishedTasks'] as num?)?.toInt() ?? 0,
        topTags: tags,
      ),
    );
  }

  Future<void> _maybeNotifyAchievement(_ProgressData data) async {
    if (data.achievements.isEmpty) return;

    final achievement = data.achievements.first;
    if (achievement.title == FlumeaLocalizations.of(context).text('start_tracking_achievements')) return;

    final prefs = await SharedPreferences.getInstance();
    final today = _dateKey(DateTime.now());
    final key = 'flumea_progress_notification_$today';
    final fingerprint = '${achievement.title}|${achievement.subtitle}';

    if (prefs.getString(key) == fingerprint) return;

    final shown = await FlumeaNotificationService.instance.show(
      title: FlumeaLocalizations.of(context).text('new_achievement'),
      body: achievement.title,
      type: FlumeaNotificationType.achievement,
      requestPermission: false,
    );

    if (shown) {
      await prefs.setString(key, fingerprint);
    }
  }

  Future<List<Map<String, dynamic>>> _safeSelect({
    required String table,
    required String columns,
    required String userId,
  }) async {
    try {
      // The progress page only displays today, the last 7 days, and this
      // month (plus the immediately preceding period for comparison).
      // Restrict large history tables on the server instead of downloading
      // every record and filtering it on the device.
      final now = DateTime.now();
      final rangeStart = _dateKey(DateTime(now.year, now.month - 1, 1));
      final rangeEnd = _dateKey(DateTime(now.year, now.month + 1, 1));

      var query = _supabase.from(table).select(columns).eq('user_id', userId);
      if (table == 'habit_logs') {
        query = query.or(
          'and(completed_date.gte.$rangeStart,completed_date.lt.$rangeEnd),'
          'and(created_at.gte.$rangeStart,created_at.lt.$rangeEnd)',
        );
      } else if (table == 'tasks') {
        query = query.or(
          'and(due_date.gte.$rangeStart,due_date.lt.$rangeEnd),'
          'and(due_date.is.null,created_at.gte.$rangeStart,created_at.lt.$rangeEnd)',
        );
      }

      final response = await query;
      return _asMaps(response);
    } catch (_) {
      // إذا فشل جدول واحد، لا نمنع بقية صفحة التقدم من الظهور.
      return <Map<String, dynamic>>[];
    }
  }

  List<Map<String, dynamic>> _asMaps(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return <Map<String, dynamic>>[];
  }

  _ProgressData _buildProgressData({
    required List<Map<String, dynamic>> habits,
    required List<Map<String, dynamic>> habitLogs,
    required List<Map<String, dynamic>> tasks,
    required List<Map<String, dynamic>> goals,
  }) {
    final range = _periodRange(_selectedPeriod);
    final previous = _previousPeriodRange(_selectedPeriod);

    final periodLogs = habitLogs.where((log) {
      final date =
          _readDate(log['completed_date']) ?? _readDate(log['created_at']);
      return date != null &&
          !date.isBefore(range.start) &&
          !date.isAfter(range.end) &&
          _asBool(log['completed']);
    }).toList();

    final periodAllTasks = tasks.where((task) {
      final date = _readDate(task['due_date']) ?? _readDate(task['created_at']);
      return date != null &&
          !date.isBefore(range.start) &&
          !date.isAfter(range.end);
    }).toList();

    final periodTasks = periodAllTasks
        .where((task) => _asBool(task['completed']))
        .toList();

    // الصفحة الرئيسية تعتمد على قيمة completed الموجودة في habits،
    // بينما habit_logs يسجل إكمال كل يوم. نستخدم المصدرين معًا حتى
    // تبقى صفحة التقدم متطابقة مع الصفحة الرئيسية حتى لو لم يوجد log.
    final today = _dateOnly(DateTime.now());

    final completedTodayFromLogs = <String>{};
    for (final log in habitLogs) {
      final date =
          _readDate(log['completed_date']) ?? _readDate(log['created_at']);
      final id = log['habit_id']?.toString();
      if (id != null &&
          date != null &&
          _dateOnly(date) == today &&
          _asBool(log['completed'])) {
        completedTodayFromLogs.add(id);
      }
    }

    // لا نستخدم habits.completed كبديل لحالة اليوم؛ هذا العمود قديم ودائم،
    // بينما شاشة الخطة تعتمد حالة مستقلة لكل يوم. نستخدم سجلات اليوم الفعلية فقط.
    final completedTodayIds = <String>{...completedTodayFromLogs};

    final availableHabitsToday = habits.where((habit) {
      final created = _readDate(habit['created_at']);
      return created == null || !created.isAfter(today);
    }).length;

    final todayCompletedCount = completedTodayIds.length;

    // في اليوم نعرض عدد العادات المكتملة فعليًا، وفي الفترات الأطول
    // نعرض عدد سجلات الإكمال الفريدة (عادة + تاريخ) حتى لا نكرر نفس السجل.
    int completedHabitCount;
    if (_selectedPeriod == 0) {
      completedHabitCount = todayCompletedCount;
    } else {
      final uniqueHabitDays = <String>{};
      for (final log in periodLogs) {
        final habitId = log['habit_id']?.toString();
        final date =
            _readDate(log['completed_date']) ?? _readDate(log['created_at']);
        if (habitId != null && date != null) {
          uniqueHabitDays.add('${habitId}_${_dateKey(date)}');
        }
      }

      completedHabitCount = uniqueHabitDays.length;
    }

    final activityDates = <String>{};
    for (final log in periodLogs) {
      final date =
          _readDate(log['completed_date']) ?? _readDate(log['created_at']);
      if (date != null) activityDates.add(_dateKey(date));
    }
    for (final task in periodTasks) {
      final date = _readDate(task['due_date']) ?? _readDate(task['created_at']);
      if (date != null) activityDates.add(_dateKey(date));
    }
    if (todayCompletedCount > 0 &&
        !today.isBefore(range.start) &&
        !today.isAfter(range.end)) {
      activityDates.add(_dateKey(today));
    }

    final goalsInProgress =
        goals.where((goal) => !_asBool(goal['completed'])).length;

    final dailyRate = availableHabitsToday == 0
        ? 0.0
        : (todayCompletedCount / availableHabitsToday)
            .clamp(0.0, 1.0)
            .toDouble();

    final chart = _buildHabitChart(habits, periodLogs, range);

    final currentRate = _periodCompletionRate(
      habits: habits,
      logs: habitLogs,
      start: range.start,
      end: range.end,
      fallbackTodayIds: completedTodayIds,
    );

    final previousRate = _periodCompletionRate(
      habits: habits,
      logs: habitLogs,
      start: previous.start,
      end: previous.end,
      fallbackTodayIds: const <String>{},
    );

    double improvement = 0;
    if (previousRate > 0) {
      improvement = ((currentRate - previousRate) / previousRate) * 100;
    } else if (currentRate > 0) {
      improvement = 100;
    }

    final trend = _buildTrendData(
      habits: habits,
      habitLogs: habitLogs,
      range: range,
      fallbackTodayIds: completedTodayIds,
    );

    return _ProgressData(
      activityDays: activityDates.length,
      completedHabitLogs: completedHabitCount,
      goalsInProgress: goalsInProgress,
      dailyRate: dailyRate,
      chartValues: chart.values,
      chartNames: chart.names,
      trendValues: trend.values,
      trendLabels: trend.labels,
      periodLabel: _periodLabel(_selectedPeriod),
      improvement: improvement,
      improvementLabel: previousRate == 0 && currentRate == 0
          ? FlumeaLocalizations.of(context).text('not_enough_comparison_data')
          : FlumeaLocalizations.of(context).text('compared_to_previous_period'),
      achievements: _buildAchievements(
        habitLogs: habitLogs,
        tasks: tasks,
        goals: goals,
        habits: habits,
        completedTodayIds: completedTodayIds,
      ),
      timeSummary: _buildTimeSummary(periodAllTasks, periodTasks),
    );
  }

  double _periodCompletionRate({
    required List<Map<String, dynamic>> habits,
    required List<Map<String, dynamic>> logs,
    required DateTime start,
    required DateTime end,
    required Set<String> fallbackTodayIds,
  }) {
    if (habits.isEmpty) return 0;

    final availableHabits = habits.where((habit) {
      final created = _readDate(habit['created_at']);
      return created == null || !created.isAfter(end);
    }).length;

    if (availableHabits == 0) return 0;

    final uniqueCompletions = <String>{};
    for (final log in logs) {
      if (!_asBool(log['completed'])) continue;
      final habitId = log['habit_id']?.toString();
      final date =
          _readDate(log['completed_date']) ?? _readDate(log['created_at']);
      if (habitId == null ||
          date == null ||
          date.isBefore(start) ||
          date.isAfter(end)) {
        continue;
      }
      uniqueCompletions.add('${habitId}_${_dateKey(date)}');
    }

    if (start == _dateOnly(DateTime.now()) &&
        end == _dateOnly(DateTime.now())) {
      for (final id in fallbackTodayIds) {
        uniqueCompletions.add('${id}_${_dateKey(start)}');
      }
    }

    final possible = _daysBetween(start, end) * availableHabits;
    if (possible <= 0) return 0;
    return (uniqueCompletions.length / possible).clamp(0.0, 1.0).toDouble();
  }

  _TrendData _buildTrendData({
    required List<Map<String, dynamic>> habits,
    required List<Map<String, dynamic>> habitLogs,
    required _DateRange range,
    required Set<String> fallbackTodayIds,
  }) {
    if (range.start == range.end) {
      final value = _dailyCompletionRate(
        date: range.start,
        habits: habits,
        habitLogs: habitLogs,
        fallbackTodayIds: fallbackTodayIds,
      );
      return _TrendData(
        values: [value],
        labels: [FlumeaLocalizations.of(context).text('today')],
      );
    }

    final totalDays = _daysBetween(range.start, range.end);

    // نستخدم يومًا حقيقيًا لكل نقطة حتى يكون الرسم مطابقًا للفترة:
    // الأسبوع = 7 أيام، والشهر = جميع الأيام المنقضية من الشهر.
    final pointCount = totalDays;
    final values = <double>[];
    final labels = <String>[];

    for (int i = 0; i < pointCount; i++) {
      final date = range.start.add(Duration(days: i));
      final value = _dailyCompletionRate(
        date: date,
        habits: habits,
        habitLogs: habitLogs,
        fallbackTodayIds: date == _dateOnly(DateTime.now())
            ? fallbackTodayIds
            : const <String>{},
      );
      values.add(value);
      labels.add(totalDays > 7 ? '${date.day}' : _shortArabicDate(date));
    }

    if (values.isEmpty) {
      values.add(0);
      labels.add(_shortArabicDate(range.start));
    }

    return _TrendData(values: values, labels: labels);
  }

  _TrendData _buildTaskTrendData(
    List<Map<String, dynamic>> tasks,
    _DateRange range,
  ) {
    final totalDays = _daysBetween(range.start, range.end);
    final completedByDay = List<int>.filled(totalDays, 0);
    final totalByDay = List<int>.filled(totalDays, 0);
    final labels = <String>[];
    final dayIndexes = <String, int>{};

    for (int i = 0; i < totalDays; i++) {
      final date = range.start.add(Duration(days: i));
      dayIndexes[_dateKey(date)] = i;
      labels.add(totalDays > 7 ? '${date.day}' : _shortArabicDate(date));
    }

    // The schema has no completion timestamp, so group each task by due_date,
    // falling back to created_at. Show a daily completion rate, not raw counts.
    for (final task in tasks) {
      final date = _readDate(task['due_date']) ?? _readDate(task['created_at']);
      if (date == null) continue;
      final index = dayIndexes[_dateKey(date)];
      if (index == null) continue;
      totalByDay[index] += 1;
      if (_asBool(task['completed'])) completedByDay[index] += 1;
    }

    final values = List<double>.generate(totalDays, (index) {
      if (totalByDay[index] == 0) return 0.0;
      return completedByDay[index] / totalByDay[index];
    });
    return _TrendData(values: values, labels: labels);
  }

  double _dailyCompletionRate({
    required DateTime date,
    required List<Map<String, dynamic>> habits,
    required List<Map<String, dynamic>> habitLogs,
    required Set<String> fallbackTodayIds,
  }) {
    final day = _dateOnly(date);
    final available = habits.where((habit) {
      final created = _readDate(habit['created_at']);
      return created == null || !created.isAfter(day);
    }).length;

    if (available == 0) return 0;

    final completed = <String>{};
    for (final log in habitLogs) {
      if (!_asBool(log['completed'])) continue;
      final habitId = log['habit_id']?.toString();
      final logDate =
          _readDate(log['completed_date']) ?? _readDate(log['created_at']);
      if (habitId != null && logDate != null && _dateOnly(logDate) == day) {
        completed.add(habitId);
      }
    }

    if (day == _dateOnly(DateTime.now())) {
      completed.addAll(fallbackTodayIds);
    }

    return (completed.length / available).clamp(0.0, 1.0).toDouble();
  }

  String _shortArabicDate(DateTime date) {
    return '${date.day}/${date.month}';
  }

  // Translate built-in Arabic habit names at display time. Custom names are
  // preserved because they are user-created content.
  String _localizedHabitDisplayName(String source) {
    final value = source.trim();
    if (value.isEmpty) return value;

    const translations = <String, Map<String, String>>{
      'دراسة': {'en':'Study','es':'Estudiar','fr':'Étudier','de':'Lernen','tr':'Ders çalış','pt':'Estudar','zh':'学习','hi':'पढ़ाई','ja':'勉強','ru':'Учёба'},
      'رياضة': {'en':'Exercise','es':'Ejercicio','fr':'Exercice','de':'Sport','tr':'Egzersiz','pt':'Exercício','zh':'运动','hi':'व्यायाम','ja':'運動','ru':'Тренировка'},
      'ماء': {'en':'Water','es':'Agua','fr':'Eau','de':'Wasser','tr':'Su','pt':'Água','zh':'喝水','hi':'पानी','ja':'水','ru':'Вода'},
      'اكل': {'en':'Eat','es':'Comer','fr':'Manger','de':'Essen','tr':'Yemek','pt':'Comer','zh':'饮食','hi':'खाना','ja':'食事','ru':'Питание'},
      'أكل': {'en':'Eat','es':'Comer','fr':'Manger','de':'Essen','tr':'Yemek','pt':'Comer','zh':'饮食','hi':'खाना','ja':'食事','ru':'Питание'},
      'نوم': {'en':'Sleep','es':'Dormir','fr':'Dormir','de':'Schlafen','tr':'Uyku','pt':'Dormir','zh':'睡眠','hi':'नींद','ja':'睡眠','ru':'Сон'},
      'قراءة': {'en':'Reading','es':'Lectura','fr':'Lecture','de':'Lesen','tr':'Okuma','pt':'Leitura','zh':'阅读','hi':'पढ़ना','ja':'読書','ru':'Чтение'},
      'تأمل': {'en':'Meditation','es':'Meditación','fr':'Méditation','de':'Meditation','tr':'Meditasyon','pt':'Meditação','zh':'冥想','hi':'ध्यान','ja':'瞑想','ru':'Медитация'},
      'شرب قهوة': {'en':'Drink coffee','es':'Beber café','fr':'Boire du café','de':'Kaffee trinken','tr':'Kahve iç','pt':'Beber café','zh':'喝咖啡','hi':'कॉफ़ी पिएँ','ja':'コーヒーを飲む','ru':'Пить кофе'},
      'شرب الماء': {'en':'Drink water','es':'Beber agua','fr':'Boire de l’eau','de':'Wasser trinken','tr':'Su iç','pt':'Beber água','zh':'喝水','hi':'पानी पिएँ','ja':'水を飲む','ru':'Пить воду'},
      'شرب ماء': {'en':'Drink water','es':'Beber agua','fr':'Boire de l’eau','de':'Wasser trinken','tr':'Su iç','pt':'Beber água','zh':'喝水','hi':'पानी पिएँ','ja':'水を飲む','ru':'Пить воду'},
    };

    final languageCode = Localizations.localeOf(context).languageCode;
    final direct = translations[value];
    if (direct != null) {
      return languageCode == 'ar' ? value : (direct[languageCode] ?? value);
    }
    // Keep custom time/details after a recognized water-drinking prefix.
    for (final prefix in const ['شرب الماء', 'شرب ماء']) {
      if (value.startsWith('$prefix ')) {
        final translated = translations[prefix]?[languageCode];
        if (translated != null && languageCode != 'ar') {
          return '$translated${value.substring(prefix.length)}';
        }
      }
    }
    return value;
  }

  _ChartData _buildHabitChart(
    List<Map<String, dynamic>> habits,
    List<Map<String, dynamic>> logs,
    _DateRange range,
  ) {
    if (habits.isEmpty) {
      return const _ChartData(values: [], names: []);
    }

    final sortedHabits = [...habits]..sort((a, b) {
      final aDate = _readDate(a['created_at']) ?? DateTime(2000);
      final bDate = _readDate(b['created_at']) ?? DateTime(2000);
      return aDate.compareTo(bDate);
    });

    final selected = sortedHabits;
    final today = _dateOnly(DateTime.now());
    final values = <double>[];
    final names = <String>[];

    for (final habit in selected) {
      final id = habit['id']?.toString();
      if (id == null) {
        values.add(0);
        names.add('عادة');
        continue;
      }

      final created = _readDate(habit['created_at']);
      final habitStart = created != null && created.isAfter(range.start)
          ? created
          : range.start;
      final possibleDays = _daysBetween(habitStart, range.end).clamp(1, 366);

      // نجمع أيام الإكمال الفعلية لهذا المستخدم والعادة داخل الفترة،
      // ونمنع تكرار نفس اليوم إذا كان هناك أكثر من سجل.
      final completedDays = <String>{};
      for (final log in logs) {
        if (log['habit_id']?.toString() != id || !_asBool(log['completed'])) {
          continue;
        }
        final date =
            _readDate(log['completed_date']) ?? _readDate(log['created_at']);
        if (date == null || date.isBefore(habitStart) || date.isAfter(range.end)) {
          continue;
        }
        completedDays.add(_dateKey(date));
      }

      // habits.completed يمثل حالة اليوم الحالية في التطبيق. لذلك نستخدمه
      // كاحتياط لليوم الحالي إذا لم يكن سجل اليوم موجودًا في habit_logs.
      if (_asBool(habit['completed']) &&
          !today.isBefore(habitStart) &&
          !today.isAfter(range.end)) {
        completedDays.add(_dateKey(today));
      }

      final rate = (completedDays.length / possibleDays)
          .clamp(0.0, 1.0)
          .toDouble();
      values.add(rate);
      names.add((habit['name']?.toString().trim().isNotEmpty ?? false)
          ? habit['name'].toString()
          : 'عادة');
    }

    return _ChartData(values: values, names: names);
  }

  _TimeSummary _buildTimeSummary(
    List<Map<String, dynamic>> allTasks,
    List<Map<String, dynamic>> completedTasks,
  ) {
    final tagCounts = <String, int>{};
    for (final task in completedTasks) {
      final tag = task['tag']?.toString().trim();
      if (tag != null && tag.isNotEmpty) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
    }

    final entries = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return _TimeSummary(
      totalTasks: allTasks.length,
      completedTasks: completedTasks.length,
      inProgressTasks: allTasks.where((task) => !_asBool(task['completed']) &&
          _readDate(task['due_date']) != null &&
          _readDate(task['due_date'])!.isAfter(_dateOnly(DateTime.now()))).length,
      unfinishedTasks: allTasks.length - completedTasks.length,
      topTags: entries.take(3).toList(),
    );
  }

  List<_AchievementData> _buildAchievements({
    required List<Map<String, dynamic>> habitLogs,
    required List<Map<String, dynamic>> tasks,
    required List<Map<String, dynamic>> goals,
    required List<Map<String, dynamic>> habits,
    required Set<String> completedTodayIds,
  }) {
    final result = <_AchievementData>[];

    final completedLogs =
        habitLogs.where((log) => _asBool(log['completed'])).toList();
    final completedTasks =
        tasks.where((task) => _asBool(task['completed'])).toList();
    final completedGoals =
        goals.where((goal) => _asBool(goal['completed'])).length;

    final currentStreak = _currentStreak(habitLogs);

    if (completedTodayIds.isNotEmpty) {
      result.add(_AchievementData(
        Icons.check_circle_rounded,
        green,
        FlumeaLocalizations.of(context).text('achievement_habits_today').replaceAll('{done}', '${completedTodayIds.length}').replaceAll('{total}', '${habits.length}'),
        FlumeaLocalizations.of(context).text('keep_your_momentum'),
      ));
    }

    if (currentStreak > 0) {
      result.add(_AchievementData(
        Icons.local_fire_department_rounded,
        green,
        FlumeaLocalizations.of(context).text('achievement_streak').replaceAll('{count}', '$currentStreak'),
        FlumeaLocalizations.of(context).text('build_stronger_habit'),
      ));
    }

    final studyTasks = completedTasks.where((task) {
      final value =
          '${task['title'] ?? ''} ${task['tag'] ?? ''}'.toLowerCase();
      return value.contains('دراسة') ||
          value.contains('قراءة') ||
          value.contains('تعليم');
    }).length;

    if (studyTasks > 0) {
      result.add(_AchievementData(
        Icons.school_rounded,
        blue,
        FlumeaLocalizations.of(context).text('achievement_learning_tasks').replaceAll('{count}', '$studyTasks'),
        FlumeaLocalizations.of(context).text('each_session_brings_you_closer'),
      ));
    } else if (completedTasks.isNotEmpty) {
      result.add(_AchievementData(
        Icons.task_alt_rounded,
        blue,
        FlumeaLocalizations.of(context).text('achievement_tasks').replaceAll('{count}', '${completedTasks.length}'),
        FlumeaLocalizations.of(context).text('task_progress_appears_here'),
      ));
    }

    if (completedGoals > 0) {
      result.add(_AchievementData(
        Icons.flag_rounded,
        Colors.orange,
        FlumeaLocalizations.of(context).text('achievement_goals').replaceAll('{count}', '$completedGoals'),
        FlumeaLocalizations.of(context).text('real_achievement'),
      ));
    }

    if (result.isEmpty && completedLogs.isNotEmpty) {
      result.add(_AchievementData(
        Icons.track_changes_rounded,
        blue,
        FlumeaLocalizations.of(context).text('achievement_habit_logs').replaceAll('{count}', '${completedLogs.length}'),
        FlumeaLocalizations.of(context).text('each_log_shows_progress'),
      ));
    }

    if (result.isEmpty) {
      result.add(_AchievementData(
        Icons.auto_awesome_rounded,
        green,
        FlumeaLocalizations.of(context).text('start_tracking_achievements'),
        FlumeaLocalizations.of(context).text('complete_habit_or_task'),
      ));
    }

    return result.take(3).toList();
  }

  int _currentStreak(List<Map<String, dynamic>> logs) {
    final dates = <String>{};
    for (final log in logs) {
      if (!_asBool(log['completed'])) continue;
      final date = _readDate(log['completed_date']) ?? _readDate(log['created_at']);
      if (date != null) dates.add(_dateKey(_dateOnly(date)));
    }

    if (dates.isEmpty) return 0;

    var day = _dateOnly(DateTime.now());
    if (!dates.contains(_dateKey(day))) {
      day = day.subtract(const Duration(days: 1));
      if (!dates.contains(_dateKey(day))) return 0;
    }

    var streak = 0;
    while (dates.contains(_dateKey(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  _DateRange _periodRange(int period) {
    final today = _dateOnly(DateTime.now());
    if (period == 0) return _DateRange(today, today);
    if (period == 1) {
      return _DateRange(today.subtract(const Duration(days: 6)), today);
    }
    return _DateRange(DateTime(today.year, today.month, 1), today);
  }

  _DateRange _previousPeriodRange(int period) {
    final current = _periodRange(period);
    final length = _daysBetween(current.start, current.end);
    final end = current.start.subtract(const Duration(days: 1));
    return _DateRange(end.subtract(Duration(days: length - 1)), end);
  }

  String _periodLabel(int period) {
    switch (period) {
      case 0:
        return FlumeaLocalizations.of(context).text('today');
      case 1:
        return FlumeaLocalizations.of(context).text('last_7_days');
      default:
        return FlumeaLocalizations.of(context).text('this_month');
    }
  }

  DateTime? _readDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return _dateOnly(value);
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    final parsed = DateTime.tryParse(text);
    return parsed == null ? null : _dateOnly(parsed);
  }

  DateTime _dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

  String _dateKey(DateTime date) {
    final d = _dateOnly(date);
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  int _daysBetween(DateTime start, DateTime end) {
    return end.difference(start).inDays + 1;
  }

  bool _asBool(dynamic value) {
    if (value is bool) return value;
    return value?.toString().toLowerCase() == 'true';
  }

  String _formatPercent(double value) {
    return '${(value * 100).round()}%';
  }

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _pageBackground =>
      _isDark ? const Color(0xFF08111A) : const Color(0xFFF7FAFD);

  Color get _cardBackground =>
      _isDark ? const Color(0xFF101116) : Colors.white;

  Color get _primaryText =>
      _isDark ? const Color(0xFFF2F5F7) : navy;

  Color get _secondaryText =>
      _isDark ? const Color(0xFF9AA7B8) : const Color(0xFF7B8798);

  Color get _borderColor =>
      _isDark ? const Color(0xFF2B3542) : const Color(0xFFE5EBF1);

  Color get _periodBackground =>
      _isDark ? const Color(0xFF172A3A) : const Color(0xFFEAF4FF);

  Color get _greenBackground =>
      _isDark ? const Color(0xFF103833) : lightGreen;

  Color get _blueBackground =>
      _isDark ? const Color(0xFF102A42) : lightBlue;

  Color get _yellowBackground =>
      _isDark ? const Color(0xFF3A2F18) : lightYellow;

  Color get _circleTrack =>
      _isDark ? const Color(0xFF29323C) : const Color(0xFFE9EEF4);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: _pageBackground,
        body: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.sizeOf(context).width < 600 ? 0.90 : 1.0,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: RefreshIndicator(
            onRefresh: _loadProgress,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: _loading
                  ? const SizedBox(
                      height: 650,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : _error != null
                      ? _errorView()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _header(),
                            const SizedBox(height: 18),
                            _periodSelector(),
                            const SizedBox(height: 18),
                            _statsRow(),
                            const SizedBox(height: 16),
                            _habitChart(),
                            const SizedBox(height: 14),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isCompact = constraints.maxWidth < 600;

                                if (isCompact) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _timeCard(),
                                      const SizedBox(height: 14),
                                      _improvementCard(),
                                    ],
                                  );
                                }

                                return Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: _timeCard()),
                                    const SizedBox(width: 12),
                                    Expanded(child: _improvementCard()),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
            ),
          ),
            ),
        ),
        bottomNavigationBar: const FlumeaBottomNavigation(selectedIndex: 2),
      ),
    );
  }

  Widget _errorView() {
    return SizedBox(
      height: 650,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, color: _primaryText, size: 40.5),
            const SizedBox(height: 12),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: _primaryText, fontSize: 13.5),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: _loadProgress,
              child: Text(FlumeaLocalizations.of(context).text('retry')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(Icons.bar_chart_rounded, color: _primaryText, size: 27),
                  const SizedBox(width: 8),
                  Text(
                    FlumeaLocalizations.of(context).text('progress'),
                    style: TextStyle(
                      color: _primaryText,
                      fontSize: MediaQuery.sizeOf(context).width < 600 ? 19 : 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'FLUMEA',
              style: TextStyle(
                color: _primaryText,
                fontSize: MediaQuery.sizeOf(context).width < 600 ? 15 : 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            FlumeaLocalizations.of(context).text('progress_subtitle'),
            style: TextStyle(color: _secondaryText, fontSize: 14.4),
          ),
        ),
      ],
    );
  }

  Widget _periodSelector() {
    final titles = [FlumeaLocalizations.of(context).text('today'), FlumeaLocalizations.of(context).text('week'), FlumeaLocalizations.of(context).text('month')];
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: List.generate(titles.length, (index) {
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                if (_selectedPeriod == index) return;
                setState(() => _selectedPeriod = index);
                _loadProgress();
              },
              child: Container(
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: _selectedPeriod == index
                      ? _periodBackground
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  titles[index],
                  style: TextStyle(
                    color: _selectedPeriod == index ? blue : _primaryText,
                    fontSize: 13.5,
                    fontWeight: _selectedPeriod == index
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _statsRow() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            icon: Icons.local_fire_department_rounded,
            value: '${_data.activityDays}',
            title: FlumeaLocalizations.of(context).text('activity_days'),
            background: _greenBackground,
            iconColor: green,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            icon: Icons.track_changes_rounded,
            value: '${_data.completedHabitLogs}',
            title: FlumeaLocalizations.of(context).text('completed_habits'),
            background: _blueBackground,
            iconColor: blue,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            icon: Icons.task_alt_rounded,
            value: '${_data.timeSummary.completedTasks}',
            title: FlumeaLocalizations.of(context).text('completed_tasks'),
            background: _yellowBackground,
            iconColor: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required String value,
    required String title,
    required Color background,
    required Color iconColor,
  }) {
    return Container(
      height: 145,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 34.2),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: _primaryText,
              fontSize: 24.3,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: iconColor == blue ? blue : _primaryText,
              fontSize: 12.6,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _habitChart() {
    final values = _data.chartValues;
    final names = _data.chartNames;
    final count = values.length;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: _primaryText, size: 22.5),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  FlumeaLocalizations.of(context).text('habit_completion_rate'),
                  style: TextStyle(
                    color: _primaryText,
                    fontSize: 18.9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                decoration: BoxDecoration(
                  color: _greenBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(
                      _formatPercent(_data.dailyRate),
                      style: TextStyle(
                        color: _primaryText,
                        fontSize: 17.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      FlumeaLocalizations.of(context).text('daily_average'),
                      style: TextStyle(color: _primaryText, fontSize: 10.8),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _progressPeriodDateLabel(),
            textAlign: TextAlign.right,
            style: TextStyle(color: _secondaryText, fontSize: 11.7),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: MediaQuery.sizeOf(context).width < 600 ? 232 : 265,
            child: count == 0
                ? Center(
                    child: Text(
                      FlumeaLocalizations.of(context).text('add_habits_to_see_progress'),
                      style: TextStyle(color: _secondaryText, fontSize: 11.7),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, viewport) {
                      final isPhone = MediaQuery.sizeOf(context).width < 600;
                      final itemWidth = isPhone ? 88.0 : 100.0;
                      final chartWidth = (count * itemWidth)
                          .clamp(viewport.maxWidth, 100000.0).toDouble();
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: SizedBox(
                          width: chartWidth,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(count, (index) {
                              final value = values[index].clamp(0.0, 1.0).toDouble();
                              final habitName = _localizedHabitDisplayName(names[index]);
                              final barColor = _habitColorFor(habitName);
                              final habitEmoji = _habitEmojiFor(habitName);
                              return SizedBox(
                                width: itemWidth,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 5),
                                  child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                _formatPercent(value),
                                style: TextStyle(
                                  color: barColor,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    width: isPhone ? 38 : 44,
                                    height: (isPhone ? 142 : 175) * value,
                                    decoration: BoxDecoration(
                                      color: barColor.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 6),
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                      width: double.infinity,
                                      height: (isPhone ? 142 : 175) * value,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            barColor.withValues(alpha: 0.72),
                                            barColor,
                                          ],
                                        ),
                                        borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: isPhone ? 32 : 40,
                                height: isPhone ? 32 : 40,
                                decoration: BoxDecoration(
                                  color: barColor.withValues(alpha: 0.10),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  habitEmoji,
                                  style: TextStyle(fontSize: isPhone ? 17 : 18.9),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                habitName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _secondaryText,
                                  fontSize: isPhone ? 10 : 9.9,
                                ),
                              ),
                            ],
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Color _habitColorFor(String name) {
    final value = name.trim().toLowerCase();

    // لون ثابت لكل اسم عادة حتى لا يتغير عند إعادة فتح صفحة التقدم،
    // مع توزيع الألوان بين مجموعة ألوان جميلة.
    var hash = 0;
    for (final codeUnit in value.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7fffffff;
    }

    return _habitColors[hash % _habitColors.length];
  }

  String _habitEmojiFor(String name) {
    final value = name.trim().toLowerCase();

    if (value.contains('كرة القدم') ||
        value.contains('كرة قدم') ||
        value.contains('football') ||
        value.contains('soccer')) {
      return '⚽';
    }

    if (value.contains('ماء') ||
        value.contains('شرب') ||
        value.contains('water')) {
      return '💧';
    }

    if (value.contains('دراسة') ||
        value.contains('تعلم') ||
        value.contains('مدرسة') ||
        value.contains('جامعة') ||
        value.contains('study') ||
        value.contains('learn')) {
      return '📚';
    }

    if (value.contains('رياضة') ||
        value.contains('تمرين') ||
        value.contains('جيم') ||
        value.contains('gym') ||
        value.contains('exercise') ||
        value.contains('workout')) {
      return '🏋️';
    }

    if (value.contains('أكل') ||
        value.contains('اكل') ||
        value.contains('طعام') ||
        value.contains('غذاء') ||
        value.contains('food') ||
        value.contains('eat')) {
      return '🍎';
    }

    if (value.contains('نوم') ||
        value.contains('نوم مبكر') ||
        value.contains('sleep')) {
      return '😴';
    }

    if (value.contains('قراءة') ||
        value.contains('قراءه') ||
        value.contains('كتاب') ||
        value.contains('read')) {
      return '📖';
    }

    if (value.contains('مشي') || value.contains('walk')) {
      return '🚶';
    }

    if (value.contains('جري') ||
        value.contains('ركض') ||
        value.contains('run')) {
      return '🏃';
    }

    if (value.contains('صلاة') || value.contains('صلاه')) {
      return '🕌';
    }

    if (value.contains('تأمل') ||
        value.contains('تامل') ||
        value.contains('تنفس')) {
      return '🧘';
    }

    if (value.contains('عمل') || value.contains('وظيفة')) {
      return '💼';
    }

    return '🎯';
  }

  static const List<Color> _habitColors = [
    Color(0xFF1E88E5),
    Color(0xFF7E3FF2),
    Color(0xFFFF8A00),
    Color(0xFF16B978),
    Color(0xFF1E88E5),
    Color(0xFF8E5CF6),
    Color(0xFF18B77A),
  ];

  String _progressPeriodDateLabel() {
    final today = _dateOnly(DateTime.now());
    final range = _periodRange(_selectedPeriod);
    final l10n = FlumeaLocalizations.of(context);
    if (_selectedPeriod == 0) {
      return '${l10n.text('today')} · ${_localizedDate(today)}';
    }
    if (_selectedPeriod == 1) {
      return '${l10n.text('last_7_days')} · ${_localizedDate(range.start)} - ${_localizedDate(range.end)}';
    }
    return '${l10n.text('this_month')} · ${_localizedMonth(today.month)} ${today.year}';
  }

  String _localizedDate(DateTime date) {
    const weekdays = ['monday','tuesday','wednesday','thursday','friday','saturday','sunday'];
    return '${FlumeaLocalizations.of(context).text(weekdays[date.weekday - 1])} ${date.day} ${_localizedMonth(date.month)}';
  }

  String _localizedMonth(int month) {
    const months = ['january','february','march','april','may','june','july','august','september','october','november','december'];
    return FlumeaLocalizations.of(context).text(months[month - 1]);
  }

  Widget _timeCard() {
    final summary = _data.timeSummary;
    final total = summary.totalTasks;
    final completed = summary.completedTasks;
    final inProgress = summary.inProgressTasks;
    final unfinished = summary.unfinishedTasks;
    final rate = total == 0 ? 0.0 : (completed / total).clamp(0.0, 1.0).toDouble();

    return Container(
      height: 310,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  FlumeaLocalizations.of(context).text('task_completion_rate'),
                  style: TextStyle(
                    color: _primaryText,
                    fontSize: 16.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(Icons.access_time_rounded, color: _primaryText),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${FlumeaLocalizations.of(context).text('completed')} $completed / $total · ${_periodLabel(_selectedPeriod)}',
            style: TextStyle(color: _secondaryText, fontSize: 10.8),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              children: [
                SizedBox(
                  width: 145,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 125,
                        height: 125,
                        child: CircularProgressIndicator(
                          value: rate,
                          strokeWidth: 18,
                          backgroundColor: _circleTrack,
                          valueColor: const AlwaysStoppedAnimation<Color>(blue),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatPercent(rate),
                            style: TextStyle(
                              color: _primaryText,
                              fontSize: 22.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            FlumeaLocalizations.of(context).text('completion_rate'),
                            style: TextStyle(color: _secondaryText, fontSize: 10.8),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Legend(color: green, title: FlumeaLocalizations.of(context).text('completed'), value: '$completed'),
                      _Legend(color: blue, title: FlumeaLocalizations.of(context).text('in_progress'), value: '$inProgress'),
                      _Legend(color: Colors.red, title: FlumeaLocalizations.of(context).text('not_completed'), value: '$unfinished'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _improvementCard() {
    return Container(
      height: 310,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            FlumeaLocalizations.of(context).text('improvement_over_time'),
            textAlign: TextAlign.right,
            style: TextStyle(
              color: _primaryText,
              fontSize: 16.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openWeeklyTrend,
                  icon: const Icon(Icons.calendar_view_week_rounded, size: 15),
                  label: Text(FlumeaLocalizations.of(context).text('view_all'), maxLines: 1, overflow: TextOverflow.ellipsis),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: blue,
                    side: BorderSide(color: blue.withValues(alpha: 0.25)),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                    textStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openFullMonthTrend,
                  icon: const Icon(Icons.calendar_month_rounded, size: 15),
                  label: Text(FlumeaLocalizations.of(context).text('view_month'), maxLines: 1, overflow: TextOverflow.ellipsis),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: green,
                    side: BorderSide(color: green.withValues(alpha: 0.28)),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                    textStyle: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isDark ? const Color(0xFF121D29) : const Color(0xFFF7FAFD),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: green.withValues(alpha: _isDark ? 0.18 : 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.insights_rounded, color: _isDark ? const Color(0xFF55D6A3) : green, size: 26),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    FlumeaLocalizations.of(context).text('every_day_is_a_chance'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _primaryText, fontSize: 12.2, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    FlumeaLocalizations.of(context).text('review_habits_tasks_reports'),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: _secondaryText, fontSize: 10.2, height: 1.35),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openWeeklyTrend() async {
    await _openTrendHistory(isMonth: false);
  }

  Future<void> _openFullMonthTrend() async {
    await _openTrendHistory(isMonth: true);
  }

  Future<void> _openTrendHistory({required bool isMonth}) async {
    final now = DateTime.now();
    final habitValues = isMonth ? _monthTrendValues : _weekTrendValues;
    final habitLabels = isMonth ? _monthTrendLabels : _weekTrendLabels;
    final taskValues = isMonth ? _monthTaskValues : _weekTaskValues;
    final taskLabels = isMonth ? _monthTaskLabels : _weekTaskLabels;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _TrendHistoryScreen(
          title: isMonth ? FlumeaLocalizations.of(context).text('month_progress') : FlumeaLocalizations.of(context).text('last_7_days_progress'),
          monthTitle: '${_localizedMonth(now.month)} ${now.year}',
          periodLabel: isMonth ? FlumeaLocalizations.of(context).text('full_month') : FlumeaLocalizations.of(context).text('last_7_days'),
          habitValues: habitValues,
          habitLabels: habitLabels,
          taskValues: taskValues,
          taskLabels: taskLabels,
          isMonth: isMonth,
          isDark: _isDark,
          navy: navy,
          blue: blue,
          green: green,
        ),
      ),
    );
  }

}

class _TrendHistoryScreen extends StatelessWidget {
  final String title;
  final String monthTitle;
  final String periodLabel;
  final List<double> habitValues;
  final List<String> habitLabels;
  final List<double> taskValues;
  final List<String> taskLabels;
  final bool isMonth;
  final bool isDark;
  final Color navy;
  final Color blue;
  final Color green;

  const _TrendHistoryScreen({
    required this.title,
    required this.monthTitle,
    required this.periodLabel,
    required this.habitValues,
    required this.habitLabels,
    required this.taskValues,
    required this.taskLabels,
    required this.isMonth,
    required this.isDark,
    required this.navy,
    required this.blue,
    required this.green,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isPhone = screenWidth < 600;
    final background = isDark ? const Color(0xFF08111A) : const Color(0xFFF7FAFD);
    final card = isDark ? const Color(0xFF101923) : Colors.white;
    final primary = isDark ? const Color(0xFFF2F5F7) : navy;
    final secondary = isDark ? const Color(0xFFADB9C8) : const Color(0xFF7B8798);
    final border = isDark ? const Color(0xFF2B3542) : const Color(0xFFE5EBF1);
    final average = habitValues.isEmpty
        ? 0.0
        : habitValues.reduce((a, b) => a + b) / habitValues.length;
    final daysShown = habitValues.length;

    Widget chartCard({
      required String heading,
      required IconData icon,
      required List<double> values,
      required List<String> labels,
      required Color barColor,
      required String legend,
    }) {
      return Container(
        height: isPhone ? (isMonth ? 285 : 265) : (isMonth ? 330 : 310),
        padding: EdgeInsets.fromLTRB(isPhone ? 10 : 12, isPhone ? 11 : 15, isPhone ? 10 : 12, isPhone ? 9 : 12),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: barColor, size: isPhone ? 18 : 21),
                SizedBox(width: isPhone ? 6 : 8),
                Expanded(child: Text(heading, style: TextStyle(color: primary, fontSize: isPhone ? 13 : 15, fontWeight: FontWeight.w800))),
                Text('${values.length} ${FlumeaLocalizations.of(context).text('days_short')}', style: TextStyle(color: secondary, fontSize: isPhone ? 9 : 10.5)),
              ],
            ),
            SizedBox(height: isPhone ? 8 : 14),
            Expanded(
              child: _TrendBarChart(
                values: values,
                labels: labels,
                isDark: isDark,
                compact: false,
                barColor: barColor,
                legend: legend,
              ),
            ),
          ],
        ),
      );
    }

    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          foregroundColor: primary,
          elevation: 0,
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(isPhone ? 11 : 16, isPhone ? 5 : 8, isPhone ? 11 : 16, isPhone ? 16 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(isMonth ? FlumeaLocalizations.of(context).text('month_trend_description').replaceAll('{month}', monthTitle) : FlumeaLocalizations.of(context).text('week_trend_description'),
                    style: TextStyle(color: secondary, fontSize: isPhone ? 11.5 : 13, height: 1.35)),
                SizedBox(height: isPhone ? 9 : 14),
                Container(
                  padding: EdgeInsets.all(isPhone ? 12 : 16),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(color: green.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(15)),
                        child: Icon(isMonth ? Icons.calendar_month_rounded : Icons.calendar_view_week_rounded, color: green, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(isMonth ? monthTitle : periodLabel, style: TextStyle(color: primary, fontSize: isPhone ? 14 : 16, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 3),
                            Text('$daysShown ${FlumeaLocalizations.of(context).text('days_displayed')}', style: TextStyle(color: secondary, fontSize: isPhone ? 10 : 12)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${(average * 100).round()}%', style: TextStyle(color: green, fontSize: isPhone ? 19 : 22, fontWeight: FontWeight.w900)),
                          Text(FlumeaLocalizations.of(context).text('habit_completion_rate'), style: TextStyle(color: secondary, fontSize: isPhone ? 8.5 : 10)),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: isPhone ? 9 : 14),
                chartCard(
                  heading: FlumeaLocalizations.of(context).text('habits_completion_heading'),
                  icon: Icons.check_circle_outline_rounded,
                  values: habitValues,
                  labels: habitLabels,
                  barColor: isDark ? const Color(0xFF60A5FA) : const Color(0xFF193B57),
                  legend: FlumeaLocalizations.of(context).text('daily_habit_completion_rate'),
                ),
                SizedBox(height: isPhone ? 9 : 14),
                chartCard(
                  heading: FlumeaLocalizations.of(context).text('tasks_completion_heading'),
                  icon: Icons.task_alt_rounded,
                  values: taskValues,
                  labels: taskLabels,
                  barColor: isDark ? const Color(0xFF34D399) : const Color(0xFF18A875),
                  legend: FlumeaLocalizations.of(context).text('daily_task_completion_rate'),
                ),
                SizedBox(height: isPhone ? 8 : 12),
                Container(
                  padding: EdgeInsets.all(isPhone ? 10 : 13),
                  decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(18), border: Border.all(color: border)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, color: blue, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          FlumeaLocalizations.of(context).text('trend_explanation'),
                          style: TextStyle(color: secondary, fontSize: isPhone ? 10 : 11.5, height: 1.45),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrendBarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final bool isDark;
  final bool compact;
  final Color? barColor;
  final String legend;

  const _TrendBarChart({
    required this.values,
    required this.labels,
    required this.isDark,
    required this.compact,
    this.barColor,
    this.legend = 'معدل إكمال العادات اليومي',
  });

  @override
  Widget build(BuildContext context) {
    final safeValues = values.isEmpty ? const <double>[0] : values;
    final safeLabels = labels.length == safeValues.length
        ? labels
        : List<String>.generate(safeValues.length, (i) => '${i + 1}');
    final primary = isDark ? const Color(0xFFF2F5F7) : const Color(0xFF102A4C);
    final secondary = isDark ? const Color(0xFFB8C5D4) : const Color(0xFF7B8798);
    final grid = isDark ? const Color(0xFF344252) : const Color(0xFFE8EEF4);
    final bar = barColor ?? (isDark ? const Color(0xFF60A5FA) : const Color(0xFF193B57));
    final isLongPeriod = safeValues.length > 7;
    final axisFontSize = compact ? 7.5 : (isLongPeriod ? 8.0 : 9.0);
    final labelFontSize = compact ? 8.5 : (isLongPeriod ? 9.0 : 9.5);

    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: compact ? 22 : 29,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('100%', style: TextStyle(color: secondary, fontSize: axisFontSize)),
                    Text('75%', style: TextStyle(color: secondary, fontSize: axisFontSize)),
                    Text('50%', style: TextStyle(color: secondary, fontSize: axisFontSize)),
                    Text('25%', style: TextStyle(color: secondary, fontSize: axisFontSize)),
                    Text('0%', style: TextStyle(color: secondary, fontSize: axisFontSize)),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, viewport) {
                    final pointWidth = compact ? 20.0 : (isLongPeriod ? 30.0 : 30.0);
                    final chartWidth = (safeValues.length * pointWidth).clamp(viewport.maxWidth, 100000.0).toDouble();
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: chartWidth,
                        child: Column(
                          children: [
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, plotConstraints) {
                                  return Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: List.generate(5, (_) => Container(height: 1, color: grid)),
                                      ),
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: List.generate(safeValues.length, (index) {
                                          final value = safeValues[index].clamp(0.0, 1.0).toDouble();
                                          final barHeight = (plotConstraints.maxHeight - 2).clamp(0.0, double.infinity) * value;
                                          return Expanded(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(horizontal: isLongPeriod ? 1.0 : 2.0),
                                              child: Align(
                                                alignment: Alignment.bottomCenter,
                                                child: AnimatedContainer(
                                                  duration: const Duration(milliseconds: 250),
                                                  width: double.infinity,
                                                  height: barHeight,
                                                  constraints: BoxConstraints(minHeight: value > 0 ? 3 : 0),
                                                  decoration: BoxDecoration(
                                                    color: bar,
                                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                                    boxShadow: value > 0
                                                        ? [BoxShadow(color: bar.withValues(alpha: isDark ? 0.24 : 0.12), blurRadius: 5, offset: const Offset(0, 2))]
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        }),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: compact ? 6 : 8),
                            SizedBox(
                              height: compact ? 15 : 19,
                              child: Row(
                                children: List.generate(safeLabels.length, (index) {
                                  return Expanded(
                                    child: Center(
                                      child: Text(
                                        safeLabels[index],
                                        maxLines: 1,
                                        softWrap: false,
                                        overflow: TextOverflow.visible,
                                        style: TextStyle(color: secondary, fontSize: labelFontSize),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        if (!compact) ...[
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 9, height: 9, decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 6),
              Flexible(child: Text(legend, textAlign: TextAlign.center, style: TextStyle(color: primary, fontSize: 10.5, fontWeight: FontWeight.w600))),
            ],
          ),
        ],
      ],
    );
  }
}

class _ProgressData {
  final int activityDays;
  final int completedHabitLogs;
  final int goalsInProgress;
  final double dailyRate;
  final List<double> chartValues;
  final List<String> chartNames;
  final List<double> trendValues;
  final List<String> trendLabels;
  final String periodLabel;
  final double improvement;
  final String improvementLabel;
  final List<_AchievementData> achievements;
  final _TimeSummary timeSummary;

  const _ProgressData({
    required this.activityDays,
    required this.completedHabitLogs,
    required this.goalsInProgress,
    required this.dailyRate,
    required this.chartValues,
    required this.chartNames,
    required this.trendValues,
    required this.trendLabels,
    required this.periodLabel,
    required this.improvement,
    required this.improvementLabel,
    required this.achievements,
    required this.timeSummary,
  });

  factory _ProgressData.empty() => _ProgressData(
        activityDays: 0,
        completedHabitLogs: 0,
        goalsInProgress: 0,
        dailyRate: 0,
        chartValues: [0, 0, 0, 0, 0, 0, 0],
        chartNames: ['الصحة', 'الرياضة', 'الدراسة', 'القراءة', 'العمل', 'الماء', 'التأمل'],
        trendValues: [0],
        trendLabels: ['اليوم'],
        periodLabel: 'اليوم',
        improvement: 0,
        improvementLabel: 'لا توجد بيانات مقارنة كافية',
        achievements: [
          _AchievementData(
            Icons.auto_awesome_rounded,
            Color(0xFF18B77A),
            'ابدأ بتسجيل إنجازاتك',
            'أكمل عادة أو مهمة',
          ),
        ],
        timeSummary: _TimeSummary(totalTasks: 0, completedTasks: 0, inProgressTasks: 0, unfinishedTasks: 0, topTags: []),
      );
}

class _ChartData {
  final List<double> values;
  final List<String> names;

  const _ChartData({required this.values, required this.names});
}

class _TrendData {
  final List<double> values;
  final List<String> labels;

  const _TrendData({
    required this.values,
    required this.labels,
  });
}

class _DateRange {
  final DateTime start;
  final DateTime end;

  const _DateRange(this.start, this.end);
}

class _AchievementData {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _AchievementData(this.icon, this.color, this.title, this.subtitle);
}

class _TimeSummary {
  final int totalTasks;
  final int completedTasks;
  final int inProgressTasks;
  final int unfinishedTasks;
  final List<MapEntry<String, int>> topTags;

  const _TimeSummary({
    required this.totalTasks,
    required this.completedTasks,
    required this.inProgressTasks,
    required this.unfinishedTasks,
    required this.topTags,
  });
}

class _Legend extends StatelessWidget {
  final Color color;
  final String title;
  final String value;

  const _Legend({
    required this.color,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.7,
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFFE6EDF5)
                    : const Color(0xFF102A4C),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
               fontSize: 10.8,
               color: Theme.of(context).brightness == Brightness.dark
                   ? const Color(0xFF9AA7B8)
                   : const Color(0xFF7B8798),
             ),
          ),
        ],
      ),
    );
  }
}
