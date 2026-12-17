import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'language_controller.dart';

enum FlumeaNotificationType {
  general,
  habit,
  task,
  achievement,
  water,
}

class FlumeaNotificationService {
  FlumeaNotificationService._();

  static final FlumeaNotificationService instance =
      FlumeaNotificationService._();


  static String _localizedNotificationText(String key, {String? value}) {
    final language = FlumeaLanguageController.languageCode;
    const messages = <String, Map<String, String>>{
      'ar': {
        'channel':_localizedNotificationText('channel'),
        'channel_desc':'تنبيهات المهام والعادات والإنجازات في FLUMEA.',
        'water_title':'حان وقت شرب الماء 💧',
        'water_body':'خذ لحظة واشرب بعض الماء لتحافظ على ترطيبك.',
        'habit_title':'حان وقت عاداتك اليومية 🎯',
        'habit_body':'خصص دقائق لإنجاز عاداتك والمحافظة على تقدمك.',
        'task_title':'موعد مهمتك 📝',
        'task_body':'حان وقت تنفيذ: ${value ?? ''}',
      },
      'en': {
        'channel':'FLUMEA notifications',
        'channel_desc':'Reminders for tasks, habits, and achievements in FLUMEA.',
        'water_title':'Time to drink water 💧',
        'water_body':'Take a moment to drink some water and stay hydrated.',
        'habit_title':'Time for your daily habits 🎯',
        'habit_body':'Spend a few minutes completing your habits and keeping your progress.',
        'task_title':'Task reminder 📝',
        'task_body':'Time to work on: ${value ?? ''}',
      },
      'es': {
        'channel':'Notificaciones de FLUMEA',
        'channel_desc':'Recordatorios de tareas, hábitos y logros en FLUMEA.',
        'water_title':'Hora de beber agua 💧','water_body':'Tómate un momento para beber agua y mantenerte hidratado.',
        'habit_title':'Hora de tus hábitos diarios 🎯','habit_body':'Dedica unos minutos a completar tus hábitos y mantener tu progreso.',
        'task_title':'Recordatorio de tarea 📝','task_body':'Es hora de realizar: ${value ?? ''}',
      },
      'fr': {
        'channel':'Notifications FLUMEA','channel_desc':'Rappels de tâches, d’habitudes et de réussites dans FLUMEA.',
        'water_title':'Il est temps de boire de l’eau 💧','water_body':'Prenez un instant pour boire de l’eau et rester hydraté.',
        'habit_title':'C’est l’heure de vos habitudes 🎯','habit_body':'Prenez quelques minutes pour accomplir vos habitudes et progresser.',
        'task_title':'Rappel de tâche 📝','task_body':'Il est temps de faire : ${value ?? ''}',
      },
      'de': {
        'channel':'FLUMEA-Benachrichtigungen','channel_desc':'Erinnerungen an Aufgaben, Gewohnheiten und Erfolge in FLUMEA.',
        'water_title':'Zeit, Wasser zu trinken 💧','water_body':'Trink etwas Wasser und achte auf eine gute Flüssigkeitszufuhr.',
        'habit_title':'Zeit für deine täglichen Gewohnheiten 🎯','habit_body':'Nimm dir ein paar Minuten für deine Gewohnheiten und deinen Fortschritt.',
        'task_title':'Aufgabenerinnerung 📝','task_body':'Zeit für folgende Aufgabe: ${value ?? ''}',
      },
      'tr': {
        'channel':'FLUMEA bildirimleri','channel_desc':'FLUMEA görev, alışkanlık ve başarı hatırlatmaları.',
        'water_title':'Su içme zamanı 💧','water_body':'Biraz su içerek sıvı dengenizi koruyun.',
        'habit_title':'Günlük alışkanlıklarının zamanı 🎯','habit_body':'Alışkanlıklarını tamamlamak için birkaç dakika ayır.',
        'task_title':'Görev hatırlatması 📝','task_body':'Şimdi yapılması gereken: ${value ?? ''}',
      },
      'pt': {
        'channel':'Notificações FLUMEA','channel_desc':'Lembretes de tarefas, hábitos e conquistas no FLUMEA.',
        'water_title':'Hora de beber água 💧','water_body':'Faça uma pausa para beber água e manter-se hidratado.',
        'habit_title':'Hora dos seus hábitos diários 🎯','habit_body':'Reserve alguns minutos para concluir seus hábitos e manter seu progresso.',
        'task_title':'Lembrete de tarefa 📝','task_body':'Está na hora de fazer: ${value ?? ''}',
      },
      'zh': {
        'channel':'FLUMEA 通知','channel_desc':'FLUMEA 任务、习惯和成就提醒。',
        'water_title':'该喝水了 💧','water_body':'花一点时间喝些水，保持身体水分充足。',
        'habit_title':'每日习惯时间到了 🎯','habit_body':'花几分钟完成习惯，保持进步。',
        'task_title':'任务提醒 📝','task_body':'现在该完成：${value ?? ''}',
      },
      'hi': {
        'channel':'FLUMEA सूचनाएँ','channel_desc':'FLUMEA में कार्यों, आदतों और उपलब्धियों के रिमाइंडर।',
        'water_title':'पानी पीने का समय 💧','water_body':'थोड़ा पानी पिएँ और खुद को हाइड्रेटेड रखें।',
        'habit_title':'आपकी दैनिक आदतों का समय 🎯','habit_body':'अपनी आदतें पूरी करने और प्रगति बनाए रखने के लिए कुछ मिनट दें।',
        'task_title':'कार्य रिमाइंडर 📝','task_body':'इसे पूरा करने का समय है: ${value ?? ''}',
      },
      'ja': {
        'channel':'FLUMEA通知','channel_desc':'FLUMEAのタスク、習慣、達成のリマインダー。',
        'water_title':'水を飲む時間です 💧','water_body':'少し休憩して水を飲み、水分を補給しましょう。',
        'habit_title':'毎日の習慣の時間です 🎯','habit_body':'数分使って習慣を実行し、進歩を続けましょう。',
        'task_title':'タスクリマインダー 📝','task_body':'次のタスクを行う時間です：${value ?? ''}',
      },
      'ru': {
        'channel':'Уведомления FLUMEA','channel_desc':'Напоминания о задачах, привычках и достижениях в FLUMEA.',
        'water_title':'Пора выпить воды 💧','water_body':'Сделайте паузу и выпейте воды, чтобы поддерживать водный баланс.',
        'habit_title':'Время ежедневных привычек 🎯','habit_body':'Выделите несколько минут на привычки и сохраняйте прогресс.',
        'task_title':'Напоминание о задаче 📝','task_body':'Пора выполнить: ${value ?? ''}',
      },
    };
    final selected = messages[language] ?? messages['ar']!;
    return selected[key] ?? messages['en']![key] ?? key;
  }


  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void>? _initializing;
  bool _initialized = false;

  static final AndroidNotificationChannel _channel =
      AndroidNotificationChannel(
    'flumea_notifications',
    _localizedNotificationText('channel'),
    description: _localizedNotificationText('channel_desc'),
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
    } catch (_) {
      // لا نوقف التطبيق إذا تعذر تشغيل الإشعارات.
    }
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
      title: _localizedNotificationText('water_title'),
      body: _localizedNotificationText('water_body'),
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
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
        title: _localizedNotificationText('habit_title'),
        body: _localizedNotificationText('habit_body'),
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'flumea_habit_reminders', 'تذكيرات العادات',
            channelDescription: 'تذكيرات يومية لمتابعة العادات.',
            importance: Importance.high, priority: Priority.high,
            playSound: true, enableVibration: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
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
    await _plugin.zonedSchedule(
      id: id,
      title: _localizedNotificationText('task_title'),
      body: _localizedNotificationText('task_body', value: title),
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'flumea_task_reminders', 'تذكيرات المهام',
          channelDescription: 'تنبيهات في الوقت المحدد للمهام.',
          importance: Importance.high, priority: Priority.high,
          playSound: true, enableVibration: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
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
