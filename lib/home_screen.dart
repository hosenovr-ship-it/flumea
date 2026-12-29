import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'bottom_navigation.dart';
import 'flumea_navigation_controller.dart';
import 'food_tracking_screen.dart';
import 'services/flumea_notification_service.dart';
import 'flumea_localizations.dart';
import 'language_controller.dart';

class HomeScreen extends StatefulWidget {
  static const darkBlue = Color(0xFF102A4C);
  static const blue = Color(0xFF2870B5);
  static const green = Color(0xFF18B56A);
  static const teal = Color(0xFF32C6B4);
  static const grayText = Color(0xFF7B8798);

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const darkBlue = Color(0xFF102A4C);
  static const blue = Color(0xFF2870B5);
  static const green = Color(0xFF18B56A);
  static const teal = Color(0xFF32C6B4);
  static const grayText = Color(0xFF7B8798);

  final _supabase = Supabase.instance.client;

  bool _loading = true;
  String _profileName = '';
  String? _profileAvatarUrl;
  List<Map<String, dynamic>> _tasks = [];
  List<Map<String, dynamic>> _habits = [];
  final Map<String, bool> _habitCompleted = {};

  int _foodTotalCalories = 0;
  int _foodSelectedCalories = 0;
  final Map<String, int> _mealCalories = {
    'الفطور': 0,
    'الغداء': 0,
    'العشاء': 0,
    'وجبة خفيفة': 0,
  };

  @override
  void initState() {
    super.initState();
    // All four main tabs are mounted by FlumeaShell at app startup, so this
    // initial request starts together with the other tabs' initial requests.
    _loadHomeData(useCache: true);
    FlumeaNavigationController.dataVersion.addListener(_handleSharedDataChange);
    FlumeaNavigationController.taskCompletion.addListener(_handleTaskCompletionChange);
    FlumeaNavigationController.habitCompletion.addListener(_handleHabitCompletionChange);
  }

  void _handleSharedDataChange() {
    // Reload only after a successful data mutation (add/delete/edit).
    _loadHomeData();
  }

  void _handleTaskCompletionChange() {
    final updates = FlumeaNavigationController.taskCompletion.value;
    var changed = false;
    for (final task in _tasks) {
      final id = task['id']?.toString();
      if (id != null && updates.containsKey(id) &&
          task['completed'] != updates[id]) {
        task['completed'] = updates[id];
        changed = true;
      }
    }
    if (changed && mounted) {
      setState(() {});
      _persistTaskCache();
    }
  }

  Future<void> _persistTaskCache() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'flumea_home_tasks_${userId}_${_today()}',
      jsonEncode(_tasks),
    );
  }

  Future<void> _persistHabitCache() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'flumea_home_habit_states_${userId}_${_today()}',
      jsonEncode(_habitCompleted),
    );
  }

  String _todayDateKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  void _handleHabitCompletionChange() {
    final updates = FlumeaNavigationController.habitCompletion.value;
    final dateKey = _todayDateKey();
    var changed = false;
    for (final entry in updates.entries) {
      if (!entry.key.endsWith('|$dateKey')) continue;
      final habitId = entry.key.substring(0, entry.key.length - dateKey.length - 1);
      if (_habitCompleted[habitId] != entry.value) {
        _habitCompleted[habitId] = entry.value;
        changed = true;
      }
    }
    if (changed && mounted) {
      setState(() {});
      _persistHabitCache();
    }
  }

  @override
  void dispose() {
    FlumeaNavigationController.dataVersion.removeListener(_handleSharedDataChange);
    FlumeaNavigationController.taskCompletion.removeListener(_handleTaskCompletionChange);
    FlumeaNavigationController.habitCompletion.removeListener(_handleHabitCompletionChange);
    super.dispose();
  }

  String _today() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  Future<void> _loadHomeData({bool useCache = false}) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    // Show the last saved profile immediately; refresh it from Supabase below.
    // This prevents the name/avatar from appearing only after a network round-trip.
    final prefs = await SharedPreferences.getInstance();
    final cachedName = prefs.getString('flumea_home_name_${user.id}') ?? '';
    final cachedAvatar = prefs.getString('flumea_home_avatar_${user.id}');

    // On cold launch, render the last known tasks and habits from local storage
    // before contacting Supabase. This is a display cache only: the existing
    // completion notifiers and Supabase writes remain the source of truth.
    if (useCache) {
      try {
        final cachedTasks = prefs.getString('flumea_home_tasks_${user.id}_${_today()}');
        final cachedHabits = prefs.getString('flumea_home_habits_${user.id}');
        final cachedCompletions = prefs.getString('flumea_home_habit_states_${user.id}_${_today()}');
        if (cachedTasks != null) {
          _tasks = List<Map<String, dynamic>>.from(
            (jsonDecode(cachedTasks) as List).map((item) => Map<String, dynamic>.from(item as Map)),
          );
        }
        if (cachedHabits != null) {
          _habits = List<Map<String, dynamic>>.from(
            (jsonDecode(cachedHabits) as List).map((item) => Map<String, dynamic>.from(item as Map)),
          );
        }
        if (cachedCompletions != null) {
          final decoded = Map<String, dynamic>.from(jsonDecode(cachedCompletions) as Map);
          _habitCompleted
            ..clear()
            ..addAll(decoded.map((key, value) => MapEntry(key, value == true)));
        } else {
          for (final habit in _habits) {
            final id = habit['id']?.toString();
            if (id != null) {
              _habitCompleted[id] = prefs.getBool('flumea_habit_done_${user.id}_${id}_${_today()}') ?? false;
            }
          }
        }
      } catch (e) {
        debugPrint('FLUMEA local home cache read error: $e');
      }
    }

    // The first frame uses the local snapshot; Supabase refreshes it below.
    if (mounted) {
      setState(() {
        _profileName = cachedName;
        _profileAvatarUrl = cachedAvatar;
        _loading = false;
      });
    }

    // Keep the locally rendered snapshot if a background request fails.
    List<Map<String, dynamic>> tasks = List<Map<String, dynamic>>.from(_tasks);
    List<Map<String, dynamic>> habits = List<Map<String, dynamic>>.from(_habits);
    final completedMap = <String, bool>{..._habitCompleted};
    String profileName = cachedName;
    String? profileAvatarUrl = cachedAvatar;
    int foodTotalCalories = 0;
    int foodSelectedCalories = 0;
    final mealCalories = <String, int>{
      'الفطور': 0,
      'الغداء': 0,
      'العشاء': 0,
      'وجبة خفيفة': 0,
    };

    // Run independent Supabase requests concurrently instead of waiting
    // for profile -> tasks -> habits -> food one after another.
    Future<void> loadProfile() async {
      try {
        final profile = await _supabase
            .from('profiles')
            .select('full_name,avatar_url')
            .eq('id', user.id)
            .maybeSingle();
        profileName = profile?['full_name']?.toString().trim() ?? '';
        profileAvatarUrl = profile?['avatar_url']?.toString();
        if (mounted) {
          setState(() {
            _profileName = profileName;
            _profileAvatarUrl = profileAvatarUrl;
            _loading = false;
          });
        }
        await prefs.setString('flumea_home_name_${user.id}', profileName);
        if (profileAvatarUrl != null && profileAvatarUrl!.isNotEmpty) {
          await prefs.setString('flumea_home_avatar_${user.id}', profileAvatarUrl!);
        } else {
          await prefs.remove('flumea_home_avatar_${user.id}');
        }
      } catch (e) {
        debugPrint('FLUMEA profile load error: $e');
      }
    }

    Future<void> loadTasks() async {
      try {
        final response = await _supabase
            .from('tasks')
            .select('id,title,description,completed,priority,due_date,user_id,time,tag,emoji,color')
            .eq('user_id', user.id)
            .eq('due_date', _today())
            .order('time')
            .limit(50);
        tasks = List<Map<String, dynamic>>.from(response);
        await prefs.setString(
          'flumea_home_tasks_${user.id}_${_today()}',
          jsonEncode(tasks),
        );
        if (mounted) {
          setState(() => _tasks = List<Map<String, dynamic>>.from(tasks));
        }
      } catch (e) {
        debugPrint('FLUMEA tasks load error: $e');
      }
    }

    Future<void> loadHabits() async {
      try {
        final response = await _supabase
            .from('habits')
            .select('id,name,description,created_at,user_id,completed')
            .eq('user_id', user.id)
            .order('created_at', ascending: true);
        habits = List<Map<String, dynamic>>.from(response);
        await prefs.setString('flumea_home_habits_${user.id}', jsonEncode(habits));
        final now = DateTime.now();
        final dateKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        for (final habit in habits) {
          final id = habit['id']?.toString();
          if (id != null && id.isNotEmpty) {
            completedMap[id] = prefs.getBool('flumea_habit_done_${user.id}_${id}_$dateKey') ?? false;
          }
        }
        await prefs.setString(
          'flumea_home_habit_states_${user.id}_$dateKey',
          jsonEncode(completedMap),
        );
        if (mounted) {
          setState(() {
            _habits = List<Map<String, dynamic>>.from(habits);
            _habitCompleted
              ..clear()
              ..addAll(completedMap);
          });
        }
      } catch (e) {
        debugPrint('FLUMEA habits load error: $e');
      }
    }

    Future<void> loadFood() async {
      try {
        final response = await _supabase
            .from('food_logs')
            .select('meal_type,calories,selected')
            .eq('user_id', user.id)
            .eq('logged_date', _today());
        for (final row in response) {
          final calories = row['calories'] is num
              ? (row['calories'] as num).toInt()
              : int.tryParse(row['calories']?.toString() ?? '') ?? 0;
          final meal = row['meal_type']?.toString() ?? '';
          foodTotalCalories += calories;
          if (row['selected'] == true) foodSelectedCalories += calories;
          if (mealCalories.containsKey(meal)) {
            mealCalories[meal] = (mealCalories[meal] ?? 0) + calories;
          }
        }
        if (mounted) {
          setState(() {
            _foodTotalCalories = foodTotalCalories;
            _foodSelectedCalories = foodSelectedCalories;
            _mealCalories
              ..clear()
              ..addAll(mealCalories);
          });
        }
      } catch (e) {
        debugPrint('FLUMEA food logs load error: $e');
      }
    }

    await Future.wait([loadProfile(), loadTasks(), loadHabits(), loadFood()]);
    if (!mounted) return;

    setState(() {
      _profileName = profileName;
      _profileAvatarUrl = profileAvatarUrl;
      _tasks = tasks;
      _habits = habits;
      _habitCompleted
        ..clear()
        ..addAll(completedMap);
      _foodTotalCalories = foodTotalCalories;
      _foodSelectedCalories = foodSelectedCalories;
      _mealCalories
        ..clear()
        ..addAll(mealCalories);
      _loading = false;
    });

    // Notifications are maintenance work; don't make the visible screen wait for them.
    Future(() async {
      try {
        await FlumeaNotificationService.instance.syncHabitReminders(
          hasHabits: habits.isNotEmpty,
          allHabitsCompleted: habits.isNotEmpty &&
              habits.every((habit) => completedMap[habit['id']?.toString()] == true),
        );
        // Schedule independent task reminders concurrently. This maintenance
        // runs after the data is already visible and must never serialize work.
        await Future.wait(
          tasks.where((task) => task['completed'] != true).map((task) {
            return FlumeaNotificationService.instance.scheduleTaskReminder(
              taskId: task['id']?.toString() ?? '',
              title: task['title']?.toString() ?? '',
              time: task['time']?.toString() ?? '',
              dueDate: task['due_date']?.toString() ?? _today(),
            );
          }),
        );
      } catch (e) {
        debugPrint('FLUMEA reminder sync error: $e');
      }
    });
  }

  Future<void> _toggleTask(Map<String, dynamic> task) async {
    final id = task['id']?.toString();
    if (id == null) return;

    final oldValue = task['completed'] == true;
    final newValue = !oldValue;

    setState(() => task['completed'] = newValue);
    FlumeaNavigationController.publishTaskCompletion(id, newValue);
    _persistTaskCache();

    try {
      await _supabase.from('tasks').update({'completed': newValue}).eq('id', id);
      FlumeaNavigationController.notifyDataChanged();
      if (newValue) {
        await FlumeaNotificationService.instance.cancelTaskReminder(id);
      } else {
        await FlumeaNotificationService.instance.scheduleTaskReminder(
          taskId: id,
          title: task['title']?.toString() ?? '',
          time: task['time']?.toString() ?? '',
          dueDate: task['due_date']?.toString() ?? _today(),
        );
      }

    } catch (e) {
      FlumeaNavigationController.publishTaskCompletion(id, oldValue);
      if (!mounted) return;
      setState(() => task['completed'] = oldValue);
      FlumeaNotificationService.showTopMessage(context, FlumeaLocalizations.of(context).text('save_task_error'));
    }
  }

  Future<void> _toggleHabit(Map<String, dynamic> habit) async {
    final user = _supabase.auth.currentUser;
    final habitId = habit['id']?.toString();
    if (user == null || habitId == null) return;

    final oldValue = _habitCompleted[habitId] == true;
    final newValue = !oldValue;
    final now = DateTime.now();
    final dateKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final dailyKey = 'flumea_habit_done_${user.id}_${habitId}_$dateKey';

    setState(() => _habitCompleted[habitId] = newValue);
    final localPrefs = await SharedPreferences.getInstance();
    await localPrefs.setBool(dailyKey, newValue);
    await localPrefs.setString(
      'flumea_home_habit_states_${user.id}_$dateKey',
      jsonEncode(_habitCompleted),
    );
    FlumeaNavigationController.publishHabitCompletion('$habitId|$dateKey', newValue);

    try {
      // This is the same per-day key used by PlanScreen.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(dailyKey, newValue);

      // Keep the Supabase status and daily log in sync when available.
      try {
        await _supabase
            .from('habits')
            .update({'completed': newValue})
            .eq('id', habitId)
            .eq('user_id', user.id);
      } catch (e) {
        debugPrint('FLUMEA habit status sync error: $e');
      }

      try {
        final existing = await _supabase
            .from('habit_logs')
            .select('id')
            .eq('habit_id', habitId)
            .eq('user_id', user.id)
            .eq('completed_date', dateKey)
            .maybeSingle();

        if (existing != null) {
          await _supabase
              .from('habit_logs')
              .update({'completed': newValue})
              .eq('id', existing['id']);
        } else {
          await _supabase.from('habit_logs').insert({
            'habit_id': habitId,
            'user_id': user.id,
            'completed_date': dateKey,
            'completed': newValue,
          });
        }
      } catch (logError) {
        debugPrint('FLUMEA optional habit log error: $logError');
      }

      FlumeaNavigationController.notifyDataChanged();
      await FlumeaNotificationService.instance.syncHabitReminders(
        hasHabits: _habits.isNotEmpty,
        allHabitsCompleted: _habits.isNotEmpty &&
            _habits.every((item) =>
                _habitCompleted[item['id']?.toString()] == true),
      );

    } catch (e) {
      FlumeaNavigationController.publishHabitCompletion('$habitId|$dateKey', oldValue);
      if (!mounted) return;
      setState(() => _habitCompleted[habitId] = oldValue);
      FlumeaNotificationService.showTopMessage(context, FlumeaLocalizations.of(context).text('save_habit_error'));
    }
  }

  int get _completedTasks =>
      _tasks.where((task) => task['completed'] == true).length;

  int get _completedHabits => _habits
      .where((habit) => _habitCompleted[habit['id']?.toString()] == true)
      .length;

  double get _dailyProgress {
    final taskRatio = _tasks.isEmpty ? 0.0 : _completedTasks / _tasks.length;
    final habitRatio = _habits.isEmpty ? 0.0 : _completedHabits / _habits.length;

    if (_tasks.isEmpty && _habits.isEmpty) return 0.0;
    if (_tasks.isEmpty) return habitRatio;
    if (_habits.isEmpty) return taskRatio;
    return (taskRatio + habitRatio) / 2;
  }

  @override
  Widget build(BuildContext context) {
    // Reduce Home text slightly on narrow phone layouts so it matches the other tabs.
    // Wider tablet layouts keep their existing typography.
    final screenWidth = MediaQuery.sizeOf(context).width;
    final homeTextScale = screenWidth < 600 ? 0.82 : 1.0;

    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: MediaQuery(
          // Scale only the Home page content. The shared bottom navigation
          // must keep the same text size as Plan, Progress, and Account.
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(homeTextScale),
          ),
          child: SafeArea(
            child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: teal),
                )
              : RefreshIndicator(
                  onRefresh: _loadHomeData,
                  color: teal,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 24),
                        _buildDailyProgress(),
                        const SizedBox(height: 20),
                        _buildTodayPlan(),
                        const SizedBox(height: 16),
                        _buildHabitsAndFood(),
                        const SizedBox(height: 16),
                        _buildSmartAssistant(),
                      ],
                    ),
                  ),
                ),
          ),
        ),
        bottomNavigationBar: const FlumeaBottomNavigation(selectedIndex: 0),
      ),
    );
  }

  Widget _buildHeader() {
    final user = _supabase.auth.currentUser;
    final metadata = user?.userMetadata;

    // Prefer the profile table because AccountScreen saves the user's
    // name and avatar there. Keep auth metadata/email only as a fallback.
    String userName = _profileName.trim();
    if (userName.isEmpty) {
      final rawName =
          metadata?['full_name'] ?? metadata?['name'] ?? metadata?['display_name'];
      userName = rawName?.toString().trim() ?? '';
    }
    if (userName.isEmpty && user?.email != null) {
      userName = user!.email!.split('@').first.trim();
    }
    if (userName.isEmpty) userName = FlumeaLocalizations.of(context).text('friend');

    final avatarUrl = (_profileAvatarUrl != null &&
            _profileAvatarUrl!.trim().isNotEmpty)
        ? _profileAvatarUrl!.trim()
        : metadata?['avatar_url']?.toString();

    final hour = DateTime.now().hour;
    final greeting = hour >= 5 && hour < 12
        ? FlumeaLocalizations.of(context).text('morning')
        : FlumeaLocalizations.of(context).text('evening');
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final flumeaColor =
        isDark ? const Color(0xFFD9E9F7) : darkBlue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          textDirection: TextDirection.ltr,
          children: [
            if (!FlumeaLanguageController.isRtl) ...[
              CircleAvatar(
                radius: 24,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                child: avatarUrl == null || avatarUrl.isEmpty
                    ? const Icon(Icons.person_rounded, color: darkBlue, size: 28)
                    : null,
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('FLUMEA', style: TextStyle(color: flumeaColor, fontSize: MediaQuery.sizeOf(context).width < 600 ? 15 : 20, letterSpacing: 4.0, fontWeight: FontWeight.w700)),
              ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('FLUMEA', style: TextStyle(color: flumeaColor, fontSize: MediaQuery.sizeOf(context).width < 600 ? 15 : 20, letterSpacing: 4.0, fontWeight: FontWeight.w700)),
              ),
              const Spacer(),
              CircleAvatar(
                radius: 24,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                backgroundImage: avatarUrl != null && avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                child: avatarUrl == null || avatarUrl.isEmpty
                    ? const Icon(Icons.person_rounded, color: darkBlue, size: 28)
                    : null,
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '$greeting، $userName 👋',
          textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
          style: TextStyle(
            fontSize: MediaQuery.sizeOf(context).width < 600 ? 22 : 25,
            height: 1.15,
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          FlumeaLocalizations.of(context).text('daily_motto'),
          textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
          style: TextStyle(
            fontSize: 14,
            height: 1.3,
            color: grayText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDailyProgress() {
    final percent = (_dailyProgress * 100).round();

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 18, 17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF0B2D52), Color(0xFF062548)],
        ),
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            FlumeaLocalizations.of(context).text('today_progress'),
            textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
            children: [
              _DailyProgressRing(progress: _dailyProgress, percent: percent),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _ProgressStat(
                  icon: Icons.favorite_border_rounded,
                  value: _formatCalories(_foodSelectedCalories),
                  label: FlumeaLocalizations.of(context).text('calorie_unit'),
                  iconColor: const Color(0xFF8C78FF),
                ),
                const _VerticalDivider(),
                _ProgressStat(
                  icon: Icons.local_fire_department_rounded,
                  value: '$_completedHabits/${_habits.length}',
                  label: FlumeaLocalizations.of(context).text('habits_label'),
                  iconColor: const Color(0xFF49D59B),
                ),
                const _VerticalDivider(),
                _ProgressStat(
                  icon: Icons.track_changes_rounded,
                  value: '$_completedTasks/${_tasks.length}',
                  label: FlumeaLocalizations.of(context).text('tasks_label'),
                  iconColor: const Color(0xFF4B9FFF),
                ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTodayPlan() {
    return _LargeCard(
      child: Column(
        children: [
          _CardTitle(
            title: FlumeaLocalizations.of(context).text('today_plan'),
            icon: Icons.calendar_month_rounded,
          ),
          const SizedBox(height: 10),
          if (_tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 22),
              child: Text(
                FlumeaLocalizations.of(context).text('no_tasks'),
                style: const TextStyle(color: grayText, fontSize: 13),
              ),
            )
          else
            ..._tasks.map((task) {
              final title = task['title']?.toString() ?? '';
              final time = task['time']?.toString() ?? '';
              final tag = FlumeaLocalizations.of(context).category(
                task['tag']?.toString() ?? 'عام',
              );
              final color = _parseColor(task['color']?.toString());

              return _HomeTask(
                time: time,
                title: title,
                category: tag,
                completed: task['completed'] == true,
                dotColor: color ?? blue,
                onTap: () => _toggleTask(task),
              );
            }),
          if (_tasks.isNotEmpty) const SizedBox(height: 8),
          if (_tasks.isNotEmpty)
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      minHeight: 6,
                      value: _tasks.isEmpty ? 0 : _completedTasks / _tasks.length,
                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      valueColor: const AlwaysStoppedAnimation<Color>(green),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$_completedTasks ${FlumeaLocalizations.of(context).text('from')} ${_tasks.length} ${FlumeaLocalizations.of(context).text('completed_count')}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  String _formatCalories(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }

  Widget _buildHabitsAndFood() {
    final habitsToShow = List<Map<String, dynamic>>.from(_habits);

    Widget habitsCard() {
      return _SmallCard(
        title: FlumeaLocalizations.of(context).text('your_habits'),
        icon: Icons.history_rounded,
        child: Column(
          children: [
            if (habitsToShow.isEmpty)
              Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  FlumeaLocalizations.of(context).text('no_habits'),
                  style: const TextStyle(color: grayText, fontSize: 11),
                ),
              )
            else
              ...habitsToShow.map((habit) {
                final id = habit['id']?.toString();
                final completed = id != null && _habitCompleted[id] == true;

                return _HomeHabit(
                  icon: '✓',
                  title: habit['name']?.toString() ?? '',
                  completed: completed,
                  onTap: () => _toggleHabit(habit),
                );
              }),
          ],
        ),
      );
    }

    Widget foodCard() {
      return _SmallCard(
        title: FlumeaLocalizations.of(context).text('your_food_today'),
        icon: Icons.restaurant_menu_rounded,
        child: Column(
          children: [
            Row(
              textDirection: TextDirection.ltr,
              children: [
                Expanded(
                  child: _CaloriesRing(
                    progress: _foodTotalCalories == 0
                        ? 0.0
                        : (_foodSelectedCalories / _foodTotalCalories)
                            .clamp(0.0, 1.0)
                            .toDouble(),
                    value: _formatCalories(_foodSelectedCalories),
                    subtitle:
                        '${FlumeaLocalizations.of(context).text('from')} ${_formatCalories(_foodTotalCalories)}\n${FlumeaLocalizations.of(context).text('calorie_unit')}',
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                    crossAxisAlignment: FlumeaLanguageController.isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      _MealLine(
                        name: FlumeaLocalizations.of(context).text('breakfast_ar'),
                        calories: '${_mealCalories['الفطور'] ?? 0} ${FlumeaLocalizations.of(context).text('calorie_unit')}',
                        icon: '☀️',
                      ),
                      _MealLine(
                        name: FlumeaLocalizations.of(context).text('lunch_ar'),
                        calories: '${_mealCalories['الغداء'] ?? 0} ${FlumeaLocalizations.of(context).text('calorie_unit')}',
                        icon: '☀️',
                      ),
                      _MealLine(
                        name: FlumeaLocalizations.of(context).text('dinner_ar'),
                        calories: '${_mealCalories['العشاء'] ?? 0} ${FlumeaLocalizations.of(context).text('calorie_unit')}',
                        icon: '🌙',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FoodTrackingScreen(),
                    ),
                  );
                  if (mounted) await _loadHomeData();
                },
                icon: const Icon(Icons.add, size: 19),
                label: Text(FlumeaLocalizations.of(context).text('record_meal')),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              habitsCard(),
              const SizedBox(height: 14),
              foodCard(),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: habitsCard()),
            const SizedBox(width: 14),
            Expanded(child: foodCard()),
          ],
        );
      },
    );
  }

  Widget _buildSmartAssistant() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: FlumeaLanguageController.isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      FlumeaLocalizations.of(context).text('smart_suggestion'),
                      textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSecondaryContainer,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      FlumeaLocalizations.of(context).text('finish_tasks_tip'),
                      textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSecondaryContainer.withValues(alpha: 0.78),
                        fontSize: 10.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color? _parseColor(String? value) {
    if (value == null || value.isEmpty) return null;

    final hex = value.replaceAll('#', '');
    if (hex.length != 6 && hex.length != 8) return null;

    final normalized = hex.length == 6 ? 'FF$hex' : hex;
    return Color(int.tryParse(normalized, radix: 16) ?? 0xFF2870B5);
  }
}

class _ProgressStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconColor;

  const _ProgressStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: iconColor, size: 28),
        const SizedBox(height: 7),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFB7C3D1),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 58,
      color: const Color(0xFF31506F),
    );
  }
}

class _DailyProgressRing extends StatelessWidget {
  final double progress;
  final int percent;

  const _DailyProgressRing({
    required this.progress,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const SizedBox(
            width: 102,
            height: 102,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: 9,
              color: Color(0xFF244B70),
            ),
          ),
          SizedBox(
            width: 102,
            height: 102,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 9,
              strokeCap: StrokeCap.round,
              color: Color(0xFF18C5DE),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$percent%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                FlumeaLocalizations.of(context).text('today'),
                style: TextStyle(
                  color: Color(0xFF42C4DD),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LargeCard extends StatelessWidget {
  final Widget child;

  const _LargeCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CardTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _CardTitle({
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 25, color: Theme.of(context).colorScheme.onSurface),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeTask extends StatelessWidget {
  final String time;
  final String title;
  final String category;
  final bool completed;
  final Color dotColor;
  final VoidCallback onTap;

  const _HomeTask({
    required this.time,
    required this.title,
    required this.category,
    required this.dotColor,
    required this.onTap,
    this.completed = false,
  });

  @override
  Widget build(BuildContext context) {
    final categoryColor = _categoryColor(category);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minHeight: 51),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        color: categoryColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                        decoration: completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              completed
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              color: completed
                  ? HomeScreen.green
                  : Theme.of(context).colorScheme.outlineVariant,
              size: 25,
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 56,
              child: Text(
                time,
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _categoryColor(String category) {
    switch (category) {
      case 'صحة':
        return const Color(0xFF3EBB91);
      case 'تطوير ذات':
        return const Color(0xFF8A52B8);
      case 'عمل':
        return const Color(0xFFE3AD1D);
      default:
        return HomeScreen.blue;
    }
  }
}

class _SmallCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SmallCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 13, 12, 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, size: 21, color: Theme.of(context).colorScheme.onSurface),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _HomeHabit extends StatelessWidget {
  final String icon;
  final String title;
  final bool completed;
  final VoidCallback onTap;

  const _HomeHabit({
    required this.icon,
    required this.title,
    required this.onTap,
    this.completed = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            Icon(
              completed
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 23,
              color: completed
                  ? HomeScreen.green
                  : Theme.of(context).colorScheme.outlineVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _CaloriesRing extends StatelessWidget {
  final double progress;
  final String value;
  final String subtitle;

  const _CaloriesRing({
    required this.progress,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 115,
      height: 115,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 108,
            height: 108,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: 8,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          ),
          SizedBox(
            width: 108,
            height: 108,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              color: HomeScreen.green,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 9,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MealLine extends StatelessWidget {
  final String name;
  final String calories;
  final String icon;

  const _MealLine({
    required this.name,
    required this.calories,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Directionality(
        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: FlumeaLanguageController.isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      calories,
                      textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 5),
            Text(icon, style: const TextStyle(fontSize: 15)),
          ],
        ),
      ),
    );
  }
}
