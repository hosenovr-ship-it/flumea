import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'bottom_navigation.dart';
import 'flumea_navigation_controller.dart';
import 'services/task_service.dart';
import 'services/habit_service.dart';
import 'services/flumea_notification_service.dart';
import 'flumea_localizations.dart';
import 'language_controller.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  static const Color blue = Color(0xFF1478D4);
  static const Color cyan = Color(0xFF20C7B7);

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get navy => _isDark ? const Color(0xFFF2F5F8) : const Color(0xFF102A4C);
  Color get background => _isDark ? const Color(0xFF0B141D) : const Color(0xFFF7FBFF);
  Color get _surface => _isDark ? const Color(0xFF111217) : Colors.white;
  Color get _border => _isDark ? const Color(0xFF34404D) : const Color(0xFFE5EAF0);
  Color get _subtle => _isDark ? const Color(0xFFB5C0CB) : const Color(0xFF52647A);
  Color get _soft => _isDark ? const Color(0xFF151B23) : const Color(0xFFF5F8FC);
  Color get _summary => _isDark ? const Color(0xFF10283A) : const Color(0xFFEAF9F4);
  Color get _taskAdd => _isDark ? const Color(0xFF202A35) : const Color(0xFFEAF4FF);
  Color get _habitDone => _isDark ? const Color(0xFF12302F) : const Color(0xFFF1FBF9);
  Color get _habitDoneBorder => _isDark ? const Color(0xFF24504C) : const Color(0xFFD5F0EB);
  Color get _habitUndone => _isDark ? const Color(0xFF17191E) : const Color(0xFFF8FAFC);
  Color get _habitUndoneBorder => _isDark ? const Color(0xFF303844) : const Color(0xFFE7ECF2);
  Color get _inputBackground => _isDark ? const Color(0xFF1A2028) : const Color(0xFFFBFCFE);
  Color get _inputBorder => _isDark ? const Color(0xFF34414F) : const Color(0xFFDCE3EC);
  Color get _softButton => _isDark ? const Color(0xFF202832) : const Color(0xFFF0F3F8);
  Color get _unselectedControlBorder => _isDark ? const Color(0xFF66727F) : const Color(0xFFB8C2CE);

  final TaskService _taskService = TaskService();
  final HabitService _habitService = HabitService();
  final SupabaseClient _supabase = Supabase.instance.client;
  int selectedDay = DateTime.now().weekday % 7;

  bool _isLoadingTasks = true;
  bool _isSavingTask = false;
  bool _isSavingHabit = false;

  List<Map<String, dynamic>> tasks = [];

  final List<Map<String, dynamic>> habits = [];

  // أهداف الأسبوع تبدأ فارغة، ويمكن إضافة ثلاثة أهداف كحد أقصى.
  final List<Map<String, dynamic>> _weeklyGoals = [];
  int _activeDays = 0;

  @override
  void initState() {
    super.initState();
    selectedDay = DateTime.now().weekday % 7;
    FlumeaNavigationController.taskCompletion.addListener(_handleTaskCompletionChange);
    FlumeaNavigationController.habitCompletion.addListener(_handleHabitCompletionChange);
    _loadTasks();
    _loadHabits();
    // _loadHabits updates the daily habit state and then loads active days.
    // Avoid a duplicate active-days request during the initial page load.
    _loadWeeklyGoals();
  }

  @override
  void dispose() {
    FlumeaNavigationController.taskCompletion.removeListener(_handleTaskCompletionChange);
    FlumeaNavigationController.habitCompletion.removeListener(_handleHabitCompletionChange);
    super.dispose();
  }

  void _handleTaskCompletionChange() {
    final updates = FlumeaNavigationController.taskCompletion.value;
    var changed = false;
    for (final task in tasks) {
      final id = _safeString(task['id']);
      if (id.isNotEmpty && updates.containsKey(id) &&
          task['completed'] != updates[id]) {
        task['completed'] = updates[id];
        changed = true;
      }
    }
    if (changed && mounted) setState(() {});
  }

  void _handleHabitCompletionChange() {
    final updates = FlumeaNavigationController.habitCompletion.value;
    final dateKey = _dateKey(_selectedDate);
    var changed = false;
    for (final habit in habits) {
      final id = _safeString(habit['id']);
      final key = '$id|$dateKey';
      if (id.isNotEmpty && updates.containsKey(key) &&
          habit['completed'] != updates[key]) {
        habit['completed'] = updates[key];
        changed = true;
      }
    }
    if (changed && mounted) setState(() {});
  }

  Future<void> _loadActiveDays() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        if (mounted) {
          setState(() => _activeDays = 0);
        }
        return;
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final sunday = today.subtract(Duration(days: today.weekday % 7));
      final saturday = sunday.add(const Duration(days: 6));

      // يوم النشاط الحقيقي = أي يوم خلال هذا الأسبوع حدث فيه إنجاز فعلي.
      final activeDates = <String>{};

      final results = await Future.wait<List<Map<String, dynamic>>>([
        _supabase
            .from('tasks')
            .select('due_date, completed')
            .eq('user_id', userId)
            .eq('completed', true)
            .gte('due_date', _dateKey(sunday))
            .lte('due_date', _dateKey(saturday))
            .then((rows) => List<Map<String, dynamic>>.from(rows)),
        _supabase
            .from('habit_logs')
            .select('*')
            .eq('user_id', userId)
            // The activity card only represents the current week. Fetching
            // the user's complete habit history on every Plan visit caused
            // unnecessary network transfer and parsing on the device.
            .gte('created_at', _dateKey(sunday))
            .lt('created_at', _dateKey(saturday.add(const Duration(days: 1))))
            .then((rows) => List<Map<String, dynamic>>.from(rows))
            .catchError((_) => <Map<String, dynamic>>[]),
      ]);
      final taskResponse = results[0];
      final habitLogs = results[1];

      for (final row in taskResponse) {
        final date = _safeString(row['due_date']);
        if (date.isNotEmpty) {
          activeDates.add(date.length >= 10 ? date.substring(0, 10) : date);
        }
      }

      // سجلات العادات تُحمّل بالتوازي مع المهام حتى لا تؤخر إظهار الصفحة.
      if (habitLogs.isNotEmpty) {
        for (final row in habitLogs) {
          final completed = row['completed'] == null
              ? true
              : _safeBool(row['completed']);
          if (!completed) continue;

          final rawDate = row['date'] ??
              row['log_date'] ??
              row['completed_at'] ??
              row['created_at'] ??
              row['updated_at'];
          final dateText = _safeString(rawDate);
          if (dateText.length >= 10) {
            final date = dateText.substring(0, 10);
            if (date.compareTo(_dateKey(sunday)) >= 0 &&
                date.compareTo(_dateKey(saturday)) <= 0) {
              activeDates.add(date);
            }
          }
        }
      }

      // إذا كانت عادة اليوم مكتملة الآن، فهذا نشاط حقيقي لليوم الحالي.
      if (habits.any((habit) => _safeBool(habit['completed']))) {
        activeDates.add(_dateKey(today));
      }

      if (!mounted) return;
      setState(() {
        _activeDays = activeDates.length.clamp(0, 7);
      });
    } catch (_) {
      // لا نوقف الصفحة إذا تعذر حساب الأيام النشطة.
    }
  }

  String get _weeklyGoalsStorageKey {
    final userId = _supabase.auth.currentUser?.id ?? 'guest';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sunday = today.subtract(Duration(days: today.weekday % 7));
    return 'flumea_weekly_goals_${userId}_${_dateKey(sunday)}';
  }

  Future<void> _loadWeeklyGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_weeklyGoalsStorageKey);

      if (raw == null || raw.isEmpty) {
        if (mounted) {
          setState(() {
            _weeklyGoals.clear();
          });
        }
        return;
      }

      final decoded = jsonDecode(raw);
      if (decoded is! List) return;

      final loaded = decoded
          .whereType<Map>()
          .map<Map<String, dynamic>>((item) => {
                'title': _safeString(item['title']),
                'current': int.tryParse(
                      _safeString(item['current'], fallback: '0'),
                    ) ??
                    0,
                'total': 1,
                'color': _safeString(
                  item['color'],
                  fallback: '#1478D4',
                ),
              })
          .where((goal) => _safeString(goal['title']).isNotEmpty)
          .take(3)
          .toList();

      if (!mounted) return;

      setState(() {
        _weeklyGoals
          ..clear()
          ..addAll(loaded);
      });
    } catch (_) {
      // لا نوقف الصفحة إذا تعذر تحميل الأهداف المحفوظة.
    }
  }

  Future<void> _saveWeeklyGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _weeklyGoalsStorageKey,
        jsonEncode(_weeklyGoals),
      );
    } catch (_) {
      // الحفظ المحلي لا يجب أن يعطل الصفحة.
    }
  }

  String _safeString(
    dynamic value, {
    String fallback = '',
  }) {
    if (value == null) {
      return fallback;
    }

    final text = value.toString().trim();

    if (text.isEmpty || text == 'null') {
      return fallback;
    }

    return text;
  }

  Color _safeColor(dynamic value) {
    if (value is Color) {
      return value;
    }

    final text = _safeString(value);

    if (text.startsWith('#')) {
      final hex = text.replaceFirst('#', '');

      try {
        if (hex.length == 6) {
          return Color(
            int.parse('FF$hex', radix: 16),
          );
        }

        if (hex.length == 8) {
          return Color(
            int.parse(hex, radix: 16),
          );
        }
      } catch (_) {}
    }

    return blue;
  }

  IconData _safeIcon(dynamic value) {
    if (value is IconData) {
      return value;
    }

    return Icons.check_circle_outline;
  }

  bool _safeBool(dynamic value) {
    return value == true;
  }

  // ============================================================
  // SUPABASE - تحميل المهام
  // ============================================================

  DateTime get _selectedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysFromSunday = today.weekday % 7;

    return today
        .subtract(Duration(days: daysFromSunday))
        .add(Duration(days: selectedDay));
  }

  String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _habitDailyKey(String habitId, DateTime date) {
    final userId = _supabase.auth.currentUser?.id ?? 'local';
    return 'flumea_habit_done_${userId}_${habitId}_${_dateKey(date)}';
  }

  Future<bool> _getHabitDailyState(String habitId, DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_habitDailyKey(habitId, date)) ?? false;
  }

  Future<void> _setHabitDailyState(
    String habitId,
    DateTime date,
    bool completed,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_habitDailyKey(habitId, date), completed);
  }

  Future<void> _loadTasks() async {
    if (!mounted) {
      return;
    }

    setState(() {
      _isLoadingTasks = true;
    });

    try {
      final allTasks = await _taskService.getTasks(dueDate: _selectedDate);

      if (!mounted) {
        return;
      }

      // لا ننشئ مهاماً تجريبية للمستخدم الجديد.
      // وإذا كانت النسخ القديمة قد أنشأت المهام الافتراضية لهذا المستخدم،
      // نحذفها فقط عندما تكون كل مهامه من القائمة الافتراضية، حتى تبدأ الخطة فارغة.
      const defaultTaskTitles = {
        'الاستيقاظ',
        'الرياضة',
        'الإفطار',
        'الدراسة',
        'المهام الشخصية',
        'القراءة',
        'مراجعة اليوم',
      };

      if (allTasks.isNotEmpty &&
          allTasks.every((task) =>
              defaultTaskTitles.contains(_safeString(task['title'])))) {
        for (final task in allTasks) {
          final id = _safeString(task['id']);
          if (id.isEmpty) continue;
          try {
            await _taskService.deleteTask(id);
          } catch (_) {}
        }
        allTasks.clear();
      }

      if (allTasks.isEmpty) {
        if (!mounted) return;
        setState(() {
          tasks = [];
          _isLoadingTasks = false;
        });
        return;
      }

      // Assign legacy tasks a local date immediately, then repair Supabase
      // and synchronize reminders in the background after the UI is rendered.
      final selectedDateKey = _dateKey(_selectedDate);
      final tasksNeedingDate = <Map<String, dynamic>>[];
      for (final task in allTasks) {
        if (_safeString(task['due_date']).isEmpty) {
          task['due_date'] = selectedDateKey;
          tasksNeedingDate.add(task);
        }
      }

      final selectedTasks = allTasks.where((task) {
        return _safeString(task['due_date']) == selectedDateKey;
      }).toList();

      if (!mounted) return;
      setState(() {
        tasks = selectedTasks;
        _isLoadingTasks = false;
      });

      // Non-critical maintenance must not hold the loading indicator open.
      unawaited(Future.wait<void>([
        ...tasksNeedingDate.map((task) async {
          final taskId = _safeString(task['id']);
          final userId = _supabase.auth.currentUser?.id;
          if (taskId.isEmpty || userId == null) return;
          await _supabase
              .from('tasks')
              .update({'due_date': selectedDateKey})
              .eq('id', taskId)
              .eq('user_id', userId);
        }),
        ...allTasks.map((task) async {
          final taskId = _safeString(task['id']);
          if (taskId.isEmpty) return;
          if (!_safeBool(task['completed'])) {
            await FlumeaNotificationService.instance.scheduleTaskReminder(
              taskId: taskId,
              title: _safeString(task['title']),
              time: _safeString(task['time']),
              dueDate: _safeString(task['due_date']),
            );
          } else {
            await FlumeaNotificationService.instance.cancelTaskReminder(taskId);
          }
        }),
      ]).catchError((Object error) {
        debugPrint('FLUMEA plan background sync error: $error');
        return <void>[];
      }).then<void>((_) {}));

    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoadingTasks = false;
      });

      FlumeaNotificationService.showTopMessage(context, 'تعذر تحميل المهام: $error');
    }
  }

  // ============================================================
  // Supabase - تحميل العادات
  // ============================================================

  Future<void> _loadHabits() async {
    try {
      final loadedHabits = await _habitService.getHabits();

      if (!mounted) {
        return;
      }

      const defaultHabitNames = {
        'شرب الماء',
        'الرياضة',
        'القراءة',
      };

      if (loadedHabits.isNotEmpty &&
          loadedHabits.every((habit) =>
              defaultHabitNames.contains(_safeString(habit['name'])))) {
        for (final habit in loadedHabits) {
          final id = _safeString(habit['id']);
          if (id.isEmpty) continue;
          try {
            await _habitService.deleteHabit(id);
          } catch (_) {}
        }
        loadedHabits.clear();
      }

      if (loadedHabits.isEmpty) {
        if (!mounted) return;
        setState(() {
          habits.clear();
        });
        await _loadActiveDays();
        return;
      }

      // العادات تتكرر يومياً، لذلك حالة الإنجاز لا تُقرأ من
      // عمود completed الدائم في habits، بل من سجل محلي خاص بكل يوم.
      final selectedDate = _selectedDate;
      final dailyHabits = <Map<String, dynamic>>[];
      final prefs = await SharedPreferences.getInstance();
      for (final habit in loadedHabits) {
        final mapped = _habitMap(habit);
        final id = _safeString(mapped['id']);
        final doneToday = id.isNotEmpty
            ? (prefs.getBool(_habitDailyKey(id, selectedDate)) ?? false)
            : false;
        mapped['completed'] = doneToday;
        dailyHabits.add(mapped);
      }

      if (!mounted) return;

      setState(() {
        habits
          ..clear()
          ..addAll(dailyHabits);
      });

      await _loadActiveDays();
    } catch (error) {
      if (!mounted) {
        return;
      }

      FlumeaNotificationService.showTopMessage(
        context,
        'تعذر تحميل العادات: $error',
      );
    }
  }

  Map<String, dynamic> _habitMap(Map<String, dynamic> habit) {
    final name = _safeString(habit['name']).trim();
    return {
      ...habit,
      'id': _safeString(habit['id']),
      'title': name,
      'name': name,
      'icon': _safeIcon(habit['icon']) == Icons.check_circle_outline
          ? _habitIconForName(name)
          : _safeIcon(habit['icon']),
      'completed': _safeBool(habit['completed']),
    };
  }

  IconData _habitIconForName(String name) {
    switch (name.trim()) {
      case 'شرب الماء':
        return Icons.water_drop_outlined;
      case 'الرياضة':
        return Icons.fitness_center_outlined;
      case 'القراءة':
        return Icons.menu_book_outlined;
      case 'النوم':
        return Icons.bed_outlined;
      default:
        return Icons.check_circle_outline;
    }
  }

  // ============================================================
  // Supabase - تحديث حالة العادة
  // ============================================================

  Future<void> _toggleHabit(
    String id,
    bool completed,
  ) async {
    if (id.isEmpty) {
      return;
    }

    final index = habits.indexWhere(
      (habit) => _safeString(habit['id']) == id,
    );

    if (index == -1) {
      return;
    }

    final newValue = !completed;
    final date = _selectedDate;

    setState(() {
      habits[index]['completed'] = newValue;
    });
    FlumeaNavigationController.publishHabitCompletion(
      '$id|${_dateKey(date)}', newValue,
    );

    try {
      // كل يوم له حالة مستقلة؛ إكمال العادة اليوم لا يجعلها
      // مكتملة تلقائياً في اليوم التالي.
      await _setHabitDailyState(id, date, newValue);

      final today = DateTime.now();
      if (_dateKey(date) == _dateKey(today)) {
        final dailyStates = <bool>[];
        for (final item in habits) {
          final habitId = _safeString(item['id']);
          if (habitId.isNotEmpty) {
            dailyStates.add(await _getHabitDailyState(habitId, today));
          }
        }
        await FlumeaNotificationService.instance.syncHabitReminders(
          hasHabits: dailyStates.isNotEmpty,
          allHabitsCompleted: dailyStates.isNotEmpty && dailyStates.every((v) => v),
        );
      }

      // نبقي حالة habits متوافقة مع البيانات القديمة، لكن واجهة
      // الخطة تعتمد على السجل اليومي أعلاه.
      try {
        await _habitService.updateHabit(
          id: id,
          completed: newValue,
        );
      } catch (_) {
        // فشل تحديث القيمة العامة لا يمنع حفظ إنجاز اليوم.
      }

      await _loadActiveDays();
      FlumeaNavigationController.notifyDataChanged();

    } catch (error) {
      if (!mounted) {
        return;
      }

      FlumeaNavigationController.publishHabitCompletion(
        '$id|${_dateKey(date)}', completed,
      );
      setState(() {
        habits[index]['completed'] = completed;
      });

      FlumeaNotificationService.showTopMessage(
        context,
        'تعذر تحديث العادة: $error',
      );
    }
  }

  // ============================================================
  // حذف العادة
  // ============================================================

  Future<void> _deleteHabit(String id) async {
    if (id.isEmpty) {
      return;
    }

    final index = habits.indexWhere(
      (habit) => _safeString(habit['id']) == id,
    );

    if (index == -1) {
      return;
    }

    final removedHabit = Map<String, dynamic>.from(habits[index]);

    setState(() {
      habits.removeAt(index);
    });

    try {
      await _habitService.deleteHabit(id);
      FlumeaNavigationController.notifyDataChanged();
      if (mounted) {
        FlumeaNotificationService.showTopMessage(
          context,
          FlumeaLocalizations.of(context).text('تم حذف العادة'),
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        habits.insert(index, removedHabit);
      });

      FlumeaNotificationService.showTopMessage(context, FlumeaLocalizations.of(context).text('تعذر حذف العادة') + ': $error');
    }
  }

    // ============================================================
  // تحديث حالة المهمة في Supabase
  // ============================================================

  Future<void> _toggleTask(int index) async {
    if (index < 0 || index >= tasks.length) {
      return;
    }

    final task = tasks[index];
    final id = _safeString(task['id']);

    if (id.isEmpty) {
      return;
    }

    final oldValue = _safeBool(
      task['completed'],
    );

    final newValue = !oldValue;

    setState(() {
      tasks[index]['completed'] = newValue;
    });
    FlumeaNavigationController.publishTaskCompletion(id, newValue);

    try {
      await _taskService.updateTask(
        id: id,
        completed: newValue,
      );
      if (newValue) {
        await FlumeaNotificationService.instance.cancelTaskReminder(id);
      } else {
        await FlumeaNotificationService.instance.scheduleTaskReminder(
          taskId: id,
          title: _safeString(task['title']),
          time: _safeString(task['time']),
          dueDate: _safeString(task['due_date']),
        );
      }

      await _loadActiveDays();
      FlumeaNavigationController.notifyDataChanged();

    } catch (error) {
      if (!mounted) {
        return;
      }

      FlumeaNavigationController.publishTaskCompletion(id, oldValue);
      setState(() {
        tasks[index]['completed'] = oldValue;
      });

      FlumeaNotificationService.showTopMessage(context, 'تعذر تحديث المهمة: $error');
    }
  }

  // ============================================================
  // حذف المهمة من Supabase
  // ============================================================

  Future<void> _deleteTask(int index) async {
    if (index < 0 || index >= tasks.length) {
      return;
    }

    final task = tasks[index];
    final id = _safeString(task['id']);

    if (id.isEmpty) {
      return;
    }

    final deletedTask =
        Map<String, dynamic>.from(task);

    setState(() {
      tasks.removeAt(index);
    });

    try {
      await _taskService.deleteTask(id);
      await FlumeaNotificationService.instance.cancelTaskReminder(id);
      FlumeaNavigationController.notifyDataChanged();

      if (!mounted) {
        return;
      }

      FlumeaNotificationService.showTopMessage(context, FlumeaLocalizations.of(context).text('تم حذف المهمة'));
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        tasks.insert(
          index,
          deletedTask,
        );
      });

      FlumeaNotificationService.showTopMessage(context, FlumeaLocalizations.of(context).text('تعذر حذف المهمة') + ': $error');
    }
  }

  // ============================================================
  // بداية واجهة الصفحة
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: background,
        body: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.sizeOf(context).width < 600 ? 0.90 : 1.0,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                18,
                12,
                18,
                0,
              ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                SizedBox(height: 14),
                _buildTodayButton(),
                SizedBox(height: 14),
                _buildDays(),
                SizedBox(height: 14),
                _buildSummary(),
                SizedBox(height: 14),
                _buildTasks(),
                SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 600;

                    if (isCompact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildDailyHabits(),
                          SizedBox(height: 14),
                          _buildWeeklyGoals(),
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildWeeklyGoals(),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _buildDailyHabits(),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
            ),
        ),
        bottomNavigationBar:
            const FlumeaBottomNavigation(
          selectedIndex: 1,
        ),
      ),
    );
  }

  // ============================================================
  // رأس الصفحة
  // ============================================================

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: FlumeaLanguageController.isRtl ? CrossAxisAlignment.start : CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  FlumeaLocalizations.of(context).text('plan_title'),
                  textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
                  style: TextStyle(
                    fontSize: MediaQuery.sizeOf(context).width < 600 ? 19 : 26,
                    fontWeight: FontWeight.w800,
                    color: navy,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.calendar_month_outlined,
                  color: navy,
                  size: MediaQuery.sizeOf(context).width < 600 ? 30 * 0.90 : 30,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              FlumeaLocalizations.of(context).text('plan_subtitle'),
              textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
              style: TextStyle(
                fontSize: 14.4,
                color: _subtle,
              ),
            ),
          ],
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'FLUMEA',
            style: TextStyle(
              color: navy,
              fontSize: MediaQuery.sizeOf(context).width < 600 ? 15 : 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 4,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // زر اليوم
  // ============================================================

  Widget _buildTodayButton() {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              selectedDay = DateTime.now().weekday % 7;
            });
            _loadTasks();
            _loadHabits();
          },
          child: Container(
            padding:
                EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: _summary,
              borderRadius:
                  BorderRadius.circular(28),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  FlumeaLocalizations.of(context).text('today'),
                  style: TextStyle(
                    color: navy,
                    fontSize: 14.4,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.calendar_month_outlined,
                  color: navy,
                  size: MediaQuery.sizeOf(context).width < 600 ? 22 * 0.90 : 22,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
    // ============================================================
  // أيام الأسبوع
  // ============================================================

  Widget _buildDays() {
    final dayNames = [
      FlumeaLocalizations.of(context).text('sunday'),
      FlumeaLocalizations.of(context).text('monday'),
      FlumeaLocalizations.of(context).text('tuesday'),
      FlumeaLocalizations.of(context).text('wednesday'),
      FlumeaLocalizations.of(context).text('thursday'),
      FlumeaLocalizations.of(context).text('friday'),
      FlumeaLocalizations.of(context).text('saturday'),
    ];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sunday = today.subtract(Duration(days: today.weekday % 7));
    final days = List.generate(7, (index) {
      final date = sunday.add(Duration(days: index));
      return [dayNames[index], date.day.toString()];
    });

    return SizedBox(
      height: 82,
      child: Row(
        children: List.generate(
          days.length,
          (index) {
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectedDay = index;
                  });
                  _loadTasks();
                  _loadHabits();
                },
                child: _dayBox(
                  days[index][0],
                  days[index][1],
                  selectedDay == index,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _dayBox(
    String day,
    String number,
    bool selected,
  ) {
    return Container(
      margin:
          EdgeInsets.symmetric(
        horizontal: 3,
      ),
      decoration: BoxDecoration(
        color: selected
            ? blue
            : _soft,
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: selected
              ? blue
              : _habitUndoneBorder,
        ),
      ),
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Text(
            day,
            textAlign:
                TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              fontWeight:
                  FontWeight.w700,
              color: selected
                  ? Colors.white
                  : _subtle,
            ),
          ),
          SizedBox(height: 5),
          Text(
            number,
            style: TextStyle(
              fontSize: 16.2,
              fontWeight:
                  FontWeight.w800,
              color: selected
                  ? Colors.white
                  : navy,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ملخص اليوم
  // ============================================================

  Widget _buildSummary() {
    final completed = tasks.where(
      (task) => _safeBool(
        task['completed'],
      ),
    ).length;

    final remaining =
        tasks.length - completed;

    return Container(
      width: double.infinity,
      padding:
          EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _summary,
        borderRadius:
            BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.start,
                      children: [
                        Text(
                          FlumeaLocalizations.of(context).text('today_plan'),
                          style: TextStyle(
                            fontSize: 18.9,
                            fontWeight:
                                FontWeight.w800,
                            color: navy,
                          ),
                        ),
                        SizedBox(
                          width: 7,
                        ),
                        Text(
                          '☀️',
                          style: TextStyle(
                            fontSize: 19.8,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 7,
                    ),
                    Text(
                      FlumeaLocalizations.of(context).text('خطوات صغيرة تصنع فرقاً كبيراً'),
                      textAlign:
                          TextAlign.right,
                      style: TextStyle(
                        fontSize: 11.7,
                        color:
                            Color(0xFF7B8798),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(
            height: 16,
          ),

          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  Icons.check_circle,
                  '$completed',
                  FlumeaLocalizations.of(context).text('completed_tasks'),
                  cyan,
                ),
              ),
              Expanded(
                child: _summaryItem(
                  Icons.gps_fixed,
                  '$remaining',
                  FlumeaLocalizations.of(context).text('remaining_tasks'),
                  blue,
                ),
              ),
              Expanded(
                child: _summaryItem(
                  Icons.local_fire_department,
                  '$_activeDays',
                  FlumeaLocalizations.of(context).text('active_day'),
                  const Color(
                    0xFFEF5350,
                  ),
                ),
              ),
              Expanded(
                child: _progressCircle(
                  completed:
                      completed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(
    IconData icon,
    String number,
    String title,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: color.withValues(
              alpha: 0.10,
            ),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: color,
            size: MediaQuery.sizeOf(context).width < 600 ? 23 * 0.90 : 23,
          ),
        ),

        SizedBox(
          height: 5,
        ),

        Text(
          number,
          style: TextStyle(
            fontSize: 17.1,
            fontWeight:
                FontWeight.w800,
            color: navy,
          ),
        ),

        Text(
          title,
          textAlign:
              TextAlign.center,
          style: TextStyle(
            fontSize: 9,
            color: _subtle,
          ),
        ),
      ],
    );
  }

  Widget _progressCircle({
    required int completed,
  }) {
    final progress = tasks.isEmpty
        ? 0.0
        : completed / tasks.length;

    return SizedBox(
      width: 70,
      height: 70,
      child: Stack(
        alignment:
            Alignment.center,
        children: [
          SizedBox(
            width: 65,
            height: 65,
            child:
                CircularProgressIndicator(
              value:
                  progress.clamp(
                0.0,
                1.0,
              ),
              strokeWidth: 7,
              backgroundColor:
                  const Color(
                0xFFDDE4ED,
              ),
              valueColor:
                  const AlwaysStoppedAnimation<
                      Color>(
                cyan,
              ),
            ),
          ),

          Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Text(
                '$completed/${tasks.length}',
                style:
                    TextStyle(
                  fontSize: 13.5,
                  fontWeight:
                      FontWeight.w800,
                  color: navy,
                ),
              ),
              Text(
                FlumeaLocalizations.of(context).text('completed'),
                style: TextStyle(
                  fontSize: 8.1,
                  color:
                      Color(0xFF66758A),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
    // ============================================================
  // قسم المهام
  // ============================================================

  Widget _buildTasks() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius:
            BorderRadius.circular(24),
        border: Border.all(
          color: _border,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              18,
              15,
              18,
              10,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    FlumeaLocalizations.of(context).text('tasks_today'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.w800,
                      color: navy,
                    ),
                  ),
                ),
                Icon(
                  Icons.format_list_bulleted,
                  color: navy,
                  size: MediaQuery.sizeOf(context).width < 600 ? 27 * 0.90 : 27,
                ),
              ],
            ),
          ),

          if (_isLoadingTasks)
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: 30,
              ),
              child: CircularProgressIndicator(
                color: blue,
              ),
            )
          else if (tasks.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: 25,
                horizontal: 20,
              ),
              child: Text(
                FlumeaLocalizations.of(context).text('no_tasks'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _subtle,
                  fontSize: 12.6,
                ),
              ),
            )
          else
            ...List.generate(
              tasks.length,
              (index) => _taskCard(
                tasks[index],
                index,
              ),
            ),

          Padding(
            padding: EdgeInsets.all(14),
            child: GestureDetector(
              onTap: _isSavingTask
                  ? null
                  : _showAddTaskDialog,
              child: Container(
                width: double.infinity,
                padding:
                    EdgeInsets.symmetric(
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: _taskAdd,
                  borderRadius:
                      BorderRadius.circular(22),
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isSavingTask
                          ? Icons.hourglass_top
                          : Icons.add,
                      color: blue,
                      size: MediaQuery.sizeOf(context).width < 600 ? 24 * 0.90 : 24,
                    ),
                    SizedBox(width: 5),
                    Text(
                      _isSavingTask
                          ? FlumeaLocalizations.of(context).text('جاري الحفظ...')
                          : FlumeaLocalizations.of(context).text('add_new_task'),
                      style: TextStyle(
                        color: blue,
                        fontSize: 14.4,
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _localizedTaskCategory(String value) =>
      FlumeaLocalizations.of(context).category(value);

  // Format saved task times using the app language, not the device language.
  String _localizedTaskTime(String value) {
    final raw = value.trim();
    if (raw.isEmpty || raw == 'بدون وقت') {
      return FlumeaLocalizations.of(context).text('بدون وقت');
    }

    final match = RegExp(r"^(\d{1,2}):(\d{2})(?:\s*(ص|م|AM|PM))?$", caseSensitive: false).firstMatch(raw);
    if (match == null) return raw;

    var hour = int.tryParse(match.group(1)!) ?? 0;
    final minute = match.group(2)!;
    final period = (match.group(3) ?? '').toUpperCase();
    if (period == 'م' || period == 'PM') {
      if (hour < 12) hour += 12;
    } else if (period == 'ص' || period == 'AM') {
      if (hour == 12) hour = 0;
    }

    final isArabic = FlumeaLocalizations.of(context).locale.languageCode == 'ar';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final suffix = hour < 12 ? (isArabic ? 'ص' : 'AM') : (isArabic ? 'م' : 'PM');
    return '$displayHour:$minute $suffix';
  }

  // ============================================================
  // بطاقة المهمة
  // ============================================================

  Widget _taskCard(
    Map<String, dynamic> task,
    int index,
  ) {
    final bool completed =
        _safeBool(
      task['completed'],
    );

    final String title =
        _safeString(
      task['title'],
      fallback: FlumeaLocalizations.of(context).text('مهمة جديدة'),
    );

    final String time = _localizedTaskTime(
      _safeString(task['time'], fallback: 'بدون وقت'),
    );

    final String tag = _localizedTaskCategory(
      _safeString(task['tag'], fallback: 'عام'),
    );

    final String emoji =
        _safeString(
      task['emoji'],
      fallback: '📝',
    );

    final Color color =
        _safeColor(
      task['color'],
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: completed ? _habitDone : _habitUndone,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: completed ? _habitDoneBorder : _habitUndoneBorder,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              _toggleTask(index);
            },
            child: Container(
              width: 28,
              height: 28,
              decoration:
                  BoxDecoration(
                color: completed
                    ? blue
                    : _softButton,
                borderRadius:
                    BorderRadius.circular(
                  6,
                ),
                border: Border.all(
                  color: completed
                      ? blue
                      : _unselectedControlBorder,
                  width: 2,
                ),
              ),
              child: completed
                  ? Icon(
                      Icons.check,
                      color:
                          Colors.white,
                      size: MediaQuery.sizeOf(context).width < 600 ? 20 * 0.90 : 20,
                    )
                  : null,
            ),
          ),

          SizedBox(
            width: 12,
          ),

          Expanded(
            child: GestureDetector(
              onTap: () {
                _toggleTask(index);
              },
              child: Column(
                crossAxisAlignment: FlumeaLanguageController.isRtl
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: FlumeaLanguageController.isRtl
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          textAlign: FlumeaLanguageController.isRtl
                              ? TextAlign.right
                              : TextAlign.left,
                          maxLines: 1,
                          overflow:
                              TextOverflow.ellipsis,
                          style:
                              TextStyle(
                            fontSize: 13.2,
                            fontWeight:
                                FontWeight.w800,
                            color: completed
                                ? const Color(
                                    0xFF9AA4AE,
                                  )
                                : navy,
                            decoration:
                                completed
                                    ? TextDecoration
                                        .lineThrough
                                    : TextDecoration
                                        .none,
                          ),
                        ),
                      ),

                      SizedBox(
                        width: 8,
                      ),

                      Container(
                        padding:
                            EdgeInsets
                                .symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration:
                            BoxDecoration(
                          color:
                              color.withValues(
                            alpha: 0.10,
                          ),
                          borderRadius:
                              BorderRadius
                                  .circular(
                            18,
                          ),
                        ),
                        child: Row(
                          mainAxisSize:
                              MainAxisSize.min,
                          children: [
                            Text(
                              tag,
                              style:
                                  TextStyle(
                                color: color,
                                fontSize: 9.2,
                                fontWeight:
                                    FontWeight
                                        .w800,
                              ),
                            ),
                            SizedBox(
                              width: 7,
                            ),
                            Text(
                              emoji,
                              style:
                                  TextStyle(
                                fontSize: 9.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SizedBox(
            width: 12,
          ),

          SizedBox(
            width: 58,
            child: Text(
              time,
              textAlign:
                  TextAlign.left,
              style:
                  TextStyle(
                fontSize: 11.7,
                color:
                    Color(0xFF52647A),
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),

          SizedBox(
            width: 5,
          ),

          _buildTaskMenu(index),
        ],
      ),
    );
  }

  // ============================================================
  // قائمة خيارات المهمة
  // ============================================================

  Widget _buildTaskMenu(
    int index,
  ) {
    return PopupMenuButton<String>(
      tooltip: FlumeaLocalizations.of(context).text('task_options'),
      padding: EdgeInsets.zero,
      color: _surface,
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: _border),
      ),
      icon: Icon(
        Icons.more_vert,
        color: _subtle,
        size: MediaQuery.sizeOf(context).width < 600 ? 22 * 0.90 : 22,
      ),
      onSelected: (value) {
        if (value == 'view') {
          _showTaskDetails(index);
        } else if (value == 'reset') {
          _showResetTaskDialog(index);
        } else if (value == 'delete') {
          _deleteTask(index);
        }
      },
      itemBuilder: (context) {
        return [
          _menuItem(
            value: 'view',
            icon: Icons.visibility_outlined,
            iconColor: blue,
            label: FlumeaLocalizations.of(context).text('view_task'),
          ),
          _menuItem(
            value: 'reset',
            icon: Icons.refresh_rounded,
            iconColor: cyan,
            label: FlumeaLocalizations.of(context).text('reset_task'),
          ),
          _menuItem(
            value: 'delete',
            icon: Icons.delete_outline_rounded,
            iconColor: const Color(0xFFD64545),
            label: FlumeaLocalizations.of(context).text('delete_task'),
            destructive: true,
          ),
        ];
      },
    );
  }

  PopupMenuItem<String> _menuItem({
    required String value,
    required IconData icon,
    required Color iconColor,
    required String label,
    bool destructive = false,
  }) {
    return PopupMenuItem<String>(
      value: value,
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            label,
            style: TextStyle(
              color: destructive ? const Color(0xFFD64545) : navy,
              fontSize: 13.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 11),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: _isDark ? 0.16 : 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: iconColor, size: 19),
          ),
        ],
      ),
    );
  }

  void _showTaskDetails(int index) {
    if (index < 0 || index >= tasks.length) return;
    final task = tasks[index];
    final title = _safeString(task['title'], fallback: FlumeaLocalizations.of(context).text('مهمة جديدة'));
    final description = _safeString(task['description']).trim();
    final time = _localizedTaskTime(_safeString(task['time'], fallback: 'بدون وقت'));
    final tag = _localizedTaskCategory(_safeString(task['tag'], fallback: 'عام'));
    final emoji = _safeString(task['emoji'], fallback: '📝');

    showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) => Directionality(
        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
        child: AlertDialog(
          backgroundColor: _surface,
          elevation: 12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: BorderSide(color: _border),
          ),
          title: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _taskAdd,
                  borderRadius: BorderRadius.circular(15),
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 23)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  FlumeaLocalizations.of(context).text('task_details'),
                  textAlign: TextAlign.right,
                  style: TextStyle(color: navy, fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, textAlign: TextAlign.right, style: TextStyle(color: navy, fontSize: 18, fontWeight: FontWeight.w800, height: 1.4)),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(description, textAlign: TextAlign.right, style: TextStyle(color: _subtle, fontSize: 14, height: 1.5)),
              ],
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _detailChip(Icons.access_time_rounded, time, blue),
                  _detailChip(Icons.local_offer_outlined, tag, cyan),
                ],
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          actions: [
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: TextButton.styleFrom(
                  backgroundColor: _softButton,
                  foregroundColor: navy,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                child: Text(FlumeaLocalizations.of(context).text('close'), style: TextStyle(color: navy, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: _isDark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(color: color, fontSize: 12.2, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Future<TimeOfDay?> _showFlumeaTimePicker({
    required TimeOfDay initialTime,
  }) {
    // نستخدم منتقي Flutter الأصلي مباشرةً داخل نفس الـ Navigator
    // الخاص بنافذة إضافة المهمة. هذا يمنع ظهور طبقة التعتيم وحدها.
    final baseTheme = Theme.of(context);

    return showTimePicker(
      context: context,
      initialTime: initialTime,
      useRootNavigator: true,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();

        final scheme = ColorScheme.fromSeed(
          seedColor: const Color(0xFF2FB5A4),
          brightness: baseTheme.brightness,
        );

        final isPhone = MediaQuery.sizeOf(context).width < 600;
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(isPhone ? 0.88 : 1.0),
          ),
          child: Theme(
          data: baseTheme.copyWith(
            colorScheme: scheme.copyWith(
              primary: const Color(0xFF2FB5A4),
              secondary: const Color(0xFF9CEFE1),
              surface: _surface,
              onSurface: navy,
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: _surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              hourMinuteColor: const Color(0xFFE1EBE9),
              hourMinuteTextColor: navy,
              dayPeriodColor: const Color(0xFFD9EAFE),
              dayPeriodTextColor: navy,
              dialBackgroundColor: const Color(0xFFE1EBE9),
              dialHandColor: const Color(0xFF2FB5A4),
              dialTextColor: navy,
              entryModeIconColor: navy,
              helpTextStyle: TextStyle(
                color: _subtle,
                fontWeight: FontWeight.w700,
              ),
              dayPeriodBorderSide: BorderSide(color: _border),
              hourMinuteShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          child: Directionality(
            textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
            child: child,
          ),
          ),
        );
      },
    );
  }

  Widget _arabicContextMenuBuilder(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    final items = editableTextState.contextMenuButtonItems.map((item) {
      String label;
      switch (item.type) {
        case ContextMenuButtonType.cut:
          label = 'قص';
          break;
        case ContextMenuButtonType.copy:
          label = 'نسخ';
          break;
        case ContextMenuButtonType.paste:
          label = 'لصق';
          break;
        case ContextMenuButtonType.selectAll:
          label = 'تحديد الكل';
          break;
        case ContextMenuButtonType.share:
          label = 'مشاركة';
          break;
        case ContextMenuButtonType.lookUp:
          label = 'بحث';
          break;
        case ContextMenuButtonType.searchWeb:
          label = 'البحث على الويب';
          break;
        default:
          label = item.label ?? '';
      }
      return ContextMenuButtonItem(
        onPressed: item.onPressed,
        type: item.type,
        label: label,
      );
    }).toList();

    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: editableTextState.contextMenuAnchors,
      buttonItems: items,
    );
  }

  // ============================================================
  // معلومات المهمة عند إعادة المهمة
  // ============================================================

  void _showResetTaskDialog(int index) {
    if (index < 0 || index >= tasks.length) return;

    final task = Map<String, dynamic>.from(tasks[index]);
    _showAddTaskDialog(
      initialTask: task,
      taskIndex: index,
    );
  }

  // ============================================================
  // نافذة إضافة مهمة جديدة
  // ============================================================

  // يحاول حفظ المهمة مرة إضافية عند فشل اتصال مؤقت فقط.
  // قبل إعادة الإرسال، يفحص وجود المهمة لتقليل احتمال تكرارها إذا
  // كان الخادم قد حفظها لكن الرد لم يصل إلى التطبيق.
  bool _isTemporaryConnectionError(Object error) {
    final text = error.toString().toLowerCase();
    return text.contains('connection reset') ||
        text.contains('socketexception') ||
        text.contains('failed host lookup') ||
        text.contains('connection closed') ||
        text.contains('connection aborted') ||
        text.contains('clientexception') ||
        text.contains('network is unreachable') ||
        text.contains('timed out');
  }

  Future<Map<String, dynamic>> _insertTaskWithRetry({
    required String userId,
    required Map<String, dynamic> values,
    required DateTime dueDate,
  }) async {
    final payload = <String, dynamic>{
      'user_id': userId,
      ...values,
      'color': '#1478D4',
      'due_date': _dateKey(dueDate),
    };

    Future<Map<String, dynamic>> insert() async {
      final response = await _supabase
          .from('tasks')
          .insert(payload)
          .select()
          .single();
      return Map<String, dynamic>.from(response);
    }

    try {
      return await insert();
    } catch (error) {
      if (!_isTemporaryConnectionError(error)) rethrow;

      // امنح الاتصال فرصة قصيرة للتعافي قبل التحقق وإعادة المحاولة.
      await Future<void>.delayed(const Duration(milliseconds: 700));

      try {
        final existingRows = await _supabase
            .from('tasks')
            .select()
            .eq('user_id', userId)
            .eq('title', values['title'] as String)
            .eq('time', values['time'] as String)
            .eq('tag', values['tag'] as String)
            .eq('due_date', _dateKey(dueDate))
            .eq('completed', false)
            .limit(1);

        if (existingRows.isNotEmpty) {
          return Map<String, dynamic>.from(existingRows.first);
        }
      } catch (_) {
        // إذا تعذر الفحص بسبب انقطاع الاتصال، ستحدد إعادة المحاولة
        // إن كان الخادم متاحاً؛ لا نغيّر بيانات المستخدم محلياً هنا.
      }

      // محاولة واحدة فقط؛ لا ندخل في تكرار لا نهائي.
      return await insert();
    }
  }

  void _showAddTaskDialog({
    Map<String, dynamic>? initialTask,
    int? taskIndex,
  }) {
    final nameController = TextEditingController(
      text: _safeString(initialTask?['title']),
    );
    final timeController = TextEditingController(
      text: initialTask == null ? '' : _localizedTaskTime(_safeString(initialTask['time'])),
    );
    final categoryController = TextEditingController(
      text: _safeString(initialTask?['tag']),
    );
    final emojiController = TextEditingController(
      text: _safeString(initialTask?['emoji']),
    );

    String selectedCategory = _safeString(initialTask?['tag']);
    final isReset = initialTask != null && taskIndex != null;

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) {
        return MediaQuery(
          data: MediaQuery.of(dialogContext).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.sizeOf(dialogContext).width < 600 ? 0.72 : 1.0,
            ),
          ),
          child: Directionality(
          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(dialogContext).width < 600 ? 30 : 18,
              vertical: 24,
            ),
            child: StatefulBuilder(
              builder: (dialogContext, setDialogState) {
                return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(dialogContext).width < 600 ? 350 : 520,
                    maxHeight: MediaQuery.sizeOf(dialogContext).width < 600
                        ? MediaQuery.sizeOf(dialogContext).height * 0.78
                        : 760,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 28,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(14, 14, 14, 14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        FlumeaLocalizations.of(context).text('add_new_task'),
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          color: navy,
                                          fontSize: 19,
                                          fontWeight: FontWeight.w800,
                                          height: 1.2,
                                        ),
                                      ),
                                      SizedBox(height: 7),
                                      Text(
                                        FlumeaLocalizations.of(context).text('ابدأ بخطوة صغيرة نحو هدفك الكبير'),
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          color: _subtle,
                                          fontSize: 12.6,
                                          fontWeight: FontWeight.w500,
                                          height: 1.35,
                                        ),
                                      ),
                                      SizedBox(height: 12),
                                      Container(
                                        width: 62,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: blue,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Container(
                                width: 94,
                                height: 94,
                                decoration: BoxDecoration(
                                  color: _taskAdd,
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Icon(
                                      Icons.assignment_outlined,
                                      color: blue,
                                      size: MediaQuery.sizeOf(context).width < 600 ? 58 * 0.90 : 58,
                                    ),
                                    Positioned(
                                      right: 10,
                                      bottom: 8,
                                      child: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: cyan,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.add,
                                          color: Colors.white,
                                          size: MediaQuery.sizeOf(context).width < 600 ? 23 * 0.90 : 23,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 18),

                          _modernTaskField(
                            controller: nameController,
                            label: FlumeaLocalizations.of(context).text('task_name_required'),
                            hint: '',
                            icon: Icons.edit_outlined,
                            iconBackground: _taskAdd,
                            iconColor: blue,
                          ),

                          SizedBox(height: 11),

                          GestureDetector(
                            onTap: () async {
                              // إخفاء لوحة المفاتيح أولاً حتى يظهر منتقي الوقت فوق نافذة المهمة بشكل صحيح.
                              FocusScope.of(dialogContext).unfocus();
                              await Future<void>.delayed(
                                const Duration(milliseconds: 120),
                              );

                              if (!dialogContext.mounted) return;

                              final picked = await _showFlumeaTimePicker(
                                initialTime: TimeOfDay.now(),
                              );

                              if (picked == null) {
                                return;
                              }

                              final hour = picked.hourOfPeriod == 0
                                  ? 12
                                  : picked.hourOfPeriod;
                              final minute = picked.minute
                                  .toString()
                                  .padLeft(2, '0');
                              final isArabic = FlumeaLocalizations.of(context).locale.languageCode == 'ar';
                              final period = picked.period == DayPeriod.am
                                  ? (isArabic ? 'ص' : 'AM')
                                  : (isArabic ? 'م' : 'PM');

                              setDialogState(() {
                                timeController.text = '$hour:$minute $period';
                              });
                            },
                            child: AbsorbPointer(
                              child: _modernTaskField(
                                controller: timeController,
                                label: FlumeaLocalizations.of(context).text('time_required'),
                                hint: '',
                                icon: Icons.access_time_rounded,
                                iconBackground: const Color(0xFFFFEEF0),
                                iconColor: const Color(0xFFEF5350),
                                suffixIcon: Icons.keyboard_arrow_down_rounded,
                              ),
                            ),
                          ),

                          SizedBox(height: 11),

                          GestureDetector(
                            onTap: () async {
                              final categories = [
                                'دراسة',
                                'صحة',
                                'رياضة',
                                'إنتاجية',
                                'تطوير الذات',
                                'شخصي',
                                'مراجعة',
                                'عام',
                              ];

                              final selected = await showModalBottomSheet<String>(
                                context: dialogContext,
                                backgroundColor: _surface,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(28),
                                  ),
                                ),
                                builder: (sheetContext) {
                                  return Directionality(
                                    textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                                    child: SafeArea(
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 42,
                                              height: 4,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFD9E1EA),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                            ),
                                            SizedBox(height: 14),
                                            Text(
                                              FlumeaLocalizations.of(context).text('choose_category'),
                                              style: TextStyle(
                                                color: navy,
                                                fontSize: 18,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            const SizedBox(height: 12),
                                            SizedBox(
                                              height: 310,
                                              child: GridView.builder(
                                                physics: const BouncingScrollPhysics(),
                                                itemCount: categories.length,
                                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                                  crossAxisCount: 2,
                                                  mainAxisSpacing: 12,
                                                  crossAxisSpacing: 12,
                                                  childAspectRatio: 2.45,
                                                ),
                                                itemBuilder: (context, index) {
                                                  final category = categories[index];
                                                  const categoryIcons = <String, IconData>{
                                                    'دراسة': Icons.school_rounded,
                                                    'صحة': Icons.favorite_rounded,
                                                    'رياضة': Icons.directions_bike_rounded,
                                                    'إنتاجية': Icons.bolt_rounded,
                                                    'تطوير الذات': Icons.spa_rounded,
                                                    'شخصي': Icons.person_rounded,
                                                    'مراجعة': Icons.fact_check_rounded,
                                                    'عام': Icons.folder_special_rounded,
                                                  };
                                                  const categoryColors = <String, Color>{
                                                    'دراسة': Color(0xFF6466D9),
                                                    'صحة': Color(0xFF2FB58C),
                                                    'رياضة': Color(0xFFE28A62),
                                                    'إنتاجية': Color(0xFF9B63D5),
                                                    'تطوير الذات': Color(0xFFD5A83D),
                                                    'شخصي': Color(0xFFE47C8C),
                                                    'مراجعة': Color(0xFF45A9B5),
                                                    'عام': Color(0xFF8493A5),
                                                  };
                                                  final color = categoryColors[category]!;
                                                  return Material(
                                                    color: color.withValues(alpha: .10),
                                                    borderRadius: BorderRadius.circular(15),
                                                    child: InkWell(
                                                      borderRadius: BorderRadius.circular(15),
                                                      onTap: () => Navigator.of(sheetContext).pop(category),
                                                      child: Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                                        decoration: BoxDecoration(
                                                          border: Border.all(color: color.withValues(alpha: .28), width: 1.2),
                                                          borderRadius: BorderRadius.circular(15),
                                                        ),
                                                        child: Row(
                                                          children: [
                                                            Icon(categoryIcons[category], color: color, size: 21),
                                                            const SizedBox(width: 7),
                                                            Expanded(
                                                              child: Text(
                                                                FlumeaLocalizations.of(context).text(category),
                                                                maxLines: 1,
                                                                overflow: TextOverflow.ellipsis,
                                                                textAlign: TextAlign.center,
                                                                style: TextStyle(color: navy, fontSize: 13, fontWeight: FontWeight.w800),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );

                              if (selected == null) {
                                return;
                              }

                              setDialogState(() {
                                selectedCategory = selected;
                                categoryController.text = FlumeaLocalizations.of(context).text(selected);
                              });
                            },
                            child: AbsorbPointer(
                              child: _modernTaskField(
                                controller: categoryController,
                                label: FlumeaLocalizations.of(context).text('category_required'),
                                hint: '',
                                icon: Icons.local_offer_outlined,
                                iconBackground: const Color(0xFFFFF3DD),
                                iconColor: const Color(0xFFE5A623),
                                suffixIcon:
                                    Icons.keyboard_arrow_down_rounded,
                              ),
                            ),
                          ),

                          SizedBox(height: 11),

                          _modernTaskField(
                            controller: emojiController,
                            label: FlumeaLocalizations.of(context).text('الإيموجي'),
                            hint: '',
                            icon: Icons.sentiment_satisfied_alt_outlined,
                            iconBackground: const Color(0xFFEDEBFF),
                            iconColor: const Color(0xFF6C63C7),
                          ),

                          SizedBox(height: 11),

                          SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: TextButton(
                                  onPressed: _isSavingTask
                                      ? null
                                      : () {
                                          Navigator.of(dialogContext).pop();
                                        },
                                  style: TextButton.styleFrom(
                                    backgroundColor:
                                        _softButton,
                                    foregroundColor: navy,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 15,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(19),
                                    ),
                                  ),
                                  child: Text(
                                    FlumeaLocalizations.of(context).text('cancel'),
                                    style: TextStyle(
                                      color: navy,
                                      fontSize: 14.4,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                flex: 1,
                                child: ElevatedButton.icon(
                                  onPressed: _isSavingTask
                                      ? null
                                      : () async {
                                          final name =
                                              nameController.text.trim();

                                          if (name.isEmpty) {
                                            FlumeaNotificationService.showTopMessage(context, FlumeaLocalizations.of(context).text('اكتب اسم المهمة أولاً'));
                                            return;
                                          }

                                          final time =
                                              timeController.text.trim();
                                          if (time.isEmpty || time == 'بدون وقت') {
                                            FlumeaNotificationService.showTopMessage(
                                              context,
                                              'يرجى تحديد وقت للمهمة',
                                            );
                                            return;
                                          }
                                          final category =
                                              selectedCategory.isEmpty
                                                  ? categoryController.text.trim()
                                                  : selectedCategory;
                                          final emoji =
                                              emojiController.text.trim();
                                          setState(() {
                                            _isSavingTask = true;
                                          });

                                          try {
                                            final userId =
                                                _supabase.auth.currentUser?.id;
                                            if (userId == null) {
                                              throw Exception('يجب تسجيل الدخول أولاً');
                                            }

                                            final values = {
                                              'title': name,
                                              'description': _safeString(
                                                initialTask?['description'],
                                              ),
                                              'time': time,
                                              'tag': category.isEmpty
                                                  ? 'عام'
                                                  : category,
                                              'emoji': emoji.isEmpty
                                                  ? '📝'
                                                  : emoji,
                                              'completed': false,
                                            };

                                            if (isReset) {
                                              final id = _safeString(initialTask['id']);
                                              if (id.isEmpty) {
                                                throw Exception('معرّف المهمة غير موجود');
                                              }

                                              final response = await _supabase
                                                  .from('tasks')
                                                  .update(values)
                                                  .eq('id', id)
                                                  .eq('user_id', userId)
                                                  .select()
                                                  .single();

                                              final updatedTask =
                                                  Map<String, dynamic>.from(response);

                                              if (!mounted) return;

                                              setState(() {
                                                tasks[taskIndex] = updatedTask;
                                                _isSavingTask = false;
                                              });

                                              await _loadActiveDays();
                                              FlumeaNavigationController.notifyDataChanged();
                                              await FlumeaNotificationService.instance
                                                  .scheduleTaskReminder(
                                                taskId: id,
                                                title: _safeString(updatedTask['title']),
                                                time: _safeString(updatedTask['time']),
                                                dueDate: _safeString(updatedTask['due_date']),
                                              );

                                              if (!mounted) return;
                                              if (!dialogContext.mounted) return;
                                              Navigator.of(dialogContext).pop();

                                              if (!mounted) return;
                                              FlumeaNotificationService.showTopMessage(
                                                context,
                                                FlumeaLocalizations.of(context).text('تم تحديث المهمة وإعادتها بنجاح ✅'),
                                              );
                                            } else {
                                              final newTask = await _insertTaskWithRetry(
                                                userId: userId,
                                                values: values,
                                                dueDate: _selectedDate,
                                              );

                                              if (!mounted) return;

                                              setState(() {
                                                tasks.add(newTask);
                                                _isSavingTask = false;
                                              });
                                              FlumeaNavigationController.notifyDataChanged();
                                              await FlumeaNotificationService.instance
                                                  .scheduleTaskReminder(
                                                taskId: _safeString(newTask['id']),
                                                title: _safeString(newTask['title']),
                                                time: _safeString(newTask['time']),
                                                dueDate: _safeString(newTask['due_date']),
                                              );

                                              if (!dialogContext.mounted) return;
                                              Navigator.of(dialogContext).pop();

                                              FlumeaNotificationService.showTopMessage(
                                                context,
                                                FlumeaLocalizations.of(context).text('تم حفظ المهمة بنجاح ✅'),
                                              );

                                            }
                                          } catch (error) {
                                            if (!mounted) {
                                              return;
                                            }

                                            setState(() {
                                              _isSavingTask = false;
                                            });

                                            final message = _isTemporaryConnectionError(error)
                                                ? FlumeaLocalizations.of(context).text('تعذر الاتصال بالخادم مؤقتاً. لم تُحفظ المهمة بعد؛ تحقق من الاتصال وحاول مجدداً.')
                                                : FlumeaLocalizations.of(context).text('تعذر حفظ المهمة. تحقق من بيانات المهمة وحاول مرة أخرى.');
                                            FlumeaNotificationService.showTopMessage(context, message);
                                          }
                                        },
                                  icon: Icon(
                                    Icons.add,
                                    size: MediaQuery.sizeOf(context).width < 600 ? 23 * 0.90 : 23,
                                  ),
                                  label: Text(
                                    FlumeaLocalizations.of(context).text('add_new_task'),
                                    style: TextStyle(
                                      fontSize: 14.4,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: blue,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        const Color(0xFFB8CBE0),
                                    disabledForegroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 15,
                                    ),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(19),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ));
      },
    );
  }

  Widget _modernTaskField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color iconBackground,
    required Color iconColor,
    IconData? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _inputBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _inputBorder,
          width: 1.2,
        ),
      ),
      child: TextField(
        controller: controller,
        textAlign: TextAlign.right,
        contextMenuBuilder: _arabicContextMenuBuilder,
        style: TextStyle(
          color: navy,
          fontSize: 14.4,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint.isEmpty ? null : hint,
          hintStyle: TextStyle(
            color: Color(0xFF8B98A8),
            fontSize: 12.6,
          ),
          labelText: label,
          labelStyle: TextStyle(
            color: navy,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 17,
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.only(
              left: 10,
              right: 12,
            ),
            child: Align(
              widthFactor: 1,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: MediaQuery.sizeOf(context).width < 600 ? 22 * 0.90 : 22,
                ),
              ),
            ),
          ),
          suffixIcon: suffixIcon == null
              ? null
              : Icon(
                  suffixIcon,
                  color: navy,
                  size: MediaQuery.sizeOf(context).width < 600 ? 25 * 0.90 : 25,
                ),
        ),
      ),
    );
  }

  // ============================================================
  // حقول نافذة إضافة المهمة
  // ============================================================

  // ============================================================
  // أهداف الأسبوع
  // ============================================================

  Widget _buildWeeklyGoals() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                FlumeaLocalizations.of(context).text('weekly_goals'),
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: navy,
                  fontSize: 15.3,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 7),
              Icon(
                Icons.flag_outlined,
                color: navy,
                size: MediaQuery.sizeOf(context).width < 600 ? 21 * 0.90 : 21,
              ),
            ],
          ),
          if (_weeklyGoals.isEmpty) ...[
            const SizedBox(height: 18),
            Text(
              FlumeaLocalizations.of(context).text('no_weekly_goals'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _subtle,
                fontSize: 11.7,
              ),
            ),
          ] else ...[
            const SizedBox(height: 16),
            ...List.generate(
              _weeklyGoals.length,
              (index) => Padding(
                padding: EdgeInsets.only(
                  bottom: index == _weeklyGoals.length - 1 ? 0 : 10,
                ),
                child: _goalRow(index, _weeklyGoals[index]),
              ),
            ),
          ],
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _weeklyGoals.length >= 3
                ? null
                : _showAddWeeklyGoalDialog,
            icon: Icon(
              _weeklyGoals.length >= 3
                  ? Icons.block_outlined
                  : Icons.add,
              size: MediaQuery.sizeOf(context).width < 600 ? 20 * 0.90 : 20,
            ),
            label: Text(
              _weeklyGoals.length >= 3 ? FlumeaLocalizations.of(context).text('الحد الأقصى 3 أهداف') : FlumeaLocalizations.of(context).text('add_goal'),
              style: const TextStyle(
                fontSize: 12.6,
                fontWeight: FontWeight.w800,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: blue,
              disabledForegroundColor: _subtle,
              side: BorderSide(color: blue, width: 1.3),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalRow(int index, Map<String, dynamic> goal) {
    final title = _safeString(goal['title'], fallback: FlumeaLocalizations.of(context).text('weekly_goal'));
    final current = (goal['current'] as int?) ?? 0;
    const total = 1;
    final completed = current >= total;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: completed ? _habitDone : _habitUndone,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: completed ? _habitDoneBorder : _habitUndoneBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: completed
                  ? cyan.withValues(alpha: 0.12)
                  : blue.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              completed ? Icons.check : Icons.flag_outlined,
              color: completed ? cyan : blue,
              size: MediaQuery.sizeOf(context).width < 600 ? 20 * 0.90 : 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: navy,
                fontSize: 12.6,
                fontWeight: FontWeight.w700,
                decoration: completed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            tooltip: FlumeaLocalizations.of(context).text('goal_options'),
            padding: EdgeInsets.zero,
            icon: Icon(
              Icons.more_vert_rounded,
              color: _subtle,
              size: MediaQuery.sizeOf(context).width < 600 ? 21 * 0.90 : 21,
            ),
            color: _surface,
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: _border),
            ),
            onSelected: (value) async {
              if (value == 'view') {
                _showGoalDetails(title, completed);
              } else if (value == 'reset') {
                _showResetGoalDialog(index);
              } else if (value == 'delete') {
                setState(() {
                  _weeklyGoals.removeAt(index);
                });
                await _saveWeeklyGoals();
                if (mounted) {
                  FlumeaNotificationService.showTopMessage(
                    context,
                    FlumeaLocalizations.of(context).text('تم حذف الهدف'),
                  );
                }
              }
            },
            itemBuilder: (context) => [
              _menuItem(value: 'view', icon: Icons.visibility_outlined, iconColor: blue, label: FlumeaLocalizations.of(context).text('view_goal')),
              _menuItem(value: 'reset', icon: Icons.refresh_rounded, iconColor: cyan, label: FlumeaLocalizations.of(context).text('reset_goal')),
              _menuItem(value: 'delete', icon: Icons.delete_outline_rounded, iconColor: const Color(0xFFD64545), label: FlumeaLocalizations.of(context).text('delete_goal'), destructive: true),
            ],
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () async {
              setState(() {
                _weeklyGoals[index]['current'] = completed ? 0 : 1;
              });
              await _saveWeeklyGoals();
            },
            child: Container(
              width: 23,
              height: 23,
              decoration: BoxDecoration(
                color: completed ? cyan : _softButton,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: completed ? cyan : _unselectedControlBorder,
                  width: 1.5,
                ),
              ),
              child: completed
                  ? Icon(
                      Icons.check,
                      color: Colors.white,
                      size: MediaQuery.sizeOf(context).width < 600 ? 16 * 0.90 : 16,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  void _showGoalDetails(String title, bool completed) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) => Directionality(
        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
        child: AlertDialog(
          backgroundColor: _surface,
          elevation: 12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: BorderSide(color: _border),
          ),
          title: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: blue.withValues(alpha: _isDark ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(Icons.flag_outlined, color: blue, size: 25),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  FlumeaLocalizations.of(context).text('goal_details'),
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: navy,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: completed
                      ? cyan.withValues(alpha: _isDark ? 0.14 : 0.08)
                      : blue.withValues(alpha: _isDark ? 0.14 : 0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: completed ? cyan.withValues(alpha: 0.35) : _border,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(
                      completed ? Icons.check_circle_outline : Icons.flag_outlined,
                      color: completed ? cyan : blue,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      completed ? 'تم إنجاز الهدف' : 'الهدف غير مكتمل',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                FlumeaLocalizations.of(context).text('close'),
                style: TextStyle(color: blue, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showResetGoalDialog(int index) {
    if (index < 0 || index >= _weeklyGoals.length) return;

    _showAddWeeklyGoalDialog(goalIndex: index);
  }

  void _showAddWeeklyGoalDialog({
    int? goalIndex,
  }) {
    final initialTitle = goalIndex != null &&
            goalIndex >= 0 &&
            goalIndex < _weeklyGoals.length
        ? _safeString(_weeklyGoals[goalIndex]['title'])
        : '';
    final titleController = TextEditingController(text: initialTitle);
    final isReset = goalIndex != null;

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) {
        return MediaQuery(
          data: MediaQuery.of(dialogContext).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.sizeOf(dialogContext).width < 600 ? 0.72 : 1.0,
            ),
          ),
          child: Directionality(
          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
          child: AlertDialog(
            insetPadding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(dialogContext).width < 600 ? 48 : 40,
              vertical: 24,
            ),
            backgroundColor: _surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
            ),
            title: Text(
              FlumeaLocalizations.of(context).text('إضافة هدف أسبوعي'),
              textAlign: TextAlign.right,
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            content: TextField(
              controller: titleController,
              textAlign: TextAlign.right,
              contextMenuBuilder: _arabicContextMenuBuilder,
              style: TextStyle(color: navy),
              decoration: InputDecoration(
                labelText: FlumeaLocalizations.of(context).text('اسم الهدف'),
                hintText: FlumeaLocalizations.of(context).text('اسم الهدف'),
                hintStyle: TextStyle(color: _subtle),
                labelStyle: TextStyle(color: navy),
                filled: true,
                fillColor: _inputBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: _inputBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: _inputBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: blue, width: 1.5),
                ),
              ),
            ),
            actionsAlignment: MainAxisAlignment.spaceBetween,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(FlumeaLocalizations.of(context).text('cancel'), style: TextStyle(color: _subtle)),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  final title = titleController.text.trim();
                  if (title.isEmpty) {
                    return;
                  }

                  if (isReset) {
                    if (goalIndex < 0 || goalIndex >= _weeklyGoals.length) {
                      return;
                    }

                    setState(() {
                      _weeklyGoals[goalIndex]['title'] = title;
                      _weeklyGoals[goalIndex]['current'] = 0;
                    });

                    await _saveWeeklyGoals();

                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext);

                    if (mounted) {
                      FlumeaNotificationService.showTopMessage(
                        context,
                        'تم تحديث الهدف وإعادته بنجاح ✅',
                      );
                    }
                    return;
                  }

                  if (_weeklyGoals.length >= 3) {
                    return;
                  }

                  const colors = [
                    blue,
                    cyan,
                    Color(0xFF8E44AD),
                  ];
                  final colorIndex = _weeklyGoals.length.clamp(0, 2);

                  setState(() {
                    _weeklyGoals.add({
                      'title': title,
                      'current': 0,
                      'total': 1,
                      'color': '#${colors[colorIndex].toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}',
                    });
                  });

                  await _saveWeeklyGoals();

                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);
                },
                icon: const Icon(Icons.add),
                label: Text(FlumeaLocalizations.of(context).text('add')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ],
          ),
        ));
      },
    );
  }

  // ============================================================
  // عادات اليوم
  // ============================================================

  Widget _buildDailyHabits() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                FlumeaLocalizations.of(context).text('habits_today'),
                style: TextStyle(
                  color: navy,
                  fontSize: 15.3,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 7),
              Icon(
                Icons.repeat,
                color: navy,
                size: MediaQuery.sizeOf(context).width < 600 ? 21 * 0.90 : 21,
              ),
            ],
          ),
          SizedBox(height: 16),
          if (habits.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                FlumeaLocalizations.of(context).text('no_habits'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF7B8798),
                  fontSize: 11.7,
                ),
              ),
            )
          else
            ...List.generate(
              habits.length,
              (index) {
                final habit = habits[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == habits.length - 1 ? 0 : 10,
                  ),
                  child: _buildHabitRow(
                    id: _safeString(habit['id']),
                    title: _safeString(habit['title']),
                    icon: _safeIcon(habit['icon']),
                    completed: _safeBool(habit['completed']),
                  ),
                );
              },
            ),
          SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _isSavingHabit ? null : _showAddHabitDialog,
            icon: Icon(
              _isSavingHabit ? Icons.hourglass_top : Icons.add,
              size: MediaQuery.sizeOf(context).width < 600 ? 20 * 0.90 : 20,
            ),
            label: Text(
              _isSavingHabit ? FlumeaLocalizations.of(context).text('جاري الحفظ...') : FlumeaLocalizations.of(context).text('add_habit'),
              style: TextStyle(
                fontSize: 12.6,
                fontWeight: FontWeight.w800,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: blue,
              side: BorderSide(
                color: blue,
                width: 1.3,
              ),
              padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // معلومات العادة عند إعادة العادة
  // ============================================================

  void _showResetHabitDialog(String id) {
    final index = habits.indexWhere(
      (habit) => _safeString(habit['id']) == id,
    );
    if (index == -1) return;

    final habit = Map<String, dynamic>.from(habits[index]);
    _showAddHabitDialog(
      initialHabit: habit,
      habitId: id,
    );
  }


  void _showHabitDetails(String title, bool completed, IconData icon) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
        child: AlertDialog(
          backgroundColor: _surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26), side: BorderSide(color: _border)),
          title: Text(FlumeaLocalizations.of(context).text('habit_details'), textAlign: TextAlign.right, style: TextStyle(color: navy, fontWeight: FontWeight.w800)),
          content: Row(
            children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: blue.withValues(alpha: _isDark ? .16 : .08), shape: BoxShape.circle), child: Icon(icon, color: blue)),
              const SizedBox(width: 12),
              Expanded(child: Text(title, textAlign: TextAlign.right, style: TextStyle(color: navy, fontSize: 17, fontWeight: FontWeight.w800, height: 1.4))),
            ],
          ),
          actions: [TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(FlumeaLocalizations.of(context).text('close'), style: TextStyle(color: blue, fontWeight: FontWeight.w800)))],
        ),
      ),
    );
  }

  // ============================================================
  // بطاقة العادة
  // ============================================================

  Widget _buildHabitRow({
    required String title,
    required IconData icon,
    required bool completed,
    required String id,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: completed
            ? _habitDone
            : _habitUndone,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: completed
              ? _habitDoneBorder
              : _habitUndoneBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: completed
                  ? cyan.withValues(alpha: 0.12)
                  : blue.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              completed ? Icons.check : icon,
              color: completed ? cyan : blue,
              size: MediaQuery.sizeOf(context).width < 600 ? 20 * 0.90 : 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: navy,
                fontSize: 12.6,
                fontWeight: FontWeight.w700,
                decoration: completed
                    ? TextDecoration.lineThrough
                    : null,
                decorationColor: navy,
              ),
            ),
          ),
          SizedBox(width: 4),
          PopupMenuButton<String>(
            tooltip: FlumeaLocalizations.of(context).text('habit_options'),
            padding: EdgeInsets.zero,
            icon: Icon(
              Icons.more_vert_rounded,
              color: _subtle,
              size: MediaQuery.sizeOf(context).width < 600 ? 21 * 0.90 : 21,
            ),
            color: _surface,
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: _border),
            ),
            onSelected: (value) async {
              if (value == 'view') {
                _showHabitDetails(title, completed, icon);
              } else if (value == 'reset') {
                _showResetHabitDialog(id);
              } else if (value == 'delete') {
                await _deleteHabit(id);
              }
            },
            itemBuilder: (context) => [
              _menuItem(value: 'view', icon: Icons.visibility_outlined, iconColor: blue, label: FlumeaLocalizations.of(context).text('view_habit')),
              _menuItem(value: 'reset', icon: Icons.refresh_rounded, iconColor: cyan, label: FlumeaLocalizations.of(context).text('reset_habit')),
              _menuItem(value: 'delete', icon: Icons.delete_outline_rounded, iconColor: const Color(0xFFD64545), label: FlumeaLocalizations.of(context).text('delete_habit'), destructive: true),
            ],
          ),
          SizedBox(width: 4),
          GestureDetector(
            onTap: () => _toggleHabit(id, completed),
            child: Container(
              width: 23,
              height: 23,
              decoration: BoxDecoration(
                color: completed ? cyan : _softButton,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: completed
                      ? cyan
                      : _unselectedControlBorder,
                  width: 1.5,
                ),
              ),
              child: completed
                  ? Icon(
                      Icons.check,
                      color: Colors.white,
                      size: MediaQuery.sizeOf(context).width < 600 ? 16 * 0.90 : 16,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // نافذة إضافة عادة
  // ============================================================

  void _showAddHabitDialog({
    Map<String, dynamic>? initialHabit,
    String? habitId,
  }) {
    final nameController = TextEditingController(
      text: _safeString(initialHabit?['title']),
    );
    final isReset = initialHabit != null && habitId != null;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return MediaQuery(
          data: MediaQuery.of(dialogContext).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.sizeOf(dialogContext).width < 600 ? 0.72 : 1.0,
            ),
          ),
          child: Directionality(
          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
          child: AlertDialog(
            insetPadding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(dialogContext).width < 600 ? 48 : 40,
              vertical: 24,
            ),
            backgroundColor: _surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            title: Text(
              FlumeaLocalizations.of(context).text('add_new_habit'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            content: _habitDialogField(
              controller: nameController,
              label: FlumeaLocalizations.of(context).text('habit_name'),
              icon: Icons.repeat,
            ),
            actionsPadding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              16,
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: _softButton,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        FlumeaLocalizations.of(context).text('cancel'),
                        style: TextStyle(
                          color: navy,
                          fontSize: 14.4,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSavingHabit
                          ? null
                          : () async {
                              final name = nameController.text.trim();
                              if (name.isEmpty) {
                                return;
                              }

                              setState(() {
                                _isSavingHabit = true;
                              });

                              try {
                                if (isReset) {
                                  final userId = _supabase.auth.currentUser?.id;
                                  if (userId == null) {
                                    throw Exception('يجب تسجيل الدخول أولاً');
                                  }

                                  final response = await _supabase
                                      .from('habits')
                                      .update({
                                        'name': name,
                                        'completed': false,
                                      })
                                      .eq('id', habitId)
                                      .eq('user_id', userId)
                                      .select()
                                      .single();

                                  final updated = _habitMap(
                                    Map<String, dynamic>.from(response),
                                  );

                                  if (!mounted) return;

                                  final index = habits.indexWhere(
                                    (habit) =>
                                        _safeString(habit['id']) == habitId,
                                  );

                                  setState(() {
                                    if (index != -1) {
                                      habits[index] = updated;
                                    }
                                    _isSavingHabit = false;
                                  });

                                  await _loadActiveDays();
                                  FlumeaNavigationController.notifyDataChanged();

                                  if (!mounted) return;
                                  if (!dialogContext.mounted) return;
                                  Navigator.pop(dialogContext);

                                  if (!mounted) return;
                                  FlumeaNotificationService.showTopMessage(
                                    context,
                                    FlumeaLocalizations.of(context).text('تم تحديث العادة وإعادتها بنجاح ✅'),
                                  );
                                } else {
                                  final created =
                                      await _habitService.addHabit(
                                    name: name,
                                    description: '',
                                    completed: false,
                                  );

                                  if (!mounted) return;

                                  setState(() {
                                    habits.add(_habitMap(created));
                                    _isSavingHabit = false;
                                  });
                                  FlumeaNavigationController.notifyDataChanged();

                                  if (!dialogContext.mounted) return;
                                  Navigator.pop(dialogContext);

                                  if (!mounted) return;

                                  FlumeaNotificationService.showTopMessage(
                                    context,
                                    FlumeaLocalizations.of(context).text('تم حفظ العادة بنجاح ✅'),
                                  );

                                }
                              } catch (error) {
                                if (!mounted) {
                                  return;
                                }

                                setState(() {
                                  _isSavingHabit = false;
                                });

                                FlumeaNotificationService.showTopMessage(context, FlumeaLocalizations.of(context).text('تعذر حفظ العادة') + ': $error');
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: blue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        FlumeaLocalizations.of(context).text('add'),
                        style: TextStyle(
                          fontSize: 14.4,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ));
      },
    );
  }

  // ============================================================
  // حقل نافذة إضافة العادة
  // ============================================================

  Widget _habitDialogField({
    required TextEditingController
        controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller:
          controller,
      textAlign:
          TextAlign.right,
      contextMenuBuilder:
          _arabicContextMenuBuilder,
      decoration:
          InputDecoration(
        labelText:
            label,
        prefixIcon:
            Icon(
          icon,
          color: blue,
        ),
        border:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            18,
          ),
        ),
        focusedBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            18,
          ),
          borderSide:
              BorderSide(
            color: blue,
            width: 2,
          ),
        ),
      ),
    );
  }
}
