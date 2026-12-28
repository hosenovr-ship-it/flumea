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
  bool _languageListenerAttached = false;

  String _tr(String key) {
    const translations = <String, Map<String, String>>{
      'ar': {
        'main_channel': 'إشعارات FLUMEA', 'main_description': 'تنبيهات المهام والعادات والإنجازات في FLUMEA.',
        'food_channel': 'تذكيرات الطعام', 'food_description': 'تذكيرات يومية بمواعيد الوجبات التي يحددها المستخدم.',
        'water_channel': 'تذكير شرب الماء', 'water_description': 'تذكير يومي بموعد شرب الماء الذي يحدده المستخدم.',
        'water_title': 'حان وقت شرب الماء 💧', 'water_body': 'خذ لحظة واشرب بعض الماء لتحافظ على ترطيبك.',
        'food_breakfast': 'حان وقت الإفطار 🍳', 'food_lunch': 'حان وقت الغداء 🍽️', 'food_dinner': 'حان وقت العشاء 🌙',
        'food_snack': 'حان وقت وجبتك الخفيفة 🍎', 'food_body': 'حافظ على انتظام وجباتك وسجّل طعامك في FLUMEA.',
        'habit_title': 'حان وقت عاداتك اليومية 🎯', 'habit_body': 'خصص دقائق لإنجاز عاداتك والمحافظة على تقدمك.',
        'habit_channel': 'تذكيرات العادات', 'habit_description': 'تذكيرات يومية لمتابعة العادات.',
        'task_title': 'موعد مهمتك 📝', 'task_body': 'حان وقت تنفيذ: ', 'task_channel': 'تذكيرات المهام', 'task_description': 'تنبيهات في الوقت المحدد للمهام.',
      },
      'en': {
        'main_channel': 'FLUMEA notifications', 'main_description': 'Task, habit and achievement alerts in FLUMEA.',
        'food_channel': 'Meal reminders', 'food_description': 'Daily reminders for your scheduled meals.',
        'water_channel': 'Water reminder', 'water_description': 'Daily reminder to drink water.',
        'water_title': 'Time to drink water 💧', 'water_body': 'Take a moment to drink some water and stay hydrated.',
        'food_breakfast': 'Time for breakfast 🍳', 'food_lunch': 'Time for lunch 🍽️', 'food_dinner': 'Time for dinner 🌙',
        'food_snack': 'Time for a snack 🍎', 'food_body': 'Keep your meals regular and log your food in FLUMEA.',
        'habit_title': 'Time for your daily habits 🎯', 'habit_body': 'Take a few minutes to complete your habits and keep progressing.',
        'habit_channel': 'Habit reminders', 'habit_description': 'Daily reminders to keep up with your habits.',
        'task_title': 'Task reminder 📝', 'task_body': 'Time to complete: ', 'task_channel': 'Task reminders', 'task_description': 'Alerts at your scheduled task times.',
      },
      'es': {'main_channel':'Notificaciones de FLUMEA','main_description':'Avisos de tareas, hábitos y logros.','food_channel':'Recordatorios de comidas','food_description':'Recordatorios diarios de tus comidas.','water_channel':'Recordatorio de agua','water_description':'Recordatorio diario para beber agua.','water_title':'Hora de beber agua 💧','water_body':'Tómate un momento para beber agua y mantenerte hidratado.','food_breakfast':'Hora del desayuno 🍳','food_lunch':'Hora del almuerzo 🍽️','food_dinner':'Hora de la cena 🌙','food_snack':'Hora de un tentempié 🍎','food_body':'Mantén tus comidas regulares y registra tus alimentos en FLUMEA.','habit_title':'Hora de tus hábitos diarios 🎯','habit_body':'Dedica unos minutos a completar tus hábitos y seguir avanzando.','habit_channel':'Recordatorios de hábitos','habit_description':'Recordatorios diarios para seguir tus hábitos.','task_title':'Recordatorio de tarea 📝','task_body':'Hora de completar: ','task_channel':'Recordatorios de tareas','task_description':'Avisos a la hora programada de tus tareas.'},
      'fr': {'main_channel':'Notifications FLUMEA','main_description':'Alertes de tâches, habitudes et réussites.','food_channel':'Rappels de repas','food_description':'Rappels quotidiens pour vos repas.','water_channel':'Rappel d’hydratation','water_description':'Rappel quotidien pour boire de l’eau.','water_title':'C’est le moment de boire de l’eau 💧','water_body':'Prenez un instant pour boire de l’eau et rester hydraté.','food_breakfast':'C’est l’heure du petit-déjeuner 🍳','food_lunch':'C’est l’heure du déjeuner 🍽️','food_dinner':'C’est l’heure du dîner 🌙','food_snack':'C’est l’heure d’une collation 🍎','food_body':'Gardez des repas réguliers et notez vos aliments dans FLUMEA.','habit_title':'C’est l’heure de vos habitudes 🎯','habit_body':'Prenez quelques minutes pour accomplir vos habitudes.','habit_channel':'Rappels d’habitudes','habit_description':'Rappels quotidiens pour suivre vos habitudes.','task_title':'Rappel de tâche 📝','task_body':'Il est temps de faire : ','task_channel':'Rappels de tâches','task_description':'Alertes aux heures prévues pour vos tâches.'},
      'de': {'main_channel':'FLUMEA-Benachrichtigungen','main_description':'Hinweise zu Aufgaben, Gewohnheiten und Erfolgen.','food_channel':'Mahlzeiten-Erinnerungen','food_description':'Tägliche Erinnerungen an deine Mahlzeiten.','water_channel':'Trinkerinnerung','water_description':'Tägliche Erinnerung, Wasser zu trinken.','water_title':'Zeit, Wasser zu trinken 💧','water_body':'Trink etwas Wasser und achte auf ausreichende Flüssigkeitszufuhr.','food_breakfast':'Zeit fürs Frühstück 🍳','food_lunch':'Zeit fürs Mittagessen 🍽️','food_dinner':'Zeit fürs Abendessen 🌙','food_snack':'Zeit für einen Snack 🍎','food_body':'Achte auf regelmäßige Mahlzeiten und erfasse dein Essen in FLUMEA.','habit_title':'Zeit für deine täglichen Gewohnheiten 🎯','habit_body':'Nimm dir ein paar Minuten für deine Gewohnheiten.','habit_channel':'Gewohnheits-Erinnerungen','habit_description':'Tägliche Erinnerungen an deine Gewohnheiten.','task_title':'Aufgabenerinnerung 📝','task_body':'Zeit für folgende Aufgabe: ','task_channel':'Aufgaben-Erinnerungen','task_description':'Benachrichtigungen zu geplanten Aufgaben.'},
      'tr': {'main_channel':'FLUMEA bildirimleri','main_description':'Görev, alışkanlık ve başarı bildirimleri.','food_channel':'Öğün hatırlatıcıları','food_description':'Planlanan öğünleriniz için günlük hatırlatmalar.','water_channel':'Su hatırlatıcısı','water_description':'Su içmeniz için günlük hatırlatma.','water_title':'Su içme zamanı 💧','water_body':'Biraz su içerek susuz kalmayın.','food_breakfast':'Kahvaltı zamanı 🍳','food_lunch':'Öğle yemeği zamanı 🍽️','food_dinner':'Akşam yemeği zamanı 🌙','food_snack':'Atıştırmalık zamanı 🍎','food_body':'Öğün düzeninizi koruyun ve yediklerinizi FLUMEA’ya kaydedin.','habit_title':'Günlük alışkanlıklarının zamanı 🎯','habit_body':'Alışkanlıklarını tamamlamak için birkaç dakika ayır.','habit_channel':'Alışkanlık hatırlatıcıları','habit_description':'Alışkanlıklarınızı takip etmek için günlük hatırlatmalar.','task_title':'Görev hatırlatıcısı 📝','task_body':'Tamamlama zamanı: ','task_channel':'Görev hatırlatıcıları','task_description':'Planlanan görev saatlerinde bildirimler.'},
      'pt': {'main_channel':'Notificações FLUMEA','main_description':'Alertas de tarefas, hábitos e conquistas.','food_channel':'Lembretes de refeições','food_description':'Lembretes diários das refeições programadas.','water_channel':'Lembrete de água','water_description':'Lembrete diário para beber água.','water_title':'Hora de beber água 💧','water_body':'Faça uma pausa para beber água e manter-se hidratado.','food_breakfast':'Hora do pequeno-almoço 🍳','food_lunch':'Hora do almoço 🍽️','food_dinner':'Hora do jantar 🌙','food_snack':'Hora de um lanche 🍎','food_body':'Mantenha refeições regulares e registe a sua alimentação no FLUMEA.','habit_title':'Hora dos seus hábitos diários 🎯','habit_body':'Reserve alguns minutos para concluir os seus hábitos.','habit_channel':'Lembretes de hábitos','habit_description':'Lembretes diários para acompanhar os seus hábitos.','task_title':'Lembrete de tarefa 📝','task_body':'Hora de concluir: ','task_channel':'Lembretes de tarefas','task_description':'Alertas nos horários definidos para as tarefas.'},
      'zh': {'main_channel':'FLUMEA 通知','main_description':'任务、习惯和成就提醒。','food_channel':'用餐提醒','food_description':'按计划提醒每日用餐。','water_channel':'饮水提醒','water_description':'每日饮水提醒。','water_title':'该喝水了 💧','water_body':'喝点水，保持身体水分充足。','food_breakfast':'该吃早餐了 🍳','food_lunch':'该吃午餐了 🍽️','food_dinner':'该吃晚餐了 🌙','food_snack':'该吃点零食了 🍎','food_body':'保持规律饮食，并在 FLUMEA 记录食物。','habit_title':'该完成每日习惯了 🎯','habit_body':'花几分钟完成习惯，持续进步。','habit_channel':'习惯提醒','habit_description':'每日习惯跟进提醒。','task_title':'任务提醒 📝','task_body':'该完成任务：','task_channel':'任务提醒','task_description':'在设定的任务时间发送提醒。'},
      'hi': {'main_channel':'FLUMEA सूचनाएँ','main_description':'कार्य, आदतों और उपलब्धियों के अलर्ट।','food_channel':'भोजन रिमाइंडर','food_description':'आपके भोजन के लिए दैनिक रिमाइंडर।','water_channel':'पानी पीने का रिमाइंडर','water_description':'पानी पीने के लिए दैनिक रिमाइंडर।','water_title':'पानी पीने का समय 💧','water_body':'थोड़ा पानी पिएँ और खुद को हाइड्रेटेड रखें।','food_breakfast':'नाश्ते का समय 🍳','food_lunch':'दोपहर के भोजन का समय 🍽️','food_dinner':'रात के भोजन का समय 🌙','food_snack':'हल्का नाश्ता करने का समय 🍎','food_body':'नियमित भोजन करें और FLUMEA में अपना भोजन दर्ज करें।','habit_title':'अपनी दैनिक आदतों का समय 🎯','habit_body':'अपनी आदतें पूरी करने के लिए कुछ मिनट निकालें।','habit_channel':'आदत रिमाइंडर','habit_description':'आदतों पर नज़र रखने के लिए दैनिक रिमाइंडर।','task_title':'कार्य रिमाइंडर 📝','task_body':'इसे पूरा करने का समय: ','task_channel':'कार्य रिमाइंडर','task_description':'निर्धारित कार्य समय पर अलर्ट।'},
      'ja': {'main_channel':'FLUMEA 通知','main_description':'タスク、習慣、達成の通知。','food_channel':'食事のリマインダー','food_description':'予定した食事の毎日の通知。','water_channel':'水分補給の通知','water_description':'水を飲むための毎日の通知。','water_title':'水を飲む時間です 💧','water_body':'水を飲んで水分を補給しましょう。','food_breakfast':'朝食の時間です 🍳','food_lunch':'昼食の時間です 🍽️','food_dinner':'夕食の時間です 🌙','food_snack':'軽食の時間です 🍎','food_body':'規則正しく食事をし、FLUMEA に記録しましょう。','habit_title':'毎日の習慣の時間です 🎯','habit_body':'習慣を達成するために数分取りましょう。','habit_channel':'習慣のリマインダー','habit_description':'習慣を続けるための毎日の通知。','task_title':'タスクの通知 📝','task_body':'実行する時間です：','task_channel':'タスクのリマインダー','task_description':'予定時刻にタスクを通知します。'},
      'ru': {'main_channel':'Уведомления FLUMEA','main_description':'Напоминания о задачах, привычках и достижениях.','food_channel':'Напоминания о приёмах пищи','food_description':'Ежедневные напоминания о запланированном питании.','water_channel':'Напоминание о воде','water_description':'Ежедневное напоминание пить воду.','water_title':'Пора выпить воды 💧','water_body':'Сделайте паузу и выпейте немного воды.','food_breakfast':'Пора завтракать 🍳','food_lunch':'Пора обедать 🍽️','food_dinner':'Пора ужинать 🌙','food_snack':'Время перекусить 🍎','food_body':'Питайтесь регулярно и записывайте еду в FLUMEA.','habit_title':'Время ваших ежедневных привычек 🎯','habit_body':'Уделите несколько минут своим привычкам и продолжайте двигаться вперёд.','habit_channel':'Напоминания о привычках','habit_description':'Ежедневные напоминания о ваших привычках.','task_title':'Напоминание о задаче 📝','task_body':'Пора выполнить: ','task_channel':'Напоминания о задачах','task_description':'Уведомления в запланированное время задач.'},
    };
    final code = FlumeaLanguageController.languageCode;
    return translations[code]?[key] ?? translations['en']![key] ?? key;
  }

  AndroidNotificationChannel get _channel => AndroidNotificationChannel(
    'flumea_notifications', _tr('main_channel'),
    description: _tr('main_description'), importance: Importance.max,
    playSound: true, enableVibration: true, showBadge: true,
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
        AndroidNotificationChannel(
          'flumea_food_reminders', _tr('food_channel'),
          description: _tr('food_description'),
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
      await android?.createNotificationChannel(
        AndroidNotificationChannel(
          'flumea_water_reminder', _tr('water_channel'),
          description: _tr('water_description'),
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
      await android?.createNotificationChannel(
        AndroidNotificationChannel(
          'flumea_habit_reminders', _tr('habit_channel'),
          description: _tr('habit_description'),
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
      await android?.createNotificationChannel(
        AndroidNotificationChannel(
          'flumea_task_reminders', _tr('task_channel'),
          description: _tr('task_description'),
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
      _initialized = true;
      if (!_languageListenerAttached) {
        FlumeaLanguageController.locale.addListener(_onAppLanguageChanged);
        _languageListenerAttached = true;
      }
    } catch (_) {
      // لا نوقف التطبيق إذا تعذر تشغيل الإشعارات.
    }
  }

  void _onAppLanguageChanged() {
    // Notification text is stored when scheduled. Recreate habit reminders
    // using the newly selected language so pending notifications match the UI.
    () async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await syncHabitReminders(
          hasHabits: prefs.getBool('flumea_cached_has_habits') ?? false,
          allHabitsCompleted:
              prefs.getBool('flumea_cached_all_habits_completed') ?? false,
        );
      } catch (_) {
        // A language switch must never interrupt the app.
      }
    }();
  }

  /// يعيد إنشاء التذكيرات المحفوظة بعد ظهور واجهة التطبيق.
  Future<void> restoreSavedReminders() async {
    await initialize();
    if (!_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    await cancelWaterReminder();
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

    if (prefs.getBool('flumea_notifications_master_enabled') ?? true) {
      await syncHabitReminders(
        hasHabits: prefs.getBool('flumea_cached_has_habits') ?? false,
        allHabitsCompleted: prefs.getBool('flumea_cached_all_habits_completed') ?? false,
      );
      final cachedTasks = prefs.getStringList('flumea_cached_task_reminders') ?? <String>[];
      for (final encoded in cachedTasks) {
        final parts = encoded.split('|');
        if (parts.length < 4) continue;
        await scheduleTaskReminder(
          taskId: parts[0], title: parts[1], time: parts[2], dueDate: parts[3],
          cacheReminder: false,
        );
      }
    }
  }

  /// يحدّث أسماء قنوات Android أيضاً، ثم يعيد جدولة النصوص باللغة الجديدة.
  Future<void> refreshLocalizedReminders() async {
    await initialize();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(_channel);
    for (final channel in <AndroidNotificationChannel>[
      AndroidNotificationChannel(
        'flumea_food_reminders', _tr('food_channel'),
        description: _tr('food_description'), importance: Importance.high,
        playSound: true, enableVibration: true,
      ),
      AndroidNotificationChannel(
        'flumea_water_reminder', _tr('water_channel'),
        description: _tr('water_description'), importance: Importance.high,
        playSound: true, enableVibration: true,
      ),
      AndroidNotificationChannel(
        'flumea_habit_reminders', _tr('habit_channel'),
        description: _tr('habit_description'), importance: Importance.high,
        playSound: true, enableVibration: true,
      ),
      AndroidNotificationChannel(
        'flumea_task_reminders', _tr('task_channel'),
        description: _tr('task_description'), importance: Importance.high,
        playSound: true, enableVibration: true,
      ),
    ]) {
      await android?.createNotificationChannel(channel);
    }
    await restoreSavedReminders();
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
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'flumea_water_reminder',
        _tr('water_channel'),
        channelDescription: _tr('water_description'),
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
    );
    await _plugin.zonedSchedule(
      id: _waterReminderId + reminderIndex,
      title: _tr('water_title'),
      body: _tr('water_body'),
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
    if (breakfast != null) reminders.add((id: _foodReminderIdStart, title: _tr('food_breakfast'), time: breakfast));
    if (lunch != null) reminders.add((id: _foodReminderIdStart + 1, title: _tr('food_lunch'), time: lunch));
    if (dinner != null) reminders.add((id: _foodReminderIdStart + 2, title: _tr('food_dinner'), time: dinner));
    for (var i = 0; i < snacks.length && i < 10; i++) {
      reminders.add((id: _foodReminderIdStart + 3 + i, title: _tr('food_snack'), time: snacks[i]));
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
        body: _tr('food_body'),
        scheduledDate: scheduled,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'flumea_food_reminders', _tr('food_channel'),
            channelDescription: _tr('food_description'),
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
    TimeOfDay(hour: 9, minute: 0),
    TimeOfDay(hour: 14, minute: 0),
    TimeOfDay(hour: 20, minute: 0),
  ];

  /// يزامن تذكيرات العادات: إذا اكتملت كل العادات اليوم تبدأ التذكيرات غداً.
  Future<void> syncHabitReminders({
    required bool hasHabits,
    required bool allHabitsCompleted,
  }) async {
    await initialize();
    if (!_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('flumea_cached_has_habits', hasHabits);
    await prefs.setBool('flumea_cached_all_habits_completed', allHabitsCompleted);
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
        title: _tr('habit_title'),
        body: _tr('habit_body'),
        scheduledDate: scheduled,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'flumea_habit_reminders', _tr('habit_channel'),
            channelDescription: _tr('habit_description'),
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
    bool cacheReminder = true,
  }) async {
    await initialize();
    if (!_initialized || taskId.isEmpty) return;
    if (cacheReminder) {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getStringList('flumea_cached_task_reminders') ?? <String>[];
      cached.removeWhere((item) => item.split('|').first == taskId);
      cached.add('$taskId|${title.replaceAll('|', ' ')}|$time|$dueDate');
      await prefs.setStringList('flumea_cached_task_reminders', cached);
    }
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
      title: _tr('task_title'),
      body: '${_tr('task_body')}$title',
      scheduledDate: scheduled,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'flumea_task_reminders', _tr('task_channel'),
          channelDescription: _tr('task_description'),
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
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getStringList('flumea_cached_task_reminders') ?? <String>[];
    cached.removeWhere((item) => item.split('|').first == taskId);
    await prefs.setStringList('flumea_cached_task_reminders', cached);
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
