import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import 'flumea_localizations.dart';
import 'language_controller.dart';


String _privacyText(BuildContext context, String key) {
  final lang = FlumeaLocalizations.of(context).locale.languageCode;
  const values = <String, Map<String, String>>{
    'ar': {
      'back':'رجوع','privacy':'الخصوصية','privacy_sub':'تحكم في بياناتك وأمان حسابك وخصوصيتك',
      'security':'أمان الحساب','security_sub':'تغيير كلمة المرور وإدارة الأمان.',
      'data':'بيانات الحساب','data_sub':'عرض وإدارة بياناتك الشخصية.',
      'delete':'حذف الحساب','delete_sub':'حذف حسابك وبياناتك نهائيًا.',
      'policy':'سياسة الخصوصية','policy_sub':'اطّلع على كيفية جمع واستخدام بياناتك.',
      'safe_title':'بياناتك آمنة معنا','safe_body':'نحرص على حماية بياناتك الشخصية وفق أعلى معايير الأمان والخصوصية.',
      'delete_desc':'حذف حسابك وجميع بياناتك نهائيًا.','warning':'تنبيه مهم',
      'warning_body':'سيتم حذف حسابك وبياناتك المرتبطة به نهائيًا، ولا يمكن التراجع عن هذا الإجراء.',
      'delete_list':'ما الذي سيتم حذفه؟','delete_list_sub':'سيتم حذف جميع بياناتك بشكل نهائي، بما في ذلك:',
      'profile':'بيانات ملفك الشخصي','profile_sub':'الاسم، الصورة، ومعلومات الحساب.',
      'plans':'الخطط والمهام والعادات','plans_sub':'جميع خططك اليومية وسجلات العادات.',
      'food':'سجلات الطعام والسعرات','food_sub':'جميع وجباتك وسجلات السعرات الغذائية.',
      'goals':'الأهداف وإحصائيات التقدم','goals_sub':'جميع أهدافك وإحصائياتك.',
      'other':'جميع البيانات الأخرى','other_sub':'أي بيانات أخرى مرتبطة بحسابك في FLUMEA.',
      'confirm_password':'تأكيد كلمة المرور','confirm_delete_sub':'أدخل كلمة مرور حسابك لتأكيد الحذف.',
      'password':'كلمة المرور','cancel':'إلغاء','confirm_delete':'نعم، حذف الحساب',
      'password_short':'كلمة المرور يجب أن تحتوي على 6 أحرف أو أكثر.',
      'password_mismatch':'كلمتا المرور غير متطابقتين.','password_changed':'تم تغيير كلمة المرور بنجاح 🔐',
      'password_error':'تعذر تغيير كلمة المرور. حاول مرة أخرى.','unexpected':'حدث خطأ غير متوقع. حاول مرة أخرى.',
      'current_account':'الحساب الحالي','security_title':'أمان الحساب','security_body':'إدارة كلمة المرور وحماية حسابك','new_password_sub':'اختر كلمة مرور جديدة لحماية حسابك.',
      'account':'الحساب','change_password':'تغيير كلمة المرور','new_password':'كلمة المرور الجديدة',
      'confirm_new':'تأكيد كلمة المرور','password_rule':'يجب أن تحتوي كلمة المرور على 6 أحرف أو أكثر.',
      'save_password':'حفظ كلمة المرور','protected':'حسابك محمي. لا تشارك كلمة المرور مع أي شخص.',
      'hide':'إخفاء كلمة المرور','show':'إظهار كلمة المرور','load_error':'تعذر تحميل بيانات الحساب.',
      'not_available':'غير متوفر','no_name':'لم يتم تحديد الاسم','name':'الاسم',
      'email':'البريد الإلكتروني','created':'تاريخ إنشاء الحساب',
      'account_data_body':'عرض وإدارة بياناتك الشخصية',
      'account_data_note':'هذه البيانات تخص حسابك الحالي ويتم تحميلها مباشرة من حسابك في FLUMEA.',
      'policy_intro':'تعرف على كيفية جمع واستخدام وحماية بياناتك.',
      'policy_footer':'خصوصيتك مهمة بالنسبة لنا، ونحرص على أن تكون بياناتك تحت سيطرتك.',
      'account_missing':'لم يتم العثور على الحساب الحالي.',
      'enter_password_delete':'أدخل كلمة المرور لتأكيد حذف الحساب.',
      'wrong_password':'كلمة المرور غير صحيحة.','verify_failed':'تعذر التحقق من كلمة المرور.',
      'delete_failed':'تعذر حذف الحساب. حاول مرة أخرى.','delete_unexpected':'حدث خطأ أثناء حذف الحساب. حاول مرة أخرى.',
    },
    'en': {
      'back':'Back','privacy':'Privacy','privacy_sub':'Control your data, account security, and privacy.',
      'security':'Account security','security_sub':'Change your password and manage security.',
      'data':'Account data','data_sub':'View and manage your personal information.',
      'delete':'Delete account','delete_sub':'Permanently delete your account and data.',
      'policy':'Privacy policy','policy_sub':'Learn how your data is collected and used.',
      'safe_title':'Your data is safe with us','safe_body':'We work to protect your personal information with strong security and privacy practices.',
      'delete_desc':'Permanently delete your account and all its data.','warning':'Important warning',
      'warning_body':'Your account and its associated data will be permanently deleted. This action cannot be undone.',
      'delete_list':'What will be deleted?','delete_list_sub':'All your data will be permanently deleted, including:',
      'profile':'Profile information','profile_sub':'Name, photo, and account information.',
      'plans':'Plans, tasks, and habits','plans_sub':'All your daily plans and habit records.',
      'food':'Food and calorie records','food_sub':'All your meals and calorie records.',
      'goals':'Goals and progress statistics','goals_sub':'All your goals and statistics.',
      'other':'All other data','other_sub':'Any other data associated with your FLUMEA account.',
      'confirm_password':'Confirm password','confirm_delete_sub':'Enter your account password to confirm deletion.',
      'password':'Password','cancel':'Cancel','confirm_delete':'Yes, delete account',
      'password_short':'Password must contain at least 6 characters.',
      'password_mismatch':'The passwords do not match.','password_changed':'Password changed successfully 🔐',
      'password_error':'Could not change password. Please try again.','unexpected':'An unexpected error occurred. Please try again.',
      'current_account':'Current account','security_title':'Account security','security_body':'Manage your password and protect your account','new_password_sub':'Choose a new password to protect your account.',
      'account':'Account','change_password':'Change password','new_password':'New password',
      'confirm_new':'Confirm password','password_rule':'Password must contain at least 6 characters.',
      'save_password':'Save password','protected':'Your account is protected. Never share your password.',
      'hide':'Hide password','show':'Show password','load_error':'Could not load account data.',
      'not_available':'Not available','no_name':'No name set','name':'Name',
      'email':'Email address','created':'Account creation date',
      'account_data_body':'View and manage your personal information',
      'account_data_note':'This information belongs to your current account and is loaded directly from FLUMEA.',
      'policy_intro':'Learn how your data is collected, used, and protected.',
      'policy_footer':'Your privacy matters to us. We work to keep your data under your control.',
      'account_missing':'The current account could not be found.',
      'enter_password_delete':'Enter your password to confirm account deletion.',
      'wrong_password':'Incorrect password.','verify_failed':'Could not verify the password.',
      'delete_failed':'Could not delete the account. Please try again.','delete_unexpected':'An error occurred while deleting the account. Please try again.',
    },
    'es': {'security_title': 'Seguridad de la cuenta', 'security_body': 'Administra tu contraseña y protege tu cuenta', 'new_password_sub': 'Elige una nueva contraseña para proteger tu cuenta.', 'account': 'Cuenta', 'change_password': 'Cambiar contraseña', 'new_password': 'Nueva contraseña', 'confirm_new': 'Confirmar contraseña', 'password_rule': 'La contraseña debe contener al menos 6 caracteres.', 'save_password': 'Guardar contraseña', 'protected': 'Tu cuenta está protegida. Nunca compartas tu contraseña.'},
    'fr': {'security_title': 'Sécurité du compte', 'security_body': 'Gérez votre mot de passe et protégez votre compte', 'new_password_sub': 'Choisissez un nouveau mot de passe pour protéger votre compte.', 'account': 'Compte', 'change_password': 'Changer le mot de passe', 'new_password': 'Nouveau mot de passe', 'confirm_new': 'Confirmer le mot de passe', 'password_rule': 'Le mot de passe doit contenir au moins 6 caractères.', 'save_password': 'Enregistrer le mot de passe', 'protected': 'Votre compte est protégé. Ne partagez jamais votre mot de passe.'},
    'de': {'security_title': 'Kontosicherheit', 'security_body': 'Verwalte dein Passwort und schütze dein Konto', 'new_password_sub': 'Wähle ein neues Passwort, um dein Konto zu schützen.', 'account': 'Konto', 'change_password': 'Passwort ändern', 'new_password': 'Neues Passwort', 'confirm_new': 'Passwort bestätigen', 'password_rule': 'Das Passwort muss mindestens 6 Zeichen enthalten.', 'save_password': 'Passwort speichern', 'protected': 'Dein Konto ist geschützt. Teile dein Passwort niemals.'},
    'tr': {'security_title': 'Hesap güvenliği', 'security_body': 'Şifreni yönet ve hesabını koru', 'new_password_sub': 'Hesabını korumak için yeni bir şifre seç.', 'account': 'Hesap', 'change_password': 'Şifreyi değiştir', 'new_password': 'Yeni şifre', 'confirm_new': 'Şifreyi onayla', 'password_rule': 'Şifre en az 6 karakter içermelidir.', 'save_password': 'Şifreyi kaydet', 'protected': 'Hesabın korunuyor. Şifreni kimseyle paylaşma.'},
    'pt': {'security_title': 'Segurança da conta', 'security_body': 'Gerencie sua senha e proteja sua conta', 'new_password_sub': 'Escolha uma nova senha para proteger sua conta.', 'account': 'Conta', 'change_password': 'Alterar senha', 'new_password': 'Nova senha', 'confirm_new': 'Confirmar senha', 'password_rule': 'A senha deve conter pelo menos 6 caracteres.', 'save_password': 'Salvar senha', 'protected': 'Sua conta está protegida. Nunca compartilhe sua senha.'},
    'zh': {'security_title': '账户安全', 'security_body': '管理密码并保护账户', 'new_password_sub': '选择新密码以保护账户。', 'account': '账户', 'change_password': '更改密码', 'new_password': '新密码', 'confirm_new': '确认密码', 'password_rule': '密码至少需要包含 6 个字符。', 'save_password': '保存密码', 'protected': '你的账户受到保护。请勿分享密码。'},
    'hi': {'security_title': 'खाता सुरक्षा', 'security_body': 'अपना पासवर्ड प्रबंधित करें और खाते को सुरक्षित रखें', 'new_password_sub': 'अपने खाते की सुरक्षा के लिए नया पासवर्ड चुनें।', 'account': 'खाता', 'change_password': 'पासवर्ड बदलें', 'new_password': 'नया पासवर्ड', 'confirm_new': 'पासवर्ड की पुष्टि करें', 'password_rule': 'पासवर्ड में कम से कम 6 अक्षर होने चाहिए।', 'save_password': 'पासवर्ड सहेजें', 'protected': 'आपका खाता सुरक्षित है। अपना पासवर्ड किसी के साथ साझा न करें।'},
    'ja': {'security_title': 'アカウントのセキュリティ', 'security_body': 'パスワードを管理してアカウントを保護します', 'new_password_sub': 'アカウントを保護する新しいパスワードを設定してください。', 'account': 'アカウント', 'change_password': 'パスワードを変更', 'new_password': '新しいパスワード', 'confirm_new': 'パスワードを確認', 'password_rule': 'パスワードは6文字以上である必要があります。', 'save_password': 'パスワードを保存', 'protected': 'アカウントは保護されています。パスワードを共有しないでください。'},
    'ru': {'security_title': 'Безопасность аккаунта', 'security_body': 'Управляйте паролем и защитите аккаунт', 'new_password_sub': 'Выберите новый пароль для защиты аккаунта.', 'account': 'Аккаунт', 'change_password': 'Изменить пароль', 'new_password': 'Новый пароль', 'confirm_new': 'Подтвердите пароль', 'password_rule': 'Пароль должен содержать не менее 6 символов.', 'save_password': 'Сохранить пароль', 'protected': 'Ваш аккаунт защищён. Никогда не сообщайте свой пароль.'},
  };
  const fallback = <String, String>{
    'back':'Back','privacy':'Privacy','privacy_sub':'Control your data, account security, and privacy.',
    'security':'Account security','security_sub':'Change your password and manage security.',
    'data':'Account data','data_sub':'View and manage your personal information.',
    'delete':'Delete account','delete_sub':'Permanently delete your account and data.',
    'policy':'Privacy policy','policy_sub':'Learn how your data is collected and used.',
    'safe_title':'Your data is safe with us','safe_body':'We work to protect your personal information with strong security and privacy practices.',
    'delete_desc':'Permanently delete your account and all its data.','warning':'Important warning',
    'warning_body':'Your account and its associated data will be permanently deleted. This action cannot be undone.',
    'delete_list':'What will be deleted?','delete_list_sub':'All your data will be permanently deleted, including:',
    'profile':'Profile information','profile_sub':'Name, photo, and account information.',
    'plans':'Plans, tasks, and habits','plans_sub':'All your daily plans and habit records.',
    'food':'Food and calorie records','food_sub':'All your meals and calorie records.',
    'goals':'Goals and progress statistics','goals_sub':'All your goals and statistics.',
    'other':'All other data','other_sub':'Any other data associated with your FLUMEA account.',
    'confirm_password':'Confirm password','confirm_delete_sub':'Enter your account password to confirm deletion.',
    'password':'Password','cancel':'Cancel','confirm_delete':'Yes, delete account',
    'password_short':'Password must contain at least 6 characters.',
    'password_mismatch':'The passwords do not match.','password_changed':'Password changed successfully 🔐',
    'password_error':'Could not change password. Please try again.','unexpected':'An unexpected error occurred. Please try again.',
    'current_account':'Current account','security_title':'Account security','security_body':'Manage your password and protect your account',
    'account':'Account','change_password':'Change password','new_password':'New password',
    'confirm_new':'Confirm password','password_rule':'Password must contain at least 6 characters.',
    'save_password':'Save password','protected':'Your account is protected. Never share your password.',
    'hide':'Hide password','show':'Show password','load_error':'Could not load account data.',
    'not_available':'Not available','no_name':'No name set','name':'Name',
    'email':'Email address','created':'Account creation date',
    'account_data_body':'View and manage your personal information',
    'account_data_note':'This information belongs to your current account and is loaded directly from FLUMEA.',
    'policy_intro':'Learn how your data is collected, used, and protected.',
    'policy_footer':'Your privacy matters to us. We work to keep your data under your control.',
    'account_missing':'The current account could not be found.',
    'enter_password_delete':'Enter your password to confirm account deletion.',
    'wrong_password':'Incorrect password.','verify_failed':'Could not verify the password.',
    'delete_failed':'Could not delete the account. Please try again.','delete_unexpected':'An error occurred while deleting the account. Please try again.',
  };
  final languageValues = values[lang];
  return languageValues?[key] ?? fallback[key] ?? key;
}



String _privacyPolicyText(BuildContext context, int index) {
  final language = FlumeaLocalizations.of(context).locale.languageCode;
  const policy = <String, List<String>>{
    'ar': [
      '1. البيانات التي نجمعها',
      'قد يحتفظ FLUMEA ببيانات الحساب التي تدخلها مثل الاسم والبريد الإلكتروني وصورة الملف الشخصي.',
      'قد تُحفظ أيضًا البيانات التي تنشئها داخل التطبيق، مثل المهام والعادات والأهداف وسجلات الطعام والتقدم.',
      '2. كيف نستخدم بياناتك',
      'نستخدم البيانات لتشغيل ميزات FLUMEA وعرض معلومات حسابك وحفظ خططك ومهامك وعاداتك وأهدافك.',
      'قد نستخدم بياناتك لتقديم الميزات التي تطلبها وتحسين تجربة استخدام التطبيق.',
      '3. حماية بياناتك',
      'نستخدم خدمات Supabase لإدارة المصادقة وقاعدة البيانات والتخزين وفق إعدادات الأمان المطبقة على المشروع.',
      'لا تشارك كلمة مرور حسابك مع أي شخص، وحافظ على بيانات تسجيل الدخول الخاصة بك.',
      '4. مشاركة البيانات',
      'لا نبيع بياناتك الشخصية. قد تتم معالجة البيانات عبر الخدمات الضرورية لتشغيل ميزات التطبيق، وفق إعدادات تلك الخدمات.',
      '5. حذف بياناتك',
      'يمكنك استخدام خيار حذف الحساب من إعدادات الخصوصية لبدء حذف حسابك والبيانات المرتبطة به.',
      'حذف الحساب إجراء نهائي ولا يمكن التراجع عنه بعد اكتماله.',
      '6. تحديث سياسة الخصوصية',
      'قد نحدّث هذه السياسة عند إضافة ميزات أو تغييرات جديدة إلى FLUMEA. سيتم عرض النسخة المحدثة داخل التطبيق.',
    ],
    'en': [
      '1. Data We Collect',
      'FLUMEA may store account information you provide, such as your name, email address, and profile photo.',
      'Information you create in the app may also be saved, including tasks, habits, goals, food logs, and progress records.',
      '2. How We Use Your Data',
      'We use data to operate FLUMEA features, display your account information, and save your plans, tasks, habits, and goals.',
      'We may use your data to provide the features you request and improve your app experience.',
      '3. Data Protection',
      'We use Supabase services for authentication, database, and storage, according to the security settings applied to the project.',
      'Do not share your account password with anyone, and keep your sign-in details secure.',
      '4. Data Sharing',
      'We do not sell your personal data. Data may be processed by services necessary to operate app features, according to those services’ settings.',
      '5. Deleting Your Data',
      'You can use the Delete Account option in Privacy Settings to start deleting your account and its associated data.',
      'Account deletion is permanent and cannot be reversed once completed.',
      '6. Privacy Policy Updates',
      'We may update this policy when new FLUMEA features or changes are introduced. The updated version will be shown in the app.',
    ],
    'es': [
      '1. Datos que recopilamos',
      'FLUMEA puede guardar los datos de cuenta que proporcionas, como tu nombre, correo electrónico y foto de perfil.',
      'También pueden guardarse los datos que creas en la aplicación, como tareas, hábitos, objetivos, registros de comida y progreso.',
      '2. Cómo usamos tus datos',
      'Usamos los datos para operar las funciones de FLUMEA, mostrar la información de tu cuenta y guardar tus planes, tareas, hábitos y objetivos.',
      'Podemos usar tus datos para ofrecer las funciones que solicitas y mejorar tu experiencia en la aplicación.',
      '3. Protección de datos',
      'Usamos los servicios de Supabase para la autenticación, la base de datos y el almacenamiento, según la configuración de seguridad del proyecto.',
      'No compartas tu contraseña con nadie y mantén seguros tus datos de inicio de sesión.',
      '4. Compartición de datos',
      'No vendemos tus datos personales. Los servicios necesarios para operar las funciones de la aplicación pueden procesar datos según su configuración.',
      '5. Eliminación de tus datos',
      'Puedes usar la opción Eliminar cuenta en los ajustes de privacidad para iniciar la eliminación de tu cuenta y sus datos asociados.',
      'La eliminación de la cuenta es permanente y no se puede deshacer una vez completada.',
      '6. Actualizaciones de la política de privacidad',
      'Podemos actualizar esta política cuando se añadan funciones o cambios a FLUMEA. La versión actualizada se mostrará en la aplicación.',
    ],
    'fr': [
      '1. Données collectées',
      'FLUMEA peut enregistrer les informations de compte que vous fournissez, comme votre nom, votre adresse e-mail et votre photo de profil.',
      'Les données que vous créez dans l’application peuvent également être enregistrées : tâches, habitudes, objectifs, repas et progression.',
      '2. Utilisation de vos données',
      'Nous utilisons les données pour faire fonctionner les fonctionnalités de FLUMEA, afficher les informations de votre compte et enregistrer vos plans, tâches, habitudes et objectifs.',
      'Nous pouvons utiliser vos données pour fournir les fonctionnalités demandées et améliorer votre expérience.',
      '3. Protection des données',
      'Nous utilisons les services Supabase pour l’authentification, la base de données et le stockage, selon les paramètres de sécurité du projet.',
      'Ne partagez votre mot de passe avec personne et protégez vos identifiants.',
      '4. Partage des données',
      'Nous ne vendons pas vos données personnelles. Les services nécessaires au fonctionnement de l’application peuvent traiter des données selon leurs paramètres.',
      '5. Suppression de vos données',
      'Vous pouvez utiliser l’option Supprimer le compte dans les paramètres de confidentialité pour lancer la suppression de votre compte et des données associées.',
      'La suppression du compte est définitive et ne peut pas être annulée une fois terminée.',
      '6. Mises à jour de la politique',
      'Nous pouvons mettre cette politique à jour lorsque FLUMEA ajoute des fonctionnalités ou évolue. La version actualisée sera affichée dans l’application.',
    ],
    'de': [
      '1. Erhobene Daten',
      'FLUMEA kann die von dir angegebenen Kontodaten speichern, etwa deinen Namen, deine E-Mail-Adresse und dein Profilbild.',
      'Auch in der App erstellte Daten können gespeichert werden, darunter Aufgaben, Gewohnheiten, Ziele, Mahlzeiten und Fortschrittsdaten.',
      '2. Verwendung deiner Daten',
      'Wir verwenden Daten, um FLUMEA-Funktionen bereitzustellen, deine Kontoinformationen anzuzeigen und Pläne, Aufgaben, Gewohnheiten und Ziele zu speichern.',
      'Wir können deine Daten verwenden, um angeforderte Funktionen bereitzustellen und die Nutzungserfahrung zu verbessern.',
      '3. Datenschutz',
      'Wir verwenden Supabase für Authentifizierung, Datenbank und Speicherung gemäß den für das Projekt geltenden Sicherheitseinstellungen.',
      'Teile dein Kontopasswort nicht und bewahre deine Anmeldedaten sicher auf.',
      '4. Weitergabe von Daten',
      'Wir verkaufen keine personenbezogenen Daten. Für den Betrieb der App erforderliche Dienste können Daten gemäß ihren Einstellungen verarbeiten.',
      '5. Löschen deiner Daten',
      'Mit der Option Konto löschen in den Datenschutzeinstellungen kannst du die Löschung deines Kontos und der zugehörigen Daten starten.',
      'Die Kontolöschung ist endgültig und kann nach Abschluss nicht rückgängig gemacht werden.',
      '6. Aktualisierungen der Datenschutzerklärung',
      'Wir können diese Erklärung bei neuen FLUMEA-Funktionen oder Änderungen aktualisieren. Die aktuelle Version wird in der App angezeigt.',
    ],
    'tr': [
      '1. Toplanan Veriler',
      'FLUMEA; adın, e-posta adresin ve profil fotoğrafın gibi sağladığın hesap bilgilerini saklayabilir.',
      'Uygulamada oluşturduğun görevler, alışkanlıklar, hedefler, yemek kayıtları ve ilerleme verileri de saklanabilir.',
      '2. Verilerini Nasıl Kullanıyoruz',
      'Verileri FLUMEA özelliklerini çalıştırmak, hesap bilgilerini göstermek ve planlarını, görevlerini, alışkanlıklarını ve hedeflerini kaydetmek için kullanırız.',
      'Verilerini istediğin özellikleri sunmak ve uygulama deneyimini geliştirmek için kullanabiliriz.',
      '3. Veri Güvenliği',
      'Kimlik doğrulama, veritabanı ve depolama için projeye uygulanan güvenlik ayarlarına uygun olarak Supabase hizmetlerini kullanırız.',
      'Hesap şifreni kimseyle paylaşma ve giriş bilgilerini güvende tut.',
      '4. Veri Paylaşımı',
      'Kişisel verilerini satmayız. Uygulama özelliklerini çalıştırmak için gerekli hizmetler, kendi ayarlarına göre verileri işleyebilir.',
      '5. Verilerini Silme',
      'Hesabını ve ilişkili verileri silme işlemini başlatmak için Gizlilik Ayarları bölümündeki Hesabı Sil seçeneğini kullanabilirsin.',
      'Hesap silme işlemi kalıcıdır ve tamamlandıktan sonra geri alınamaz.',
      '6. Gizlilik Politikası Güncellemeleri',
      'FLUMEA’ya yeni özellikler veya değişiklikler eklendiğinde bu politikayı güncelleyebiliriz. Güncel sürüm uygulamada gösterilir.',
    ],
    'pt': [
      '1. Dados que recolhemos',
      'O FLUMEA pode guardar os dados de conta que fornece, como nome, endereço de e-mail e fotografia de perfil.',
      'Os dados criados na aplicação também podem ser guardados, incluindo tarefas, hábitos, objetivos, registos de refeições e progresso.',
      '2. Como utilizamos os seus dados',
      'Utilizamos os dados para operar as funcionalidades do FLUMEA, apresentar as informações da conta e guardar planos, tarefas, hábitos e objetivos.',
      'Podemos utilizar os seus dados para fornecer as funcionalidades solicitadas e melhorar a experiência na aplicação.',
      '3. Proteção de dados',
      'Utilizamos os serviços Supabase para autenticação, base de dados e armazenamento, de acordo com as definições de segurança do projeto.',
      'Não partilhe a sua palavra-passe e mantenha os dados de acesso protegidos.',
      '4. Partilha de dados',
      'Não vendemos os seus dados pessoais. Os serviços necessários ao funcionamento da aplicação podem processar dados de acordo com as respetivas definições.',
      '5. Eliminar os seus dados',
      'Pode utilizar a opção Eliminar conta nas definições de privacidade para iniciar a eliminação da conta e dos dados associados.',
      'A eliminação da conta é permanente e não pode ser revertida após a conclusão.',
      '6. Atualizações da política de privacidade',
      'Podemos atualizar esta política quando forem adicionadas funcionalidades ou alterações ao FLUMEA. A versão atualizada será apresentada na aplicação.',
    ],
    'zh': [
      '1. 我们收集的数据',
      'FLUMEA 可能会保存你提供的账户信息，例如姓名、电子邮件地址和个人头像。',
      '应用中创建的数据也可能被保存，包括任务、习惯、目标、饮食记录和进度记录。',
      '2. 我们如何使用你的数据',
      '我们使用这些数据来运行 FLUMEA 功能、显示账户信息，并保存你的计划、任务、习惯和目标。',
      '我们可能会使用你的数据来提供你请求的功能并改善应用体验。',
      '3. 数据保护',
      '我们使用 Supabase 服务进行身份验证、数据库和存储，并遵循项目中适用的安全设置。',
      '请勿与他人分享账户密码，并妥善保管登录信息。',
      '4. 数据共享',
      '我们不会出售你的个人数据。运行应用功能所必需的服务可能会根据其设置处理数据。',
      '5. 删除你的数据',
      '你可以在隐私设置中使用“删除账户”选项，开始删除账户及相关数据。',
      '账户删除是永久操作，完成后无法撤销。',
      '6. 隐私政策更新',
      '当 FLUMEA 添加新功能或发生变化时，我们可能会更新本政策。更新后的版本将在应用中显示。',
    ],
    'hi': [
      '1. हम कौन-सा डेटा एकत्र करते हैं',
      'FLUMEA आपके द्वारा दी गई खाता जानकारी, जैसे नाम, ईमेल पता और प्रोफ़ाइल फ़ोटो, संग्रहीत कर सकता है।',
      'ऐप में आपके द्वारा बनाया गया डेटा भी सहेजा जा सकता है, जैसे कार्य, आदतें, लक्ष्य, भोजन रिकॉर्ड और प्रगति।',
      '2. हम आपके डेटा का उपयोग कैसे करते हैं',
      'हम FLUMEA सुविधाएँ चलाने, खाता जानकारी दिखाने और आपकी योजनाएँ, कार्य, आदतें तथा लक्ष्य सहेजने के लिए डेटा का उपयोग करते हैं।',
      'आपके अनुरोधित फीचर प्रदान करने और ऐप अनुभव बेहतर बनाने के लिए हम डेटा का उपयोग कर सकते हैं।',
      '3. डेटा सुरक्षा',
      'हम परियोजना की सुरक्षा सेटिंग्स के अनुसार प्रमाणीकरण, डेटाबेस और स्टोरेज के लिए Supabase सेवाओं का उपयोग करते हैं।',
      'अपना पासवर्ड किसी के साथ साझा न करें और लॉगिन विवरण सुरक्षित रखें।',
      '4. डेटा साझा करना',
      'हम आपका व्यक्तिगत डेटा नहीं बेचते। ऐप सुविधाएँ चलाने के लिए आवश्यक सेवाएँ अपनी सेटिंग्स के अनुसार डेटा संसाधित कर सकती हैं।',
      '5. अपना डेटा हटाना',
      'आप गोपनीयता सेटिंग्स में खाता हटाएँ विकल्प का उपयोग करके अपना खाता और उससे जुड़ा डेटा हटाने की प्रक्रिया शुरू कर सकते हैं।',
      'खाता हटाना स्थायी है और पूरा होने के बाद इसे वापस नहीं किया जा सकता।',
      '6. गोपनीयता नीति में अपडेट',
      'FLUMEA में नई सुविधाएँ या बदलाव आने पर हम इस नीति को अपडेट कर सकते हैं। नया संस्करण ऐप में दिखाया जाएगा।',
    ],
    'ja': [
      '1. 収集するデータ',
      'FLUMEA は、氏名、メールアドレス、プロフィール写真など、提供されたアカウント情報を保存する場合があります。',
      'アプリ内で作成したタスク、習慣、目標、食事記録、進捗データも保存される場合があります。',
      '2. データの利用方法',
      'FLUMEA の機能提供、アカウント情報の表示、プラン・タスク・習慣・目標の保存のためにデータを使用します。',
      'リクエストされた機能の提供やアプリ体験の改善にデータを使用する場合があります。',
      '3. データの保護',
      'プロジェクトに適用されたセキュリティ設定に従い、認証、データベース、ストレージに Supabase のサービスを使用します。',
      'アカウントのパスワードを他人と共有せず、ログイン情報を安全に管理してください。',
      '4. データの共有',
      '個人データを販売することはありません。アプリ機能の運用に必要なサービスが、それぞれの設定に従ってデータを処理する場合があります。',
      '5. データの削除',
      'プライバシー設定の「アカウントを削除」から、アカウントと関連データの削除を開始できます。',
      'アカウントの削除は永久的で、完了後に取り消すことはできません。',
      '6. プライバシーポリシーの更新',
      'FLUMEA に新機能や変更が追加された場合、このポリシーを更新することがあります。更新版はアプリ内に表示されます。',
    ],
    'ru': [
      '1. Какие данные мы собираем',
      'FLUMEA может сохранять предоставленные вами данные аккаунта, например имя, адрес электронной почты и фотографию профиля.',
      'Также могут сохраняться данные, созданные в приложении: задачи, привычки, цели, записи о питании и прогрессе.',
      '2. Как мы используем ваши данные',
      'Мы используем данные для работы функций FLUMEA, отображения информации аккаунта и сохранения планов, задач, привычек и целей.',
      'Мы можем использовать данные для предоставления запрошенных функций и улучшения работы приложения.',
      '3. Защита данных',
      'Мы используем сервисы Supabase для аутентификации, базы данных и хранения в соответствии с настройками безопасности проекта.',
      'Не сообщайте пароль от аккаунта другим людям и храните данные для входа в безопасности.',
      '4. Передача данных',
      'Мы не продаём ваши персональные данные. Сервисы, необходимые для работы функций приложения, могут обрабатывать данные согласно своим настройкам.',
      '5. Удаление ваших данных',
      'Вы можете начать удаление аккаунта и связанных с ним данных с помощью пункта «Удалить аккаунт» в настройках конфиденциальности.',
      'Удаление аккаунта необратимо после завершения.',
      '6. Обновления политики конфиденциальности',
      'Мы можем обновлять эту политику при добавлении функций или изменений в FLUMEA. Обновлённая версия будет доступна в приложении.',
    ],
  };
  final normalizedLanguage = language == 'zh_CN' ? 'zh' : language;
  final texts = policy[normalizedLanguage] ?? policy['en']!;
  return index >= 0 && index < texts.length ? texts[index] : '';
}


class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const Color navy = Color(0xFF102A4C);
  static const Color blue = Color(0xFF1976D2);
  static const Color mint = Color(0xFF2BC7A5);
  static const Color lightBlue = Color(0xFFEAF3FF);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final background = Theme.of(context).scaffoldBackgroundColor;
    final primary = scheme.onSurface;
    final secondary = isDark
        ? const Color(0xFFB8C2CC)
        : const Color(0xFF8290A2);
    final card = isDark ? const Color(0xFF121820) : Colors.white;
    final border = isDark ? const Color(0xFF2A3540) : const Color(0xFFE4EBF2);
    final iconBlue = isDark ? const Color(0xFF1C3857) : lightBlue;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(MediaQuery.sizeOf(context).width < 600 ? 0.76 : 1.0),
          ),
          child: Directionality(
          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Text(
                      'FLUMEA',
                      style: TextStyle(
                        color: isDark ? const Color(0xFF6EA7E6) : navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 4,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: _privacyText(context, 'back'),
                      icon: Icon(
                        Icons.arrow_forward,
                        color: primary,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                // اجعل الأيقونة على اليسار والعنوان والوصف على اليمين بشكل صريح.
                Row(
                  // ترتيب مادي ثابت: أيقونة الخصوصية يسار الشاشة والعنوان في أقصى اليمين.
                  textDirection: TextDirection.ltr,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: iconBlue,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        color: blue,
                        size: 31,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: Text(
                                _privacyText(context, 'privacy'),
                                textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: primary,
                                  fontSize: 25,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: double.infinity,
                              child: Text(
                                _privacyText(context, 'privacy_sub'),
                                textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: secondary,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                _PrivacyOption(
                  title: _privacyText(context, 'security'),
                  subtitle: _privacyText(context, 'security_sub'),
                  icon: Icons.shield_outlined,
                  iconColor: mint,
                  iconBackground: isDark
                      ? const Color(0xFF12372F)
                      : const Color(0xFFE4F8F3),
                  cardColor: card,
                  borderColor: isDark
                      ? const Color(0xFF24483F)
                      : const Color(0xFFCDEFE6),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AccountSecurityScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _PrivacyOption(
                  title: _privacyText(context, 'data'),
                  subtitle: _privacyText(context, 'data_sub'),
                  icon: Icons.person_outline_rounded,
                  iconColor: blue,
                  iconBackground: iconBlue,
                  cardColor: card,
                  borderColor: border,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AccountDataScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _PrivacyOption(
                  title: _privacyText(context, 'delete'),
                  subtitle: _privacyText(context, 'delete_sub'),
                  icon: Icons.delete_outline_rounded,
                  iconColor: const Color(0xFFE45B5B),
                  iconBackground: isDark
                      ? const Color(0xFF3A2024)
                      : const Color(0xFFFFE9E9),
                  cardColor: isDark
                      ? const Color(0xFF171315)
                      : const Color(0xFFFFFBFB),
                  borderColor: isDark
                      ? const Color(0xFF543038)
                      : const Color(0xFFFFD4D4),
                  onTap: () => _showDeleteNotice(context),
                ),
                const SizedBox(height: 16),
                _PrivacyOption(
                  title: _privacyText(context, 'policy'),
                  subtitle: _privacyText(context, 'policy_sub'),
                  icon: Icons.description_outlined,
                  iconColor: const Color(0xFF8067D8),
                  iconBackground: isDark
                      ? const Color(0xFF2D2746)
                      : const Color(0xFFF0ECFF),
                  cardColor: card,
                  borderColor: border,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PrivacyPolicyDetailsScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF102C29)
                        : const Color(0xFFEAFBF7),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF22534C)
                          : const Color(0xFFD1F2EA),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF17443D)
                              : const Color(0xFFDDF7F0),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.verified_user_outlined,
                          color: mint,
                          size: 31,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _privacyText(context, 'safe_title'),
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                color: primary,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _privacyText(context, 'safe_body'),
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                color: secondary,
                                fontSize: 12.5,
                                height: 1.5,
                              ),
                            ),
                          ],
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
      ),
    );
  }


  static void _showDeleteNotice(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const DeleteAccountScreen(),
      ),
    );
  }
}


class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isDeleting = false;

  static const Color danger = Color(0xFFE45B5B);
  static const Color dangerLight = Color(0xFFFFE9E9);

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _deleteAccount() async {
    final messenger = ScaffoldMessenger.of(context);
    final password = _passwordController.text.trim();
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    final email = user?.email;

    if (user == null || email == null || email.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _privacyText(context, 'account_missing'),
              textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
              textAlign: TextAlign.right,
            ),
          ),
        );
      return;
    }

    if (password.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _privacyText(context, 'enter_password_delete'),
              textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
              textAlign: TextAlign.right,
            ),
          ),
        );
      return;
    }

    setState(() => _isDeleting = true);

    try {
      // نتحقق من كلمة المرور أولًا قبل تنفيذ الحذف النهائي.
      await client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      await client.rpc('delete_my_account');

      if (!mounted) return;

      try {
        await client.auth.signOut(scope: SignOutScope.local);
      } catch (_) {}

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    } on AuthException catch (error) {
      if (!mounted) return;

      setState(() => _isDeleting = false);

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              error.message.isNotEmpty
                  ? _privacyText(context, 'wrong_password')
                  : _privacyText(context, 'verify_failed'),
              textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
              textAlign: TextAlign.right,
            ),
          ),
        );
    } on PostgrestException catch (error) {
      if (!mounted) return;

      setState(() => _isDeleting = false);

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              error.message.isNotEmpty
                  ? error.message
                  : _privacyText(context, 'delete_failed'),
              textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
              textAlign: TextAlign.right,
            ),
          ),
        );
    } catch (_) {
      if (!mounted) return;

      setState(() => _isDeleting = false);

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _privacyText(context, 'delete_unexpected'),
              textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
              textAlign: TextAlign.right,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.onSurface;
    final secondary = isDark
        ? const Color(0xFFB8C2CC)
        : const Color(0xFF8290A2);

    final background = theme.scaffoldBackgroundColor;
    final card = isDark ? const Color(0xFF121820) : Colors.white;
    final border = isDark
        ? const Color(0xFF2A3540)
        : const Color(0xFFE4EBF2);

    final dangerBorder =
        isDark ? const Color(0xFF5A3038) : const Color(0xFFFFD0D0);
    final inputFill = isDark ? const Color(0xFF1A2028) : const Color(0xFFF5F7FA);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Directionality(
          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Text(
                      'FLUMEA',
                      style: TextStyle(
                        color: isDark ? const Color(0xFF6EA7E6) : PrivacyScreen.navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 4,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _isDeleting
                          ? null
                          : () => Navigator.of(context).pop(),
                      tooltip: _privacyText(context, 'back'),
                      icon: Icon(
                        Icons.arrow_forward,
                        color: primary,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // عنوان الصفحة
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF3A2024)
                            : dangerLight,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: danger,
                        size: 31,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _privacyText(context, 'delete'),
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              color: primary,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _privacyText(context, 'delete_desc'),
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              color: secondary,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // تنبيه مهم
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2A171A) : const Color(0xFFFFF2F2),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: dangerBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF6D2C35)
                              : const Color(0xFFFFDCDC),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.priority_high_rounded,
                          color: danger,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _privacyText(context, 'warning'),
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFFFF8D8D)
                                    : const Color(0xFFAA2D2D),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _privacyText(context, 'warning_body'),
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                color: primary,
                                fontSize: 13,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // البيانات التي سيتم حذفها
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _privacyText(context, 'delete_list'),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: primary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        _privacyText(context, 'delete_list_sub'),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: secondary,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _DeleteDataRow(
                        icon: Icons.person_outline_rounded,
                        iconColor: PrivacyScreen.blue,
                        iconBackground: isDark
                            ? const Color(0xFF1C3857)
                            : PrivacyScreen.lightBlue,
                        title: _privacyText(context, 'profile'),
                        subtitle: _privacyText(context, 'profile_sub'),
                        primary: primary,
                        secondary: secondary,
                        border: border,
                      ),
                      _DeleteDataRow(
                        icon: Icons.task_alt_rounded,
                        iconColor: PrivacyScreen.mint,
                        iconBackground: isDark
                            ? const Color(0xFF12372F)
                            : const Color(0xFFE4F8F3),
                        title: _privacyText(context, 'plans'),
                        subtitle: _privacyText(context, 'plans_sub'),
                        primary: primary,
                        secondary: secondary,
                        border: border,
                      ),
                      _DeleteDataRow(
                        icon: Icons.restaurant_outlined,
                        iconColor: const Color(0xFFE79B22),
                        iconBackground: isDark
                            ? const Color(0xFF3A2D18)
                            : const Color(0xFFFFF5DF),
                        title: _privacyText(context, 'food'),
                        subtitle: _privacyText(context, 'food_sub'),
                        primary: primary,
                        secondary: secondary,
                        border: border,
                      ),
                      _DeleteDataRow(
                        icon: Icons.bar_chart_rounded,
                        iconColor: const Color(0xFF8067D8),
                        iconBackground: isDark
                            ? const Color(0xFF2D2746)
                            : const Color(0xFFF0ECFF),
                        title: _privacyText(context, 'goals'),
                        subtitle: _privacyText(context, 'goals_sub'),
                        primary: primary,
                        secondary: secondary,
                        border: border,
                      ),
                      _DeleteDataRow(
                        icon: Icons.description_outlined,
                        iconColor: isDark
                            ? const Color(0xFFB8C2CC)
                            : const Color(0xFF7B8794),
                        iconBackground: isDark
                            ? const Color(0xFF252B33)
                            : const Color(0xFFF0F3F6),
                        title: _privacyText(context, 'other'),
                        subtitle: _privacyText(context, 'other_sub'),
                        primary: primary,
                        secondary: secondary,
                        border: border,
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // تأكيد كلمة المرور
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1C3857)
                                  : PrivacyScreen.lightBlue,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.lock_outline_rounded,
                              color: PrivacyScreen.blue,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _privacyText(context, 'confirm_new'),
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    color: primary,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _privacyText(context, 'confirm_delete_sub'),
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    color: secondary,
                                    fontSize: 12.5,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        enabled: !_isDeleting,
                        decoration: InputDecoration(
                          hintText: _privacyText(context, 'password'),
                          hintTextDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                          filled: true,
                          fillColor: inputFill,
                          prefixIcon: IconButton(
                            onPressed: _isDeleting
                                ? null
                                : () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: isDark
                                  ? const Color(0xFF9AA7B4)
                                  : const Color(0xFF8290A2),
                            ),
                          ),
                          suffixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: PrivacyScreen.blue,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide(
                              color: border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: PrivacyScreen.blue,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // أزرار الإجراء
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 58,
                        child: OutlinedButton(
                          onPressed: _isDeleting
                              ? null
                              : () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: isDark
                                ? const Color(0xFF1B2940)
                                : const Color(0xFFEAF1FF),
                            foregroundColor:
                                isDark ? const Color(0xFFBFD9FF) : PrivacyScreen.navy,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            _privacyText(context, 'cancel'),
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SizedBox(
                        height: 58,
                        child: FilledButton(
                          onPressed: _isDeleting ? null : _deleteAccount,
                          style: FilledButton.styleFrom(
                            backgroundColor: danger,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                isDark ? const Color(0xFF673238) : const Color(0xFFF3A5A5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: _isDeleting
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _privacyText(context, 'confirm_delete'),
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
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
      ),
    );
  }
}

class _DeleteDataRow extends StatelessWidget {
  const _DeleteDataRow({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.primary,
    required this.secondary,
    required this.border,
    this.showDivider = true,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final Color primary;
  final Color secondary;
  final Color border;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: border))
            : null,
      ),
      child: Row(
        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: primary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: secondary,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({super.key});

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _newPasswordVisible = false;
  bool _confirmPasswordVisible = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (newPassword.length < 6) {
      _showMessage(_privacyText(context, 'password_short'));
      return;
    }

    if (newPassword != confirmPassword) {
      _showMessage(_privacyText(context, 'password_mismatch'));
      return;
    }

    setState(() => _isSaving = true);

    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      if (!mounted) return;

      _newPasswordController.clear();
      _confirmPasswordController.clear();

      _showMessage(_privacyText(context, 'password_changed'));
    } on AuthException catch (error) {
      if (!mounted) return;
      _showMessage(
        error.message.isNotEmpty
            ? error.message
            : _privacyText(context, 'password_error'),
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage(_privacyText(context, 'unexpected'));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
            textAlign: TextAlign.right,
          ),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.onSurface;
    final secondary = isDark
        ? const Color(0xFFB8C2CC)
        : const Color(0xFF8290A2);
    final background = theme.scaffoldBackgroundColor;
    final card = isDark ? const Color(0xFF121820) : Colors.white;
    final border = isDark ? const Color(0xFF2A3540) : const Color(0xFFE4EBF2);

    final user = Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? _privacyText(context, 'current_account');

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Directionality(
          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Text(
                      'FLUMEA',
                      style: TextStyle(
                        color: isDark
                            ? const Color(0xFF6EA7E6)
                            : PrivacyScreen.navy,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 4,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      tooltip: _privacyText(context, 'back'),
                      icon: Icon(
                        Icons.arrow_forward,
                        color: primary,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1C3857)
                            : PrivacyScreen.lightBlue,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.shield_outlined,
                        color: PrivacyScreen.mint,
                        size: 31,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _privacyText(context, 'security'),
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              color: primary,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _privacyText(context, 'security_body'),
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              color: secondary,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1C3857)
                              : PrivacyScreen.lightBlue,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.email_outlined,
                          color: isDark
                              ? const Color(0xFF6EA7E6)
                              : PrivacyScreen.blue,
                          size: 27,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _privacyText(context, 'account'),
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                color: primary,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              email,
                              textAlign: TextAlign.left,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: secondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Directionality(
                          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                          child: Text(
                            _privacyText(context, 'change_password'),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: primary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Directionality(
                          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                          child: Text(
                            _privacyText(context, 'new_password_sub'),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: secondary,
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _PasswordField(
                        controller: _newPasswordController,
                        label: FlumeaLocalizations.of(context).text(_privacyText(context, 'new_password')),
                        visible: _newPasswordVisible,
                        onToggle: () {
                          setState(() {
                            _newPasswordVisible = !_newPasswordVisible;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      _PasswordField(
                        controller: _confirmPasswordController,
                        label: FlumeaLocalizations.of(context).text(_privacyText(context, 'confirm_new')),
                        visible: _confirmPasswordVisible,
                        onToggle: () {
                          setState(() {
                            _confirmPasswordVisible =
                                !_confirmPasswordVisible;
                          });
                        },
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _privacyText(context, 'password_rule'),
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: secondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _changePassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: PrivacyScreen.blue,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: isDark
                                ? const Color(0xFF26384B)
                                : const Color(0xFFB9CCE0),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _privacyText(context, 'save_password'),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF102C29)
                        : const Color(0xFFEAFBF7),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF22534C)
                          : const Color(0xFFD1F2EA),
                    ),
                  ),
                  child: Row(
                    textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF17443D)
                              : const Color(0xFFDDF7F0),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.verified_user_outlined,
                          color: PrivacyScreen.mint,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          _privacyText(context, 'protected'),
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            color: primary,
                            fontSize: 12.5,
                            height: 1.5,
                            fontWeight: FontWeight.w600,
                          ),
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

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.visible,
    required this.onToggle,
  });

  final TextEditingController controller;
  final String label;
  final bool visible;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.onSurface;
    final secondary = isDark
        ? const Color(0xFFB8C2CC)
        : const Color(0xFF8290A2);

    return TextField(
      controller: controller,
      obscureText: !visible,
      textDirection: TextDirection.ltr,
      style: TextStyle(color: primary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: secondary),
        prefixIcon: Icon(
          Icons.lock_outline_rounded,
          color: isDark
              ? const Color(0xFF6EA7E6)
              : PrivacyScreen.blue,
        ),
        suffixIcon: IconButton(
          onPressed: onToggle,
          tooltip: visible ? _privacyText(context, 'hide') : _privacyText(context, 'show'),
          icon: Icon(
            visible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: secondary,
          ),
        ),
        filled: true,
        fillColor: isDark ? const Color(0xFF0F151B) : const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: isDark
                ? const Color(0xFF2A3540)
                : const Color(0xFFE4EBF2),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: isDark
                ? const Color(0xFF2A3540)
                : const Color(0xFFE4EBF2),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: PrivacyScreen.blue,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class _PrivacyOption extends StatelessWidget {
  const _PrivacyOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.cardColor,
    required this.borderColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final Color cardColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.onSurface;
    final secondary = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFB8C2CC)
        : const Color(0xFF8290A2);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            // ترتيب مادي ثابت: السهم يسارًا، النص في الوسط ومحاذى لليمين، والأيقونة يمينًا.
            textDirection: TextDirection.ltr,
            children: [
              Icon(
                Icons.chevron_left_rounded,
                color: secondary,
                size: 30,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        title,
                        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: primary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        subtitle,
                        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: secondary,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 30,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class AccountDataScreen extends StatefulWidget {
  const AccountDataScreen({super.key});

  @override
  State<AccountDataScreen> createState() => _AccountDataScreenState();
}

class _AccountDataScreenState extends State<AccountDataScreen> {
  late Future<Map<String, dynamic>?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<Map<String, dynamic>?> _loadProfile() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;

    if (user == null) {
      return null;
    }

    final result = await client
        .from('profiles')
        .select('full_name, avatar_url, created_at')
        .eq('id', user.id)
        .maybeSingle();

    return result;
  }

  Future<void> _refresh() async {
    setState(() {
      _profileFuture = _loadProfile();
    });
    await _profileFuture;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.onSurface;
    final secondary = isDark
        ? const Color(0xFFB8C2CC)
        : const Color(0xFF8290A2);
    final background = theme.scaffoldBackgroundColor;
    final card = isDark ? const Color(0xFF121820) : Colors.white;
    final border = isDark
        ? const Color(0xFF2A3540)
        : const Color(0xFFE4EBF2);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Directionality(
          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 30),
              child: FutureBuilder<Map<String, dynamic>?>(
                future: _profileFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.7,
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return _AccountDataError(
                      message: _privacyText(context, 'load_error'),
                      onRetry: _refresh,
                    );
                  }

                  final user = Supabase.instance.client.auth.currentUser;
                  final profile = snapshot.data;
                  final fullName =
                      (profile?['full_name'] as String?)?.trim() ?? '';
                  final avatarUrl =
                      (profile?['avatar_url'] as String?)?.trim() ?? '';
                  final email = user?.email ?? _privacyText(context, 'not_available');
                  final createdAt =
                      (profile?['created_at'] as String?) ?? user?.createdAt;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        textDirection: TextDirection.ltr,
                        children: [
                          Text(
                            'FLUMEA',
                            style: TextStyle(
                              color: isDark
                                  ? const Color(0xFF6EA7E6)
                                  : PrivacyScreen.navy,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 4,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            tooltip: _privacyText(context, 'back'),
                            icon: Icon(
                              Icons.arrow_forward,
                              color: primary,
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1C3857)
                                  : PrivacyScreen.lightBlue,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              Icons.person_outline_rounded,
                              color: isDark
                                  ? const Color(0xFF6EA7E6)
                                  : PrivacyScreen.blue,
                              size: 31,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _privacyText(context, 'data'),
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    color: primary,
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _privacyText(context, 'account_data_body'),
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    color: secondary,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: card,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: CircleAvatar(
                                radius: 46,
                                backgroundColor: isDark
                                    ? const Color(0xFF1C3857)
                                    : PrivacyScreen.lightBlue,
                                backgroundImage: avatarUrl.isNotEmpty
                                    ? NetworkImage(avatarUrl)
                                    : null,
                                child: avatarUrl.isEmpty
                                    ? Icon(
                                        Icons.person_rounded,
                                        size: 48,
                                        color: isDark
                                            ? const Color(0xFF6EA7E6)
                                            : PrivacyScreen.blue,
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              fullName.isEmpty ? _privacyText(context, 'no_name') : fullName,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: primary,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              email,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: secondary,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      _AccountDataItem(
                        icon: Icons.person_outline_rounded,
                        title: _privacyText(context, 'name'),
                        value:
                            fullName.isEmpty ? _privacyText(context, 'no_name') : fullName,
                        cardColor: card,
                        borderColor: border,
                        iconColor: PrivacyScreen.blue,
                        iconBackground: isDark
                            ? const Color(0xFF1C3857)
                            : PrivacyScreen.lightBlue,
                      ),
                      const SizedBox(height: 14),
                      _AccountDataItem(
                        icon: Icons.email_outlined,
                        title: _privacyText(context, 'email'),
                        value: email,
                        cardColor: card,
                        borderColor: border,
                        iconColor: PrivacyScreen.mint,
                        iconBackground: isDark
                            ? const Color(0xFF12372F)
                            : const Color(0xFFE4F8F3),
                      ),
                      const SizedBox(height: 14),
                      _AccountDataItem(
                        icon: Icons.calendar_today_outlined,
                        title: _privacyText(context, 'created'),
                        value: _formatDate(createdAt),
                        cardColor: card,
                        borderColor: border,
                        iconColor: const Color(0xFF8067D8),
                        iconBackground: isDark
                            ? const Color(0xFF2D2746)
                            : const Color(0xFFF0ECFF),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF102C29)
                              : const Color(0xFFEAFBF7),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF22534C)
                                : const Color(0xFFD1F2EA),
                          ),
                        ),
                        child: Row(
                          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF17443D)
                                    : const Color(0xFFDDF7F0),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.verified_user_outlined,
                                color: PrivacyScreen.mint,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                _privacyText(context, 'account_data_note'),
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  color: primary,
                                  fontSize: 12.5,
                                  height: 1.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(String? value) {
    if (value == null || value.isEmpty) {
      return _privacyText(context, 'not_available');
    }

    final date = DateTime.tryParse(value);
    if (date == null) {
      return _privacyText(context, 'not_available');
    }

    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();

    return '$day/$month/$year';
  }
}

class _AccountDataItem extends StatelessWidget {
  const _AccountDataItem({
    required this.icon,
    required this.title,
    required this.value,
    required this.cardColor,
    required this.borderColor,
    required this.iconColor,
    required this.iconBackground,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color cardColor;
  final Color borderColor;
  final Color iconColor;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.onSurface;
    final secondary = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFB8C2CC)
        : const Color(0xFF8290A2);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: secondary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  textAlign: TextAlign.left,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: primary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountDataError extends StatelessWidget {
  const _AccountDataError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.onSurface;
    final secondary = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFB8C2CC)
        : const Color(0xFF8290A2);

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 52,
              color: secondary,
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: primary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(FlumeaLocalizations.of(context).text('إعادة المحاولة')),
            ),
          ],
        ),
      ),
    );
  }
}


class PrivacyPolicyDetailsScreen extends StatelessWidget {
  const PrivacyPolicyDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final primary = theme.colorScheme.onSurface;
    final secondary = isDark
        ? const Color(0xFFB8C2CC)
        : const Color(0xFF8290A2);
    final background = theme.scaffoldBackgroundColor;
    final card = isDark ? const Color(0xFF121820) : Colors.white;
    final border = isDark ? const Color(0xFF2A3540) : const Color(0xFFE4EBF2);
    final rtl = FlumeaLanguageController.isRtl;
    const headingIndexes = <int>{0, 3, 6, 9, 11, 14};

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      textDirection: TextDirection.ltr,
                      children: [
                        Text(
                          'FLUMEA',
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFF6EA7E6)
                                : PrivacyScreen.navy,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 4,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          tooltip: _privacyText(context, 'back'),
                          icon: Icon(
                            Icons.arrow_forward,
                            color: primary,
                            size: 28,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF2D2746)
                                : const Color(0xFFF0ECFF),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.policy_outlined,
                            color: Color(0xFF8067D8),
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            _privacyText(context, 'policy'),
                            textAlign: rtl ? TextAlign.right : TextAlign.left,
                            style: TextStyle(
                              color: primary,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _privacyText(context, 'policy_intro'),
                      textAlign: rtl ? TextAlign.right : TextAlign.left,
                      style: TextStyle(
                        color: secondary,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: List<Widget>.generate(16, (index) {
                          final isHeading = headingIndexes.contains(index);
                          final text = _privacyPolicyText(context, index);
                          return Padding(
                            padding: EdgeInsets.only(
                              top: isHeading ? 16 : 8,
                              bottom: isHeading ? 5 : 8,
                            ),
                            child: Text(
                              text,
                              textDirection:
                                  rtl ? TextDirection.rtl : TextDirection.ltr,
                              textAlign:
                                  rtl ? TextAlign.right : TextAlign.left,
                              style: TextStyle(
                                color: isHeading ? primary : secondary,
                                fontSize: isHeading ? 16 : 13.5,
                                height: 1.65,
                                fontWeight: isHeading
                                    ? FontWeight.w800
                                    : FontWeight.w400,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF102C29)
                            : const Color(0xFFEAFBF7),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF22534C)
                              : const Color(0xFFD1F2EA),
                        ),
                      ),
                      child: Text(
                        _privacyText(context, 'policy_footer'),
                        textDirection:
                            rtl ? TextDirection.rtl : TextDirection.ltr,
                        textAlign: rtl ? TextAlign.right : TextAlign.left,
                        style: TextStyle(
                          color: primary,
                          fontSize: 13,
                          height: 1.6,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
