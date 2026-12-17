import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../language_controller.dart';

enum FlumeaNotificationType {
  general,
  habit,
  task,
  achievement,
  water,
  food,
}

class FlumeaNotificationService {
  FlumeaNotificationService._();

  static final FlumeaNotificationService instance =
      FlumeaNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void>? _initializing;
  bool _initialized = false;
  bool _exactAlarmPermissionAsked = false;

  static const AndroidNotificationChannel _channel =
      AndroidNotificationChannel(
    'flumea_notifications',
    'إشعارات FLUMEA',
    description: 'تنبيهات المهام والعادات والإنجازات في FLUMEA.',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
    showBadge: true,
  );

  Future<void> initialize() {
    if (_initialized) return Future<void>.value();
    return _initializing ??= _initialize();
  }

  Future<void> _initialize() async {
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Baghdad'));

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );

      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );

      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      await android?.createNotificationChannel(_channel);
      // أنشئ قناة الطعام صراحةً قبل جدولة التذكيرات حتى تكون متاحة
      // على إصدارات Android المختلفة ولا نعتمد على إنشائها عند أول عرض.
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          'flumea_food_reminders',
          'تذكيرات الطعام',
          description: 'تذكيرات يومية بمواعيد الوجبات التي يحددها المستخدم.',
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
      _initialized = true;

      final prefs = await SharedPreferences.getInstance();
      if ((prefs.getBool('flumea_notifications_master_enabled') ?? true) &&
          (prefs.getBool('flumea_notify_water') ?? false)) {
        final savedTimes = prefs.getStringList('flumea_water_times') ?? <String>[];
        if (savedTimes.isNotEmpty) {
          for (var i = 0; i < savedTimes.length && i < 20; i++) {
            final parts = savedTimes[i].split(':');
            if (parts.length != 2) continue;
            final hour = int.tryParse(parts[0]);
            final minute = int.tryParse(parts[1]);
            if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) continue;
            await scheduleWaterReminder(TimeOfDay(hour: hour, minute: minute), reminderIndex: i);
          }
        } else {
          final hour = prefs.getInt('flumea_water_hour') ?? 9;
          final minute = prefs.getInt('flumea_water_minute') ?? 0;
          await scheduleWaterReminder(TimeOfDay(hour: hour, minute: minute));
        }
      }

      if ((prefs.getBool('flumea_notifications_master_enabled') ?? true) &&
          (prefs.getBool('flumea_notify_food') ?? false)) {
        final breakfast = _parseSavedTime(prefs.getString('flumea_food_breakfast_time'));
        final lunch = _parseSavedTime(prefs.getString('flumea_food_lunch_time'));
        final dinner = _parseSavedTime(prefs.getString('flumea_food_dinner_time'));
        final snackTimes = (prefs.getStringList('flumea_food_snack_times') ?? <String>[])
            .map(_parseSavedTime).whereType<TimeOfDay>().take(10).toList();
        await syncFoodReminders(
          breakfast: breakfast,
          lunch: lunch,
          dinner: dinner,
          snacks: snackTimes,
        );
      }
    } catch (_) {
      // لا نوقف التطبيق إذا تعذر تشغيل الإشعارات.
    }
  }

  /// يفضّل التوقيت الدقيق، ويطلب إذنه مرة واحدة عند الحاجة.
  /// إذا لم يمنح المستخدم الإذن، يعود تلقائياً إلى الجدولة غير الدقيقة.
  Future<AndroidScheduleMode> _getScheduleMode() async {
    if (!Platform.isAndroid) return AndroidScheduleMode.inexactAllowWhileIdle;

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    var canScheduleExact = await android?.canScheduleExactNotifications() ?? false;

    if (!canScheduleExact && !_exactAlarmPermissionAsked) {
      _exactAlarmPermissionAsked = true;
      await android?.requestExactAlarmsPermission();
      canScheduleExact = await android?.canScheduleExactNotifications() ?? false;
    }

    return canScheduleExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  TimeOfDay? _parseSavedTime(String? value) {
    if (value == null) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  @pragma('vm:entry-point')
  static void _onNotificationResponse(NotificationResponse response) {}

  Future<bool> show({
    required String title,
    required String body,
    FlumeaNotificationType type = FlumeaNotificationType.general,
    bool requestPermission = true,
    String? payload,
  }) async {
    if (!await _isEnabled(type)) return false;

    await initialize();
    if (!_initialized) return false;

    if (Platform.isAndroid && requestPermission) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      if (granted == false) return false;
    }

    final details = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      icon: '@mipmap/ic_launcher',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      autoCancel: true,
      onlyAlertOnce: false,
      channelShowBadge: true,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.reminder,
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
        htmlFormatBigText: false,
        htmlFormatContentTitle: false,
      ),
    );

    await _plugin.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
      title: title,
      body: body,
      notificationDetails: NotificationDetails(android: details),
      payload: payload,
    );

    return true;
  }



  static const int _waterReminderId = 730041;
  static const int _waterReminderIdLimit = 730060;

  Future<void> scheduleWaterReminder(TimeOfDay time, {int reminderIndex = 0}) async {
    await initialize();
    if (!_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('flumea_water_hour', time.hour);
    await prefs.setInt('flumea_water_minute', time.minute);
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      if (granted == false) return;
    }
    final scheduleMode = await _getScheduleMode();
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, time.hour, time.minute,
    );
    if (!scheduled.isAfter(now)) scheduled = scheduled.add(const Duration(days: 1));
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'flumea_water_reminder',
        'تذكير شرب الماء',
        channelDescription: 'تذكير يومي بموعد شرب الماء الذي يحدده المستخدم.',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
    );
    await _plugin.zonedSchedule(
      id: _waterReminderId + reminderIndex,
      title: 'حان وقت شرب الماء 💧',
      body: 'خذ لحظة واشرب بعض الماء لتحافظ على ترطيبك.',
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: scheduleMode,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// يستبدل جميع مواعيد الماء بالمواعيد الحالية دون ترك مواعيد قديمة.
  Future<void> syncWaterReminders(List<TimeOfDay> times) async {
    await initialize();
    if (!_initialized) return;
    await cancelWaterReminder();
    if (!await _isEnabled(FlumeaNotificationType.water)) return;

    final prefs = await SharedPreferences.getInstance();
    final normalized = times.take(20).toList()
      ..sort((a, b) =>
          (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
    await prefs.setStringList(
      'flumea_water_times',
      normalized.map((time) =>
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}').toList(),
    );
    for (var i = 0; i < normalized.length; i++) {
      await scheduleWaterReminder(normalized[i], reminderIndex: i);
    }
  }

  Future<void> cancelWaterReminder({int? reminderIndex}) async {
    await initialize();
    if (reminderIndex != null) {
      await _plugin.cancel(id: _waterReminderId + reminderIndex);
      return;
    }
    for (var id = _waterReminderId; id <= _waterReminderIdLimit; id++) {
      await _plugin.cancel(id: id);
    }
  }

  static const int _foodReminderIdStart = 730100;
  static const int _foodReminderIdEnd = 730112;

  /// يزامن تذكيرات الطعام اليومية: تذكير واحد لكل وجبة رئيسية،
  /// وحتى عشرة تذكيرات للوجبة الخفيفة.
  Future<void> syncFoodReminders({
    required TimeOfDay? breakfast,
    required TimeOfDay? lunch,
    required TimeOfDay? dinner,
    required List<TimeOfDay> snacks,
  }) async {
    await initialize();
    if (!_initialized) return;
    for (var id = _foodReminderIdStart; id <= _foodReminderIdEnd; id++) {
      await _plugin.cancel(id: id);
    }
    if (!await _isEnabled(FlumeaNotificationType.food)) return;

    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      if (granted == false) return;
    }

    final reminders = <({int id, String title, TimeOfDay time})>[];
    if (breakfast != null) reminders.add((id: _foodReminderIdStart, title: 'حان وقت الإفطار 🍳', time: breakfast));
    if (lunch != null) reminders.add((id: _foodReminderIdStart + 1, title: 'حان وقت الغداء 🍽️', time: lunch));
    if (dinner != null) reminders.add((id: _foodReminderIdStart + 2, title: 'حان وقت العشاء 🌙', time: dinner));
    for (var i = 0; i < snacks.length && i < 10; i++) {
      reminders.add((id: _foodReminderIdStart + 3 + i, title: 'حان وقت وجبتك الخفيفة 🍎', time: snacks[i]));
    }

    final scheduleMode = await _getScheduleMode();
    final now = tz.TZDateTime.now(tz.local);
    for (final reminder in reminders) {
      var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day,
        reminder.time.hour, reminder.time.minute,
      );
      if (!scheduled.isAfter(now)) scheduled = scheduled.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        id: reminder.id,
        title: reminder.title,
        body: 'حافظ على انتظام وجباتك وسجّل طعامك في FLUMEA.',
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'flumea_food_reminders', 'تذكيرات الطعام',
            channelDescription: 'تذكيرات يومية بمواعيد الوجبات التي يحددها المستخدم.',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            playSound: true,
            enableVibration: true,
            autoCancel: true,
          ),
        ),
        androidScheduleMode: scheduleMode,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> cancelFoodReminders() async {
    await initialize();
    for (var id = _foodReminderIdStart; id <= _foodReminderIdEnd; id++) {
      await _plugin.cancel(id: id);
    }
  }

  static const int _habitReminderIdStart = 730061;
  static const List<TimeOfDay> _habitReminderTimes = <TimeOfDay>[
    TimeOfDay(hour: 7, minute: 0),
    TimeOfDay(hour: 11, minute: 0),
    TimeOfDay(hour: 15, minute: 0),
  ];

  /// يزامن تذكيرات العادات: إذا اكتملت كل العادات اليوم تبدأ التذكيرات غداً.
  Future<void> syncHabitReminders({
    required bool hasHabits,
    required bool allHabitsCompleted,
  }) async {
    await initialize();
    if (!_initialized) return;
    for (var i = 0; i < _habitReminderTimes.length; i++) {
      await _plugin.cancel(id: _habitReminderIdStart + i);
    }
    if (!hasHabits || !await _isEnabled(FlumeaNotificationType.habit)) return;
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      if (granted == false) return;
    }

    final scheduleMode = await _getScheduleMode();
    final now = tz.TZDateTime.now(tz.local);
    for (var i = 0; i < _habitReminderTimes.length; i++) {
      final time = _habitReminderTimes[i];
      var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute,
      );
      if (allHabitsCompleted || !scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      await _plugin.zonedSchedule(
        id: _habitReminderIdStart + i,
        title: 'حان وقت عاداتك اليومية 🎯',
        body: 'خصص دقائق لإنجاز عاداتك والمحافظة على تقدمك.',
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'flumea_habit_reminders', 'تذكيرات العادات',
            channelDescription: 'تذكيرات يومية لمتابعة العادات.',
            importance: Importance.high, priority: Priority.high,
            playSound: true, enableVibration: true,
          ),
        ),
        androidScheduleMode: scheduleMode,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  static const int _taskReminderIdStart = 731000;

  int _taskNotificationId(String taskId) {
    var hash = 0;
    for (final unit in taskId.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return _taskReminderIdStart + (hash % 100000);
  }

  Future<void> scheduleTaskReminder({
    required String taskId,
    required String title,
    required String time,
    required String dueDate,
  }) async {
    await initialize();
    if (!_initialized || taskId.isEmpty) return;
    final id = _taskNotificationId(taskId);
    await _plugin.cancel(id: id);
    if (!await _isEnabled(FlumeaNotificationType.task)) return;
    if (Platform.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      if (granted == false) return;
    }
    final parsedTime = _parseTaskTime(time);
    final parsedDate = DateTime.tryParse(dueDate);
    if (parsedTime == null || parsedDate == null) return;
    final now = tz.TZDateTime.now(tz.local);
    final scheduled = tz.TZDateTime(
      tz.local, parsedDate.year, parsedDate.month, parsedDate.day,
      parsedTime.hour, parsedTime.minute,
    );
    if (!scheduled.isAfter(now)) return;
    final scheduleMode = await _getScheduleMode();
    await _plugin.zonedSchedule(
      id: id,
      title: 'موعد مهمتك 📝',
      body: 'حان وقت تنفيذ: $title',
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'flumea_task_reminders', 'تذكيرات المهام',
          channelDescription: 'تنبيهات في الوقت المحدد للمهام.',
          importance: Importance.high, priority: Priority.high,
          playSound: true, enableVibration: true,
        ),
      ),
      androidScheduleMode: scheduleMode,
    );
  }

  Future<void> cancelTaskReminder(String taskId) async {
    await initialize();
    if (taskId.isEmpty) return;
    await _plugin.cancel(id: _taskNotificationId(taskId));
  }

  TimeOfDay? _parseTaskTime(String value) {
    final text = value.trim().toLowerCase();
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(text);
    if (match == null) return null;
    var hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null || hour < 0 || hour > 23 ||
        minute < 0 || minute > 59) {
      return null;
    }
    final isPm = text.contains('م') || text.contains('pm');
    final isAm = text.contains('ص') || text.contains('am');
    if (isPm && hour < 12) hour += 12;
    if (isAm && hour == 12) hour = 0;
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> cancelAllNotifications() async {
    await initialize();
    await _plugin.cancelAll();
  }

  /// يعرض رسالة أنيقة من أعلى الصفحة داخل التطبيق بدل SnackBar السفلي.
  static void showTopMessage(
    BuildContext context,
    String message, {
    bool? success,
  }) {
    if (!context.mounted) return;

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final isError = message.contains('تعذر') ||
        message.contains('خطأ') ||
        message.contains('فشل');
    final isSuccess = success ?? !isError;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _FlumeaTopMessage(
        message: message,
        success: isSuccess,
        onDismiss: () {
          if (entry.mounted) entry.remove();
        },
      ),
    );

    overlay.insert(entry);

    Future<void>.delayed(const Duration(seconds: 3), () {
      if (entry.mounted) entry.remove();
    });
  }

  Future<bool> _isEnabled(FlumeaNotificationType type) async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('flumea_notifications_master_enabled') ?? true)) {
      return false;
    }
    if (type == FlumeaNotificationType.general) return true;

    switch (type) {
      case FlumeaNotificationType.habit:
        return prefs.getBool('flumea_notify_habits') ?? true;
      case FlumeaNotificationType.task:
        return prefs.getBool('flumea_notify_tasks') ?? true;
      case FlumeaNotificationType.achievement:
        return prefs.getBool('flumea_notify_achievements') ?? true;
      case FlumeaNotificationType.water:
        return prefs.getBool('flumea_notify_water') ?? true;
      case FlumeaNotificationType.food:
        return prefs.getBool('flumea_notify_food') ?? false;
      case FlumeaNotificationType.general:
        return true;
    }
  }
}


class _FlumeaTopMessage extends StatefulWidget {
  const _FlumeaTopMessage({
    required this.message,
    required this.success,
    required this.onDismiss,
  });

  final String message;
  final bool success;
  final VoidCallback onDismiss;

  @override
  State<_FlumeaTopMessage> createState() => _FlumeaTopMessageState();
}

class _FlumeaTopMessageState extends State<_FlumeaTopMessage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 180),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));
    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xFF171C23)
        : const Color(0xFFFFFFFF);
    final foreground = isDark
        ? const Color(0xFFF4F7FA)
        : const Color(0xFF15263B);
    final accent = widget.success
        ? const Color(0xFF19B77A)
        : const Color(0xFFE85D5D);

    return Positioned(
      top: MediaQuery.of(context).padding.top + 10,
      left: 18,
      right: 18,
      child: IgnorePointer(
        ignoring: false,
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: Material(
              color: Colors.transparent,
              child: Directionality(
                textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                child: GestureDetector(
                  onTap: widget.onDismiss,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 58),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: background,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.18),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 22,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.success
                                ? Icons.check_rounded
                                : Icons.error_outline_rounded,
                            color: accent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            widget.message,
                            textAlign: TextAlign.right,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: foreground,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: foreground.withValues(alpha: 0.45),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
