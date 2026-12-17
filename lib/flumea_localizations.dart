import 'package:flutter/material.dart';

/// Central text catalog for FLUMEA.
/// Add new interface strings here so every screen uses the same translations.
class FlumeaLocalizations {
  final Locale locale;
  const FlumeaLocalizations(this.locale);

  static const supportedLocales = <Locale>[
    Locale('ar'), Locale('en'), Locale('es'), Locale('fr'), Locale('de'),
    Locale('tr'), Locale('pt'), Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    Locale('hi'), Locale('ja'), Locale('ru'),
  ];

  static const LocalizationsDelegate<FlumeaLocalizations> delegate =
      _FlumeaLocalizationsDelegate();

  static FlumeaLocalizations of(BuildContext context) {
    final value = Localizations.of<FlumeaLocalizations>(
      context, FlumeaLocalizations);
    return value ?? const FlumeaLocalizations(Locale('ar'));
  }

  String text(String key) {
    final language = _translations[locale.languageCode] ?? _translations['ar']!;
    return language[key] ?? _translations['en']![key] ?? key;
  }

  static const Map<String, Map<String, String>> _translations = {
    'ar': {
      'language':'اللغة','settings':'الإعدادات','appearance':'المظهر','notifications':'الإشعارات',
      'privacy':'الخصوصية','security':'الأمان','help':'المساعدة','account':'الحساب',
      'home':'الرئيسية','plan':'الخطة','progress':'التقدم','food':'الطعام',
      'today':'اليوم','save':'حفظ','cancel':'إلغاء','done':'تم','delete':'حذف',
      'edit':'تعديل','add':'إضافة','close':'إغلاق','search':'بحث','back':'رجوع',
      'dark':'داكن','light':'فاتح','tasks':'المهام','habits':'العادات','goals':'الأهداف',
      'calories':'السعرات الحرارية','breakfast':'الإفطار','lunch':'الغداء','dinner':'العشاء',
      'snacks':'الوجبات الخفيفة','welcome':'مرحبًا بك في FLUMEA','login':'تسجيل الدخول',
      'logout':'تسجيل الخروج','email':'البريد الإلكتروني','password':'كلمة المرور',
      'name':'الاسم','language_settings':'إعدادات اللغة','choose_language':'اختر اللغة',
      'notifications_subtitle':'تنبيهات المهام والعادات','privacy_subtitle':'إدارة بياناتك',
    },
    'en': {
      'language':'Language','settings':'Settings','appearance':'Appearance','notifications':'Notifications',
      'privacy':'Privacy','security':'Security','help':'Help','account':'Account',
      'home':'Home','plan':'Plan','progress':'Progress','food':'Food',
      'today':'Today','save':'Save','cancel':'Cancel','done':'Done','delete':'Delete',
      'edit':'Edit','add':'Add','close':'Close','search':'Search','back':'Back',
      'dark':'Dark','light':'Light','tasks':'Tasks','habits':'Habits','goals':'Goals',
      'calories':'Calories','breakfast':'Breakfast','lunch':'Lunch','dinner':'Dinner',
      'snacks':'Snacks','welcome':'Welcome to FLUMEA','login':'Log in',
      'logout':'Log out','email':'Email','password':'Password','name':'Name',
      'language_settings':'Language settings','choose_language':'Choose a language',
      'notifications_subtitle':'Task and habit alerts','privacy_subtitle':'Manage your data',
    },
    'es': {
      'language':'Idioma','settings':'Ajustes','appearance':'Apariencia','notifications':'Notificaciones',
      'privacy':'Privacidad','security':'Seguridad','help':'Ayuda','account':'Cuenta',
      'home':'Inicio','plan':'Plan','progress':'Progreso','food':'Alimentación',
      'today':'Hoy','save':'Guardar','cancel':'Cancelar','done':'Hecho','delete':'Eliminar',
      'edit':'Editar','add':'Añadir','close':'Cerrar','search':'Buscar','back':'Atrás',
      'dark':'Oscuro','light':'Claro','tasks':'Tareas','habits':'Hábitos','goals':'Objetivos',
      'calories':'Calorías','breakfast':'Desayuno','lunch':'Almuerzo','dinner':'Cena',
      'snacks':'Tentempiés','welcome':'Te damos la bienvenida a FLUMEA','login':'Iniciar sesión',
      'logout':'Cerrar sesión','email':'Correo electrónico','password':'Contraseña','name':'Nombre',
      'language_settings':'Ajustes de idioma','choose_language':'Elige un idioma',
      'notifications_subtitle':'Alertas de tareas y hábitos','privacy_subtitle':'Gestiona tus datos',
    },
    'fr': {
      'language':'Langue','settings':'Paramètres','appearance':'Apparence','notifications':'Notifications',
      'privacy':'Confidentialité','security':'Sécurité','help':'Aide','account':'Compte',
      'home':'Accueil','plan':'Plan','progress':'Progression','food':'Alimentation',
      'today':'Aujourd’hui','save':'Enregistrer','cancel':'Annuler','done':'Terminé','delete':'Supprimer',
      'edit':'Modifier','add':'Ajouter','close':'Fermer','search':'Rechercher','back':'Retour',
      'dark':'Sombre','light':'Clair','tasks':'Tâches','habits':'Habitudes','goals':'Objectifs',
      'calories':'Calories','breakfast':'Petit-déjeuner','lunch':'Déjeuner','dinner':'Dîner',
      'snacks':'Collations','welcome':'Bienvenue sur FLUMEA','login':'Se connecter',
      'logout':'Se déconnecter','email':'E-mail','password':'Mot de passe','name':'Nom',
      'language_settings':'Paramètres de langue','choose_language':'Choisir une langue',
      'notifications_subtitle':'Alertes des tâches et habitudes','privacy_subtitle':'Gérer vos données',
    },
    'de': {
      'language':'Sprache','settings':'Einstellungen','appearance':'Darstellung','notifications':'Mitteilungen',
      'privacy':'Datenschutz','security':'Sicherheit','help':'Hilfe','account':'Konto',
      'home':'Startseite','plan':'Plan','progress':'Fortschritt','food':'Ernährung',
      'today':'Heute','save':'Speichern','cancel':'Abbrechen','done':'Fertig','delete':'Löschen',
      'edit':'Bearbeiten','add':'Hinzufügen','close':'Schließen','search':'Suchen','back':'Zurück',
      'dark':'Dunkel','light':'Hell','tasks':'Aufgaben','habits':'Gewohnheiten','goals':'Ziele',
      'calories':'Kalorien','breakfast':'Frühstück','lunch':'Mittagessen','dinner':'Abendessen',
      'snacks':'Snacks','welcome':'Willkommen bei FLUMEA','login':'Anmelden',
      'logout':'Abmelden','email':'E-Mail','password':'Passwort','name':'Name',
      'language_settings':'Spracheinstellungen','choose_language':'Sprache auswählen',
      'notifications_subtitle':'Aufgaben- und Gewohnheitsmeldungen','privacy_subtitle':'Daten verwalten',
    },
    'tr': {
      'language':'Dil','settings':'Ayarlar','appearance':'Görünüm','notifications':'Bildirimler',
      'privacy':'Gizlilik','security':'Güvenlik','help':'Yardım','account':'Hesap',
      'home':'Ana Sayfa','plan':'Plan','progress':'İlerleme','food':'Beslenme',
      'today':'Bugün','save':'Kaydet','cancel':'İptal','done':'Tamam','delete':'Sil',
      'edit':'Düzenle','add':'Ekle','close':'Kapat','search':'Ara','back':'Geri',
      'dark':'Koyu','light':'Açık','tasks':'Görevler','habits':'Alışkanlıklar','goals':'Hedefler',
      'calories':'Kalori','breakfast':'Kahvaltı','lunch':'Öğle yemeği','dinner':'Akşam yemeği',
      'snacks':'Atıştırmalıklar','welcome':'FLUMEA’ya hoş geldiniz','login':'Giriş yap',
      'logout':'Çıkış yap','email':'E-posta','password':'Şifre','name':'Ad',
      'language_settings':'Dil ayarları','choose_language':'Dil seçin',
      'notifications_subtitle':'Görev ve alışkanlık bildirimleri','privacy_subtitle':'Verilerinizi yönetin',
    },
    'pt': {
      'language':'Idioma','settings':'Configurações','appearance':'Aparência','notifications':'Notificações',
      'privacy':'Privacidade','security':'Segurança','help':'Ajuda','account':'Conta',
      'home':'Início','plan':'Plano','progress':'Progresso','food':'Alimentação',
      'today':'Hoje','save':'Salvar','cancel':'Cancelar','done':'Concluído','delete':'Excluir',
      'edit':'Editar','add':'Adicionar','close':'Fechar','search':'Pesquisar','back':'Voltar',
      'dark':'Escuro','light':'Claro','tasks':'Tarefas','habits':'Hábitos','goals':'Metas',
      'calories':'Calorias','breakfast':'Café da manhã','lunch':'Almoço','dinner':'Jantar',
      'snacks':'Lanches','welcome':'Bem-vindo ao FLUMEA','login':'Entrar',
      'logout':'Sair','email':'E-mail','password':'Senha','name':'Nome',
      'language_settings':'Configurações de idioma','choose_language':'Escolha um idioma',
      'notifications_subtitle':'Alertas de tarefas e hábitos','privacy_subtitle':'Gerencie seus dados',
    },
    'zh': {
      'language':'语言','settings':'设置','appearance':'外观','notifications':'通知',
      'privacy':'隐私','security':'安全','help':'帮助','account':'账户',
      'home':'首页','plan':'计划','progress':'进度','food':'饮食',
      'today':'今天','save':'保存','cancel':'取消','done':'完成','delete':'删除',
      'edit':'编辑','add':'添加','close':'关闭','search':'搜索','back':'返回',
      'dark':'深色','light':'浅色','tasks':'任务','habits':'习惯','goals':'目标',
      'calories':'卡路里','breakfast':'早餐','lunch':'午餐','dinner':'晚餐',
      'snacks':'零食','welcome':'欢迎使用 FLUMEA','login':'登录',
      'logout':'退出登录','email':'电子邮件','password':'密码','name':'姓名',
      'language_settings':'语言设置','choose_language':'选择语言',
      'notifications_subtitle':'任务和习惯提醒','privacy_subtitle':'管理您的数据',
    },
    'hi': {
      'language':'भाषा','settings':'सेटिंग्स','appearance':'दिखावट','notifications':'सूचनाएँ',
      'privacy':'गोपनीयता','security':'सुरक्षा','help':'मदद','account':'खाता',
      'home':'होम','plan':'योजना','progress':'प्रगति','food':'भोजन',
      'today':'आज','save':'सहेजें','cancel':'रद्द करें','done':'हो गया','delete':'हटाएँ',
      'edit':'संपादित करें','add':'जोड़ें','close':'बंद करें','search':'खोजें','back':'वापस',
      'dark':'डार्क','light':'लाइट','tasks':'कार्य','habits':'आदतें','goals':'लक्ष्य',
      'calories':'कैलोरी','breakfast':'नाश्ता','lunch':'दोपहर का भोजन','dinner':'रात का भोजन',
      'snacks':'स्नैक्स','welcome':'FLUMEA में आपका स्वागत है','login':'लॉग इन',
      'logout':'लॉग आउट','email':'ईमेल','password':'पासवर्ड','name':'नाम',
      'language_settings':'भाषा सेटिंग्स','choose_language':'भाषा चुनें',
      'notifications_subtitle':'कार्य और आदतों के अलर्ट','privacy_subtitle':'अपना डेटा प्रबंधित करें',
    },
    'ja': {
      'language':'言語','settings':'設定','appearance':'外観','notifications':'通知',
      'privacy':'プライバシー','security':'セキュリティ','help':'ヘルプ','account':'アカウント',
      'home':'ホーム','plan':'プラン','progress':'進捗','food':'食事',
      'today':'今日','save':'保存','cancel':'キャンセル','done':'完了','delete':'削除',
      'edit':'編集','add':'追加','close':'閉じる','search':'検索','back':'戻る',
      'dark':'ダーク','light':'ライト','tasks':'タスク','habits':'習慣','goals':'目標',
      'calories':'カロリー','breakfast':'朝食','lunch':'昼食','dinner':'夕食',
      'snacks':'軽食','welcome':'FLUMEAへようこそ','login':'ログイン',
      'logout':'ログアウト','email':'メールアドレス','password':'パスワード','name':'名前',
      'language_settings':'言語設定','choose_language':'言語を選択',
      'notifications_subtitle':'タスクと習慣の通知','privacy_subtitle':'データを管理',
    },
    'ru': {
      'language':'Язык','settings':'Настройки','appearance':'Внешний вид','notifications':'Уведомления',
      'privacy':'Конфиденциальность','security':'Безопасность','help':'Помощь','account':'Аккаунт',
      'home':'Главная','plan':'План','progress':'Прогресс','food':'Питание',
      'today':'Сегодня','save':'Сохранить','cancel':'Отмена','done':'Готово','delete':'Удалить',
      'edit':'Изменить','add':'Добавить','close':'Закрыть','search':'Поиск','back':'Назад',
      'dark':'Тёмная','light':'Светлая','tasks':'Задачи','habits':'Привычки','goals':'Цели',
      'calories':'Калории','breakfast':'Завтрак','lunch':'Обед','dinner':'Ужин',
      'snacks':'Перекусы','welcome':'Добро пожаловать в FLUMEA','login':'Войти',
      'logout':'Выйти','email':'Электронная почта','password':'Пароль','name':'Имя',
      'language_settings':'Настройки языка','choose_language':'Выберите язык',
      'notifications_subtitle':'Уведомления о задачах и привычках','privacy_subtitle':'Управление данными',
    },
  };
}

class _FlumeaLocalizationsDelegate
    extends LocalizationsDelegate<FlumeaLocalizations> {
  const _FlumeaLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      FlumeaLocalizations.supportedLocales.any(
        (supported) => supported.languageCode == locale.languageCode,
      );

  @override
  Future<FlumeaLocalizations> load(Locale locale) async =>
      FlumeaLocalizations(locale);

  @override
  bool shouldReload(_FlumeaLocalizationsDelegate old) => false;
}
