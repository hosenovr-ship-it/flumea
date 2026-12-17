import 'package:flutter/widgets.dart';
import 'language_controller.dart';

/// Central UI translations. Unknown phrases remain in Arabic until their
/// reviewed translations are added, preventing accidental loss of meaning.
class FlumeaLocalizations {
  final Locale locale;
  const FlumeaLocalizations(this.locale);
  static FlumeaLocalizations of(BuildContext context) =>
      Localizations.of<FlumeaLocalizations>(context, FlumeaLocalizations)!;
  static const LocalizationsDelegate<FlumeaLocalizations> delegate = _FlumeaLocalizationsDelegate();
  static const Map<String, List<String>> _translations = {
    'الرئيسية': ['Home', 'Inicio', 'Accueil', 'Startseite', 'Ana Sayfa', 'Início', '主页', 'मुखपृष्ठ', 'ホーム', 'Главная'],
    'الخطة': ['Plan', 'Plan', 'Plan', 'Plan', 'Plan', 'Plano', '计划', 'योजना', '計画', 'План'],
    'التقدم': ['Progress', 'Progreso', 'Progrès', 'Fortschritt', 'İlerleme', 'Progresso', '进度', 'प्रगति', '進捗', 'Прогресс'],
    'الحساب': ['Account', 'Cuenta', 'Compte', 'Konto', 'Hesap', 'Conta', '账户', 'खाता', 'アカウント', 'Аккаунт'],
    'الإعدادات': ['Settings', 'Ajustes', 'Paramètres', 'Einstellungen', 'Ayarlar', 'Configurações', '设置', 'सेटिंग्स', '設定', 'Настройки'],
    'اللغة': ['Language', 'Idioma', 'Langue', 'Sprache', 'Dil', 'Idioma', '语言', 'भाषा', '言語', 'Язык'],
    'المظهر': ['Appearance', 'Apariencia', 'Apparence', 'Darstellung', 'Görünüm', 'Aparência', '外观', 'रूप-रंग', '外観', 'Внешний вид'],
    'فاتح': ['Light', 'Claro', 'Clair', 'Hell', 'Açık', 'Claro', '浅色', 'लाइट', 'ライト', 'Светлая'],
    'داكن': ['Dark', 'Oscuro', 'Sombre', 'Dunkel', 'Koyu', 'Escuro', '深色', 'डार्क', 'ダーク', 'Тёмная'],
    'إلغاء': ['Cancel', 'Cancelar', 'Annuler', 'Abbrechen', 'İptal', 'Cancelar', '取消', 'रद्द करें', 'キャンセル', 'Отмена'],
    'حفظ': ['Save', 'Guardar', 'Enregistrer', 'Speichern', 'Kaydet', 'Salvar', '保存', 'सहेजें', '保存', 'Сохранить'],
    'رجوع': ['Back', 'Volver', 'Retour', 'Zurück', 'Geri', 'Voltar', '返回', 'वापस', '戻る', 'Назад'],
    'اليوم': ['Today', 'Hoy', 'Aujourd’hui', 'Heute', 'Bugün', 'Hoje', '今天', 'आज', '今日', 'Сегодня'],
    'مهام': ['Tasks', 'Tareas', 'Tâches', 'Aufgaben', 'Görevler', 'Tarefas', '任务', 'कार्य', 'タスク', 'Задачи'],
    'طعامك اليوم 🍴': ['Your food today 🍴', 'Tu comida de hoy 🍴', 'Votre repas du jour 🍴', 'Dein Essen heute 🍴', 'Bugünkü yemeğin 🍴', 'Sua comida hoje 🍴', '今天的饮食 🍴', 'आज का भोजन 🍴', '今日の食事 🍴', 'Ваша еда сегодня 🍴'],
    'الفطور': ['Breakfast', 'Desayuno', 'Petit-déjeuner', 'Frühstück', 'Kahvaltı', 'Café da manhã', '早餐', 'नाश्ता', '朝食', 'Завтрак'],
    'الغداء': ['Lunch', 'Almuerzo', 'Déjeuner', 'Mittagessen', 'Öğle yemeği', 'Almoço', '午餐', 'दोपहर का भोजन', '昼食', 'Обед'],
    'العشاء': ['Dinner', 'Cena', 'Dîner', 'Abendessen', 'Akşam yemeği', 'Jantar', '晚餐', 'रात का खाना', '夕食', 'Ужин'],
    'وجبة خفيفة': ['Snack', 'Merienda', 'Collation', 'Snack', 'Atıştırmalık', 'Lanche', '零食', 'नाश्ता', '軽食', 'Перекус'],
    'سعرة حرارية': ['calories', 'calorías', 'calories', 'Kalorien', 'kalori', 'calorias', '卡路里', 'कैलोरी', 'カロリー', 'калорий'],
    'تسجيل الخروج': ['Log out', 'Cerrar sesión', 'Se déconnecter', 'Abmelden', 'Çıkış yap', 'Sair', '退出登录', 'लॉग आउट', 'ログアウト', 'Выйти'],
    'الخصوصية': ['Privacy', 'Privacidad', 'Confidentialité', 'Datenschutz', 'Gizlilik', 'Privacidade', '隐私', 'गोपनीयता', 'プライバシー', 'Конфиденциальность'],
    'أمان الحساب': ['Account security', 'Seguridad de la cuenta', 'Sécurité du compte', 'Kontosicherheit', 'Hesap güvenliği', 'Segurança da conta', '账户安全', 'खाता सुरक्षा', 'アカウントの安全', 'Безопасность аккаунта'],
    'بيانات الحساب': ['Account data', 'Datos de la cuenta', 'Données du compte', 'Kontodaten', 'Hesap verileri', 'Dados da conta', '账户数据', 'खाता डेटा', 'アカウントデータ', 'Данные аккаунта'],
    'حذف الحساب': ['Delete account', 'Eliminar cuenta', 'Supprimer le compte', 'Konto löschen', 'Hesabı sil', 'Excluir conta', '删除账户', 'खाता हटाएं', 'アカウントを削除', 'Удалить аккаунт'],
    'تقدمك اليوم': ['Your progress today', 'Tu progreso de hoy', 'Votre progrès aujourd’hui', 'Dein Fortschritt heute', 'Bugünkü ilerlemen', 'Seu progresso hoje', '今日进度', 'आज की प्रगति', '今日の進捗', 'Ваш прогресс сегодня'],
    'خطة اليوم': ['Today\'s plan', 'Plan de hoy', 'Plan du jour', 'Tagesplan', 'Bugünün planı', 'Plano de hoje', '今日计划', 'आज की योजना', '今日の計画', 'План на сегодня'],
    'ابدأ الآن': ['Get started', 'Comenzar ahora', 'Commencer', 'Jetzt starten', 'Şimdi başla', 'Começar agora', '立即开始', 'अभी शुरू करें', '今すぐ始める', 'Начать'],
    'تسجيل الدخول': ['Log in', 'Iniciar sesión', 'Se connecter', 'Anmelden', 'Giriş yap', 'Entrar', '登录', 'लॉग इन', 'ログイン', 'Войти'],
    'إنشاء حساب': ['Create account', 'Crear cuenta', 'Créer un compte', 'Konto erstellen', 'Hesap oluştur', 'Criar conta', '创建账户', 'खाता बनाएं', 'アカウント作成', 'Создать аккаунт'],
    'البريد الإلكتروني': ['Email', 'Correo electrónico', 'E-mail', 'E-Mail', 'E-posta', 'E-mail', '电子邮件', 'ईमेल', 'メールアドレス', 'Электронная почта'],
    'كلمة المرور': ['Password', 'Contraseña', 'Mot de passe', 'Passwort', 'Şifre', 'Senha', '密码', 'पासवर्ड', 'パスワード', 'Пароль'],
    'الإشعارات': ['Notifications', 'Notificaciones', 'Notifications', 'Benachrichtigungen', 'Bildirimler', 'Notificações', '通知', 'सूचनाएं', '通知', 'Уведомления'],
    'شرب الماء': ['Drink water', 'Beber agua', 'Boire de l’eau', 'Wasser trinken', 'Su iç', 'Beber água', '喝水', 'पानी पिएं', '水を飲む', 'Пить воду'],
    'صباح الخير': ['Good morning', 'Buenos días', 'Bonjour', 'Guten Morgen', 'Günaydın', 'Bom dia', '早上好', 'सुप्रभात', 'おはようございます', 'Доброе утро'],
    'مساء الخير': ['Good evening', 'Buenas tardes', 'Bonsoir', 'Guten Abend', 'İyi akşamlar', 'Boa noite', '晚上好', 'शुभ संध्या', 'こんばんは', 'Добрый вечер'],
    'يوم جديد، فرصة جديدة لتصبح أفضل نسخة منك.': ['A new day, a new chance to become your best self.', 'Un nuevo día, una nueva oportunidad para ser tu mejor versión.', 'Un nouveau jour, une nouvelle chance de devenir la meilleure version de vous-même.', 'Ein neuer Tag, eine neue Chance, die beste Version deiner selbst zu werden.', 'Yeni bir gün, kendinin en iyi hâli olmak için yeni bir fırsat.', 'Um novo dia, uma nova oportunidade para ser sua melhor versão.', '新的一天，成为更好的自己的新机会。', 'एक नया दिन, अपना सर्वश्रेष्ठ बनने का नया मौका।', '新しい一日、より良い自分になる新しいチャンス。', 'Новый день — новый шанс стать лучшей версией себя.'],
    'نظم يومك وحقق أهدافك': ['Organize your day and achieve your goals', 'Organiza tu día y alcanza tus objetivos', 'Organisez votre journée et atteignez vos objectifs', 'Organisiere deinen Tag und erreiche deine Ziele', 'Gününü düzenle ve hedeflerine ulaş', 'Organize seu dia e alcance seus objetivos', '规划你的一天并实现目标', 'अपने दिन को व्यवस्थित करें और लक्ष्य प्राप्त करें', '一日を整理して目標を達成しましょう', 'Организуйте день и достигайте целей'],
    'ابدأ تسجيل إنجازاتك': ['Start tracking your achievements', 'Empieza a registrar tus logros', 'Commencez à suivre vos réussites', 'Beginne, deine Erfolge festzuhalten', 'Başarılarını kaydetmeye başla', 'Comece a registrar suas conquistas', '开始记录你的成就', 'अपनी उपलब्धियाँ दर्ज करना शुरू करें', '達成したことを記録しましょう', 'Начните записывать свои достижения'],
    'تم حفظ الطعام بنجاح ❤️‍🔥': ['Food saved successfully ❤️‍🔥', 'Comida guardada correctamente ❤️‍🔥', 'Repas enregistré avec succès ❤️‍🔥', 'Essen erfolgreich gespeichert ❤️‍🔥', 'Yemek başarıyla kaydedildi ❤️‍🔥', 'Alimento salvo com sucesso ❤️‍🔥', '食物保存成功 ❤️‍🔥', 'भोजन सफलतापूर्वक सहेजा गया ❤️‍🔥', '食事を保存しました ❤️‍🔥', 'Еда успешно сохранена ❤️‍🔥'],
    'تم حذف الوجبة 🗑️': ['Meal deleted 🗑️', 'Comida eliminada 🗑️', 'Repas supprimé 🗑️', 'Mahlzeit gelöscht 🗑️', 'Öğün silindi 🗑️', 'Refeição excluída 🗑️', '餐食已删除 🗑️', 'भोजन हटाया गया 🗑️', '食事を削除しました 🗑️', 'Приём пищи удалён 🗑️'],
    'تم تعديل الوجبة بنجاح ❤️‍🔥': ['Meal updated successfully ❤️‍🔥', 'Comida actualizada correctamente ❤️‍🔥', 'Repas modifié avec succès ❤️‍🔥', 'Mahlzeit erfolgreich aktualisiert ❤️‍🔥', 'Öğün başarıyla güncellendi ❤️‍🔥', 'Refeição atualizada com sucesso ❤️‍🔥', '餐食更新成功 ❤️‍🔥', 'भोजन सफलतापूर्वक अपडेट किया गया ❤️‍🔥', '食事を更新しました ❤️‍🔥', 'Приём пищи успешно обновлён ❤️‍🔥'],
    'تعديل الوجبة': ['Edit meal', 'Editar comida', 'Modifier le repas', 'Mahlzeit bearbeiten', 'Öğünü düzenle', 'Editar refeição', '编辑餐食', 'भोजन संपादित करें', '食事を編集', 'Изменить приём пищи'],
    'حذف الوجبة': ['Delete meal', 'Eliminar comida', 'Supprimer le repas', 'Mahlzeit löschen', 'Öğünü sil', 'Excluir refeição', '删除餐食', 'भोजन हटाएं', '食事を削除', 'Удалить приём пищи'],
    'اسم الطعام': ['Food name', 'Nombre del alimento', 'Nom de l’aliment', 'Lebensmittelname', 'Yemek adı', 'Nome do alimento', '食物名称', 'भोजन का नाम', '食品名', 'Название еды'],
    'حجم الحصة': ['Serving size', 'Tamaño de la porción', 'Taille de la portion', 'Portionsgröße', 'Porsiyon boyutu', 'Tamanho da porção', '份量', 'परोसने का आकार', '一人前の量', 'Размер порции'],
    'السعرات الحرارية': ['Calories', 'Calorías', 'Calories', 'Kalorien', 'Kalori', 'Calorias', '卡路里', 'कैलोरी', 'カロリー', 'Калории'],
    'اسم المهمة *': ['Task name *', 'Nombre de la tarea *', 'Nom de la tâche *', 'Aufgabenname *', 'Görev adı *', 'Nome da tarefa *', '任务名称 *', 'कार्य का नाम *', 'タスク名 *', 'Название задачи *'],
    'الوقت *': ['Time *', 'Hora *', 'Heure *', 'Uhrzeit *', 'Saat *', 'Horário *', '时间 *', 'समय *', '時刻 *', 'Время *'],
    'التصنيف *': ['Category *', 'Categoría *', 'Catégorie *', 'Kategorie *', 'Kategori *', 'Categoria *', '类别 *', 'श्रेणी *', 'カテゴリ *', 'Категория *'],
    'الإيموجي': ['Emoji', 'Emoji', 'Emoji', 'Emoji', 'Emoji', 'Emoji', '表情符号', 'इमोजी', '絵文字', 'Эмодзи'],
    'إضافة': ['Add', 'Añadir', 'Ajouter', 'Hinzufügen', 'Ekle', 'Adicionar', '添加', 'जोड़ें', '追加', 'Добавить'],
    'عرض المهمة': ['View task', 'Ver tarea', 'Voir la tâche', 'Aufgabe ansehen', 'Görevi görüntüle', 'Ver tarefa', '查看任务', 'कार्य देखें', 'タスクを見る', 'Просмотреть задачу'],
    'إعادة المهمة': ['Reset task', 'Restablecer tarea', 'Réinitialiser la tâche', 'Aufgabe zurücksetzen', 'Görevi sıfırla', 'Redefinir tarefa', '重置任务', 'कार्य रीसेट करें', 'タスクをリセット', 'Сбросить задачу'],
    'حذف المهمة': ['Delete task', 'Eliminar tarea', 'Supprimer la tâche', 'Aufgabe löschen', 'Görevi sil', 'Excluir tarefa', '删除任务', 'कार्य हटाएं', 'タスクを削除', 'Удалить задачу'],
    'عرض الهدف': ['View goal', 'Ver objetivo', 'Voir l’objectif', 'Ziel ansehen', 'Hedefi görüntüle', 'Ver objetivo', '查看目标', 'लक्ष्य देखें', '目標を見る', 'Просмотреть цель'],
    'إعادة الهدف': ['Reset goal', 'Restablecer objetivo', 'Réinitialiser l’objectif', 'Ziel zurücksetzen', 'Hedefi sıfırla', 'Redefinir objetivo', '重置目标', 'लक्ष्य रीसेट करें', '目標をリセット', 'Сбросить цель'],
    'حذف الهدف': ['Delete goal', 'Eliminar objetivo', 'Supprimer l’objectif', 'Ziel löschen', 'Hedefi sil', 'Excluir objetivo', '删除目标', 'लक्ष्य हटाएं', '目標を削除', 'Удалить цель'],
    'عرض العادة': ['View habit', 'Ver hábito', 'Voir l’habitude', 'Gewohnheit ansehen', 'Alışkanlığı görüntüle', 'Ver hábito', '查看习惯', 'आदत देखें', '習慣を見る', 'Просмотреть привычку'],
    'إعادة العادة': ['Reset habit', 'Restablecer hábito', 'Réinitialiser l’habitude', 'Gewohnheit zurücksetzen', 'Alışkanlığı sıfırla', 'Redefinir hábito', '重置习惯', 'आदत रीसेट करें', '習慣をリセット', 'Сбросить привычку'],
    'حذف العادة': ['Delete habit', 'Eliminar hábito', 'Supprimer l’habitude', 'Gewohnheit löschen', 'Alışkanlığı sil', 'Excluir hábito', '删除习惯', 'आदत हटाएं', '習慣を削除', 'Удалить привычку'],
    'اسم العادة': ['Habit name', 'Nombre del hábito', 'Nom de l’habitude', 'Name der Gewohnheit', 'Alışkanlık adı', 'Nome do hábito', '习惯名称', 'आदत का नाम', '習慣名', 'Название привычки'],
    'إعادة المحاولة': ['Try again', 'Intentar de nuevo', 'Réessayer', 'Erneut versuchen', 'Tekrar dene', 'Tentar novamente', '重试', 'पुनः प्रयास करें', '再試行', 'Повторить'],
    'كلمة المرور الجديدة': ['New password', 'Nueva contraseña', 'Nouveau mot de passe', 'Neues Passwort', 'Yeni şifre', 'Nova senha', '新密码', 'नया पासवर्ड', '新しいパスワード', 'Новый пароль'],
    'تأكيد كلمة المرور': ['Confirm password', 'Confirmar contraseña', 'Confirmer le mot de passe', 'Passwort bestätigen', 'Şifreyi onayla', 'Confirmar senha', '确认密码', 'पासवर्ड की पुष्टि करें', 'パスワードを確認', 'Подтвердите пароль'],
    'العادات': ['Habits', 'Hábitos', 'Habitudes', 'Gewohnheiten', 'Alışkanlıklar', 'Hábitos', '习惯', 'आदतें', '習慣', 'Привычки'],
    'المهام': ['Tasks', 'Tareas', 'Tâches', 'Aufgaben', 'Görevler', 'Tarefas', '任务', 'कार्य', 'タスク', 'Задачи'],
    'تسجيل وجبة': ['Log a meal', 'Registrar una comida', 'Enregistrer un repas', 'Mahlzeit erfassen', 'Öğün kaydet', 'Registrar uma refeição', '记录餐食', 'भोजन दर्ज करें', '食事を記録', 'Записать приём пищи'],
  };
  // English identifiers used by screens are mapped to the Arabic source
  // phrases already present in the translation table. Unknown identifiers
  // remain readable instead of being silently replaced with an empty value.
  static const Map<String, String> _keyAliases = {
    'home': 'الرئيسية',
    'plan': 'الخطة',
    'progress': 'التقدم',
    'account': 'الحساب',
    'settings': 'الإعدادات',
    'language': 'اللغة',
    'appearance': 'المظهر',
    'light': 'فاتح',
    'dark': 'داكن',
    'cancel': 'إلغاء',
    'save': 'حفظ',
    'back': 'رجوع',
    'today': 'اليوم',
    'tasks': 'مهام',
    'habits': 'العادات',
    'notifications': 'الإشعارات',
    'drink_water': 'شرب الماء',
    'privacy': 'الخصوصية',
    'account_security': 'أمان الحساب',
    'account_data': 'بيانات الحساب',
    'delete_account': 'حذف الحساب',
    'today_plan': 'خطة اليوم',
    'start_tracking_achievements': 'ابدأ تسجيل إنجازاتك',
    'add': 'إضافة',
    'retry': 'إعادة المحاولة',
    'edit_meal': 'تعديل الوجبة',
    'delete_meal': 'حذف الوجبة',
    'food_name': 'اسم الطعام',
    'serving_size': 'حجم الحصة',
    'calories': 'السعرات الحرارية',
    'task_name': 'اسم المهمة *',
    'time': 'الوقت *',
    'category': 'التصنيف *',
    'emoji': 'الإيموجي',
    'view_task': 'عرض المهمة',
    'reset_task': 'إعادة المهمة',
    'delete_task': 'حذف المهمة',
    'view_goal': 'عرض الهدف',
    'reset_goal': 'إعادة الهدف',
    'delete_goal': 'حذف الهدف',
    'view_habit': 'عرض العادة',
    'reset_habit': 'إعادة العادة',
    'delete_habit': 'حذف العادة',
    'habit_name': 'اسم العادة',
    'new_password': 'كلمة المرور الجديدة',
    'confirm_password': 'تأكيد كلمة المرور',
  };

  String text(String source) {
    final code = locale.languageCode;
    // Some existing widgets accidentally localize an already localized
    // result twice. Recognize known translated values and leave them intact.
    for (final entry in _translations.entries) {
      if (entry.value.contains(source)) return source;
    }
    final phrase = _keyAliases[source] ?? source;
    if (code == 'ar') return phrase;
    final values = _translations[phrase];
    if (values == null) return source;
    final index = FlumeaLanguageController.languages.indexWhere((item) => item.code == code);
    return index <= 0 || index > values.length ? source : values[index - 1];
  }
}

class _FlumeaLocalizationsDelegate extends LocalizationsDelegate<FlumeaLocalizations> {
  const _FlumeaLocalizationsDelegate();
  @override bool isSupported(Locale locale) => FlumeaLanguageController.languages.any((item) => item.code == locale.languageCode);
  @override Future<FlumeaLocalizations> load(Locale locale) async => FlumeaLocalizations(locale);
  @override bool shouldReload(_FlumeaLocalizationsDelegate old) => false;
}
