import 'dart:async';
// ignore_for_file: unused_field, unused_element

import 'dart:io';

import 'package:flutter/material.dart';
import 'flumea_time_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bottom_navigation.dart';
import 'theme_controller.dart';
import 'services/flumea_notification_service.dart';
import 'privacy_screen.dart';
import 'login_screen.dart';
import 'language_screen.dart';
import 'language_controller.dart';
import 'flumea_localizations.dart';

String _accountLocalizedText(BuildContext context, String key) {
  const aliases = <String, String>{
    'account': 'الحساب', 'appearance': 'المظهر', 'back': 'رجوع',
    'cancel': 'إلغاء', 'dark': 'داكن', 'language': 'اللغة',
    'light': 'فاتح', 'logout': 'تسجيل الخروج', 'name': 'الاسم',
    'notifications': 'الإشعارات',
    'notifications_subtitle': 'اختر التنبيهات التي تساعدك دون إزعاج.',
    'privacy': 'الخصوصية', 'privacy_subtitle': 'تحكم في بياناتك وخصوصيتك',
    'settings': 'الإعدادات',
  };
  final source = aliases[key] ?? key;
  const extra = <String, List<String>>{
    'اختيار صورة الحساب': ['Choose profile picture', 'Elegir foto de perfil', 'Choisir une photo de profil', 'Profilbild auswählen', 'Profil fotoğrafı seç', 'Escolher foto do perfil', '选择头像', 'प्रोफ़ाइल फ़ोटो चुनें', 'プロフィール写真を選択', 'Выбрать фото профиля'],
    'أمان الحساب': ['Account security', 'Seguridad de la cuenta', 'Sécurité du compte', 'Kontosicherheit', 'Hesap güvenliği', 'Segurança da conta', '账户安全', 'खाता सुरक्षा', 'アカウントの安全', 'Безопасность аккаунта'],
    'إدارة كلمة المرور وحماية حسابك': ['Manage your password and protect your account', 'Administra tu contraseña y protege tu cuenta', 'Gérez votre mot de passe et protégez votre compte', 'Verwalte dein Passwort und schütze dein Konto', 'Şifreni yönet ve hesabını koru', 'Gerencie sua senha e proteja sua conta', '管理密码并保护账户', 'अपना पासवर्ड प्रबंधित करें और खाते को सुरक्षित रखें', 'パスワードを管理してアカウントを保護', 'Управляйте паролем и защитите аккаунт'],
    'تغيير كلمة المرور': ['Change password', 'Cambiar contraseña', 'Changer le mot de passe', 'Passwort ändern', 'Şifreyi değiştir', 'Alterar senha', '更改密码', 'पासवर्ड बदलें', 'パスワードを変更', 'Изменить пароль'],
    'اختر كلمة مرور جديدة لحماية حسابك.': ['Choose a new password to protect your account.', 'Elige una nueva contraseña para proteger tu cuenta.', 'Choisissez un nouveau mot de passe pour protéger votre compte.', 'Wähle ein neues Passwort, um dein Konto zu schützen.', 'Hesabını korumak için yeni bir şifre seç.', 'Escolha uma nova senha para proteger sua conta.', '选择新密码以保护账户。', 'अपने खाते की सुरक्षा के लिए नया पासवर्ड चुनें।', 'アカウントを保護する新しいパスワードを設定してください。', 'Выберите новый пароль для защиты аккаунта.'],
    'حفظ كلمة المرور': ['Save password', 'Guardar contraseña', 'Enregistrer le mot de passe', 'Passwort speichern', 'Şifreyi kaydet', 'Salvar senha', '保存密码', 'पासवर्ड सहेजें', 'パスワードを保存', 'Сохранить пароль'],
    'كلمة المرور يجب أن تحتوي على 6 أحرف على الأقل.': ['Password must contain at least 6 characters.', 'La contraseña debe contener al menos 6 caracteres.', 'Le mot de passe doit contenir au moins 6 caractères.', 'Das Passwort muss mindestens 6 Zeichen enthalten.', 'Şifre en az 6 karakter içermelidir.', 'A senha deve conter pelo menos 6 caracteres.', '密码至少需要包含 6 个字符。', 'पासवर्ड में कम से कम 6 अक्षर होने चाहिए।', 'パスワードは6文字以上である必要があります。', 'Пароль должен содержать не менее 6 символов.'],
    'الاسم': ['Name','Nombre','Nom','Name','Ad','Nome','姓名','नाम','名前','Имя'],
    'اختر التنبيهات التي تساعدك دون إزعاج.': [
      'Choose the notifications that help you without disturbing you.',
      'Elige las notificaciones que te ayudan sin molestarte.',
      'Choisissez les notifications utiles sans vous déranger.',
      'Wähle hilfreiche Benachrichtigungen ohne dich zu stören.',
      'Seni rahatsız etmeden yardımcı olan bildirimleri seç.',
      'Escolha notificações úteis sem incomodar você.',
      '选择有帮助且不会打扰你的通知。',
      'ऐसी सूचनाएँ चुनें जो बिना परेशान किए मदद करें।',
      '邪魔にならず役立つ通知を選択してください。',
      'Выберите полезные уведомления, которые не будут мешать.',
    ],
    'تحكم في بياناتك وخصوصيتك': [
      'Manage your data and privacy','Controla tus datos y privacidad',
      'Gérez vos données et votre confidentialité',
      'Verwalte deine Daten und Privatsphäre',
      'Verilerini ve gizliliğini yönet',
      'Gerencie seus dados e sua privacidade','管理你的数据和隐私',
      'अपने डेटा और गोपनीयता को प्रबंधित करें','データとプライバシーを管理',
      'Управляйте своими данными и конфиденциальностью',
    ],
    'اختر الشكل الذي يناسب تجربتك في FLUMEA': [
      'Choose the look that suits your FLUMEA experience.',
      'Elige el estilo que mejor se adapte a tu experiencia con FLUMEA.',
      'Choisissez l’apparence qui convient à votre expérience FLUMEA.',
      'Wähle das Design, das zu deiner FLUMEA-Erfahrung passt.',
      'FLUMEA deneyimine uygun görünümü seç.',
      'Escolha a aparência ideal para sua experiência no FLUMEA.',
      '选择适合你 FLUMEA 体验的外观。',
      'अपने FLUMEA अनुभव के अनुकूल रूप चुनें।',
      'FLUMEA の利用体験に合った外観を選択してください。',
      'Выберите оформление, подходящее для работы с FLUMEA.',
    ],
    'ألوان واضحة ومشرقة': ['Clear and bright colors','Colores claros y brillantes','Des couleurs claires et lumineuses','Klare und helle Farben','Açık ve canlı renkler','Cores claras e vibrantes','清晰明亮的颜色','स्पष्ट और चमकीले रंग','明るく鮮やかな色','Ясные и яркие цвета'],
    'مظهر هادئ ومريح للعين': ['A calm, eye-friendly look','Un aspecto tranquilo y agradable a la vista','Une apparence calme et reposante pour les yeux','Ein ruhiges, augenschonendes Design','Sakin ve gözleri yormayan görünüm','Uma aparência tranquila e confortável para os olhos','舒适护眼的外观','शांत और आँखों को आराम देने वाला रूप','目に優しい落ち着いた外観','Спокойный и приятный для глаз вид'],
    'الدعم والمساعدة': ['Support & Help','Soporte y ayuda','Assistance et aide','Support und Hilfe','Destek ve yardım','Suporte e ajuda','支持与帮助','सहायता और समर्थन','サポートとヘルプ','Поддержка и помощь'],
    'مركز المساعدة': ['Help Center','Centro de ayuda','Centre d’aide','Hilfezentrum','Yardım Merkezi','Central de ajuda','帮助中心','सहायता केंद्र','ヘルプセンター','Центр помощи'],
    'الأسئلة الشائعة': ['Frequently asked questions','Preguntas frecuentes','Questions fréquentes','Häufig gestellte Fragen','Sık sorulan sorular','Perguntas frequentes','常见问题','अक्सर पूछे जाने वाले प्रश्न','よくある質問','Часто задаваемые вопросы'],
    'تواصل معنا': ['Contact us','Contáctanos','Contactez-nous','Kontaktiere uns','Bize ulaşın','Fale conosco','联系我们','हमसे संपर्क करें','お問い合わせ','Свяжитесь с нами'],
    'نحن هنا لمساعدتك': ['We are here to help you','Estamos aquí para ayudarte','Nous sommes là pour vous aider','Wir sind hier, um dir zu helfen','Sana yardımcı olmak için buradayız','Estamos aqui para ajudar você','我们随时为你提供帮助','हम आपकी सहायता के लिए यहाँ हैं','私たちがお手伝いします','Мы готовы вам помочь'],
    'اختيار من المعرض': ['Choose from gallery', 'Elegir de la galería', 'Choisir dans la galerie', 'Aus Galerie wählen', 'Galeriden seç', 'Escolher da galeria', '从相册选择', 'गैलरी से चुनें', 'ギャラリーから選択', 'Выбрать из галереи'],
    'التقاط صورة بالكاميرا': ['Take a photo', 'Tomar una foto', 'Prendre une photo', 'Foto aufnehmen', 'Fotoğraf çek', 'Tirar uma foto', '拍照', 'फ़ोटो लें', '写真を撮る', 'Сделать фото'],
    'تعذر اختيار الصورة': ['Could not select image', 'No se pudo seleccionar la imagen', 'Impossible de sélectionner l’image', 'Bild konnte nicht ausgewählt werden', 'Görsel seçilemedi', 'Não foi possível selecionar a imagem', '无法选择图片', 'छवि नहीं चुनी जा सकी', '画像を選択できませんでした', 'Не удалось выбрать изображение'],
    'حدث خطأ أثناء اختيار الصورة.': ['An error occurred while selecting the image.', 'Ocurrió un error al seleccionar la imagen.', 'Une erreur est survenue lors de la sélection de l’image.', 'Beim Auswählen des Bildes ist ein Fehler aufgetreten.', 'Görsel seçilirken bir hata oluştu.', 'Ocorreu um erro ao selecionar a imagem.', '选择图片时发生错误。', 'छवि चुनते समय त्रुटि हुई।', '画像の選択中にエラーが発生しました。', 'Произошла ошибка при выборе изображения.'],
    'تعذر رفع الصورة': ['Could not upload image', 'No se pudo subir la imagen', 'Impossible de téléverser l’image', 'Bild konnte nicht hochgeladen werden', 'Görsel yüklenemedi', 'Não foi possível enviar a imagem', '无法上传图片', 'छवि अपलोड नहीं हो सकी', '画像をアップロードできませんでした', 'Не удалось загрузить изображение'],
    'تعذر حفظ صورة الحساب': ['Could not save profile picture', 'No se pudo guardar la foto de perfil', 'Impossible d’enregistrer la photo de profil', 'Profilbild konnte nicht gespeichert werden', 'Profil fotoğrafı kaydedilemedi', 'Não foi possível salvar a foto do perfil', '无法保存头像', 'प्रोफ़ाइल फ़ोटो सहेजी नहीं जा सकी', 'プロフィール画像を保存できませんでした', 'Не удалось сохранить фото профиля'],
    'حاول مرة أخرى.': ['Please try again.', 'Inténtalo de nuevo.', 'Veuillez réessayer.', 'Bitte versuche es erneut.', 'Lütfen tekrar dene.', 'Tente novamente.', '请重试。', 'कृपया पुनः प्रयास करें।', 'もう一度お試しください。', 'Попробуйте ещё раз.'],
    'هل أنت متأكد أنك تريد تسجيل الخروج؟\nيمكنك تسجيل الدخول مرة أخرى في أي وقت.': [
      'Are you sure you want to log out?\\nYou can log in again at any time.',
      '¿Seguro que quieres cerrar sesión?\\nPuedes volver a iniciar sesión cuando quieras.',
      'Voulez-vous vraiment vous déconnecter ?\\nVous pourrez vous reconnecter à tout moment.',
      'Möchtest du dich wirklich abmelden?\\nDu kannst dich jederzeit wieder anmelden.',
      'Çıkış yapmak istediğinden emin misin?\\nİstediğin zaman tekrar giriş yapabilirsin.',
      'Tem certeza de que deseja sair?\\nVocê pode entrar novamente a qualquer momento.',
      '确定要退出登录吗？\\n你可以随时重新登录。',
      'क्या आप लॉग आउट करना चाहते हैं?\\nआप कभी भी फिर से लॉग इन कर सकते हैं।',
      'ログアウトしてもよろしいですか？\\nいつでも再ログインできます。',
      'Вы действительно хотите выйти?\\nВы сможете войти снова в любое время.',
    ],
    'البقاء': ['Stay', 'Permanecer', 'Rester', 'Bleiben', 'Kal', 'Permanecer', '留下', 'रहें', '留まる', 'Остаться'],
    'تعذر تسجيل الخروج': ['Could not log out', 'No se pudo cerrar sesión', 'Impossible de se déconnecter', 'Abmeldung nicht möglich', 'Çıkış yapılamadı', 'Não foi possível sair', '无法退出登录', 'लॉग आउट नहीं हो सका', 'ログアウトできませんでした', 'Не удалось выйти'],
    'إدارة حسابك وتخصيص تجربتك': ['Manage your account and personalize your experience', 'Administra tu cuenta y personaliza tu experiencia', 'Gérez votre compte et personnalisez votre expérience', 'Verwalte dein Konto und passe dein Erlebnis an', 'Hesabını yönet ve deneyimini kişiselleştir', 'Gerencie sua conta e personalize sua experiência', '管理账户并个性化你的体验', 'अपना खाता प्रबंधित करें और अनुभव को अनुकूलित करें', 'アカウントを管理して体験をカスタマイズ', 'Управляйте аккаунтом и настройте свой интерфейс'],
    '✨  نسخة أفضل من نفسي كل يوم': ['✨ A better version of myself every day', '✨ Una mejor versión de mí cada día', '✨ Une meilleure version de moi chaque jour', '✨ Jeden Tag eine bessere Version von mir', '✨ Her gün kendimin daha iyi bir versiyonu', '✨ Uma versão melhor de mim a cada dia', '✨ 每天成为更好的自己', '✨ हर दिन खुद का बेहतर रूप', '✨ 毎日、より良い自分へ', '✨ С каждым днём я становлюсь лучше'],
    'تعديل الملف الشخصي': ['Edit profile', 'Editar perfil', 'Modifier le profil', 'Profil bearbeiten', 'Profili düzenle', 'Editar perfil', '编辑个人资料', 'प्रोफ़ाइल संपादित करें', 'プロフィールを編集', 'Редактировать профиль'],
    'تغيير صورة الحساب': ['Change profile picture', 'Cambiar foto de perfil', 'Changer la photo de profil', 'Profilbild ändern', 'Profil fotoğrafını değiştir', 'Alterar foto do perfil', '更换头像', 'प्रोफ़ाइल फ़ोटो बदलें', 'プロフィール画像を変更', 'Изменить фото профиля'],
    'معلوماتك الشخصية': ['Your personal information', 'Tu información personal', 'Vos informations personnelles', 'Deine persönlichen Informationen', 'Kişisel bilgilerin', 'Suas informações pessoais', '个人信息', 'आपकी व्यक्तिगत जानकारी', '個人情報', 'Личная информация'],
    'اكتب اسمك': ['Enter your name', 'Escribe tu nombre', 'Saisissez votre nom', 'Gib deinen Namen ein', 'Adını yaz', 'Digite seu nome', '输入你的姓名', 'अपना नाम लिखें', '名前を入力', 'Введите имя'],
    'جارٍ الحفظ...': ['Saving...', 'Guardando...', 'Enregistrement...', 'Wird gespeichert...', 'Kaydediliyor...', 'Salvando...', '正在保存…', 'सहेजा जा रहा है…', '保存中…', 'Сохранение…'],
    'حفظ التغييرات': ['Save changes', 'Guardar cambios', 'Enregistrer les modifications', 'Änderungen speichern', 'Değişiklikleri kaydet', 'Salvar alterações', '保存更改', 'बदलाव सहेजें', '変更を保存', 'Сохранить изменения'],
    'إجابات سريعة لأهم الأسئلة حول FLUMEA.': ['Quick answers to common questions about FLUMEA.', 'Respuestas rápidas a preguntas frecuentes sobre FLUMEA.', 'Réponses rapides aux questions fréquentes sur FLUMEA.', 'Kurze Antworten auf häufige Fragen zu FLUMEA.', 'FLUMEA hakkında sık sorulan sorulara hızlı yanıtlar.', 'Respostas rápidas às perguntas frequentes sobre FLUMEA.', '关于 FLUMEA 常见问题的快速解答。', 'FLUMEA के बारे में सामान्य प्रश्नों के त्वरित उत्तर।', 'FLUMEA に関するよくある質問への簡単な回答。', 'Краткие ответы на частые вопросы о FLUMEA.'],
    'كيف أعدل بيانات حسابي؟': ['How do I edit my account details?', '¿Cómo edito los datos de mi cuenta?', 'Comment modifier les informations de mon compte ?', 'Wie bearbeite ich meine Kontodaten?', 'Hesap bilgilerimi nasıl düzenlerim?', 'Como edito os dados da minha conta?', '如何修改账户信息？', 'मैं अपने खाते का विवरण कैसे बदलूँ?', 'アカウント情報を編集するには？', 'Как изменить данные аккаунта?'],
    'من صفحة الحساب اضغط على «تعديل الملف الشخصي» لتغيير اسمك أو صورة الحساب.': ['On the Account page, tap “Edit profile” to change your name or profile picture.', 'En la página Cuenta, pulsa «Editar perfil» para cambiar tu nombre o foto.', 'Dans la page Compte, appuyez sur « Modifier le profil » pour changer votre nom ou votre photo.', 'Tippe auf der Kontoseite auf „Profil bearbeiten“, um deinen Namen oder dein Profilbild zu ändern.', 'Hesap sayfasında adını veya profil fotoğrafını değiştirmek için “Profili düzenle” seçeneğine dokun.', 'Na página Conta, toque em “Editar perfil” para alterar seu nome ou foto.', '在账户页面点击“编辑个人资料”即可更改姓名或头像。', 'अपना नाम या प्रोफ़ाइल फ़ोटो बदलने के लिए खाता पृष्ठ पर “प्रोफ़ाइल संपादित करें” दबाएँ।', 'アカウント画面で「プロフィールを編集」をタップすると、名前や画像を変更できます。', 'На странице аккаунта нажмите «Редактировать профиль», чтобы изменить имя или фото.'],
    'كيف أتابع المهام والعادات؟': ['How do I track tasks and habits?', '¿Cómo hago seguimiento de tareas y hábitos?', 'Comment suivre mes tâches et mes habitudes ?', 'Wie verfolge ich Aufgaben und Gewohnheiten?', 'Görevlerimi ve alışkanlıklarımı nasıl takip ederim?', 'Como acompanho tarefas e hábitos?', '如何跟踪任务和习惯？', 'मैं कार्यों और आदतों को कैसे ट्रैक करूँ?', 'タスクや習慣を記録するには？', 'Как отслеживать задачи и привычки?'],
    'استخدم صفحة الخطة لإضافة مهامك وعاداتك اليومية، ثم تابع تقدمك من صفحة التقدم.': ['Use the Plan page to add daily tasks and habits, then track your progress on the Progress page.', 'Usa la página Plan para añadir tareas y hábitos diarios y sigue tu progreso en Progreso.', 'Utilisez la page Plan pour ajouter vos tâches et habitudes quotidiennes, puis suivez vos progrès dans Progression.', 'Füge auf der Plan-Seite tägliche Aufgaben und Gewohnheiten hinzu und verfolge deinen Fortschritt auf der Fortschrittsseite.', 'Günlük görev ve alışkanlıklarını Plan sayfasından ekle, ardından İlerleme sayfasından takip et.', 'Use a página Plano para adicionar tarefas e hábitos diários e acompanhe seu progresso na página Progresso.', '在计划页面添加每日任务和习惯，然后在进度页面查看进展。', 'योजना पृष्ठ पर दैनिक कार्य और आदतें जोड़ें, फिर प्रगति पृष्ठ पर देखें।', 'プラン画面で毎日のタスクや習慣を追加し、進捗画面で確認できます。', 'Добавляйте ежедневные задачи и привычки на странице плана, а затем отслеживайте прогресс.'],
    'كيف أسجل الطعام والسعرات؟': ['How do I log food and calories?', '¿Cómo registro alimentos y calorías?', 'Comment enregistrer les repas et les calories ?', 'Wie erfasse ich Essen und Kalorien?', 'Yiyecekleri ve kalorileri nasıl kaydederim?', 'Como registro alimentos e calorias?', '如何记录食物和卡路里？', 'मैं भोजन और कैलोरी कैसे दर्ज करूँ?', '食事とカロリーを記録するには？', 'Как записывать еду и калории?'],
    'يمكنك إضافة وجباتك من قسم الطعام وتسجيل السعرات ومتابعة ما تم اختياره ضمن هدفك اليومي.': ['Add meals in the Food section, record calories, and track them against your daily goal.', 'Añade comidas en la sección de Alimentos, registra calorías y compáralas con tu objetivo diario.', 'Ajoutez vos repas dans la section Alimentation, notez les calories et suivez votre objectif quotidien.', 'Füge Mahlzeiten im Bereich Ernährung hinzu, erfasse Kalorien und vergleiche sie mit deinem Tagesziel.', 'Yemek bölümünden öğün ekle, kalorileri kaydet ve günlük hedefini takip et.', 'Adicione refeições na seção Alimentação, registre calorias e acompanhe sua meta diária.', '在饮食部分添加餐食、记录卡路里，并对照每日目标查看。', 'भोजन अनुभाग में भोजन जोड़ें, कैलोरी दर्ज करें और दैनिक लक्ष्य से तुलना करें।', '食事セクションで食事を追加し、カロリーを記録して毎日の目標を確認できます。', 'Добавляйте приёмы пищи в разделе питания, записывайте калории и следите за дневной целью.'],
    'كيف أتحكم بالإشعارات؟': ['How do I manage notifications?', '¿Cómo administro las notificaciones?', 'Comment gérer les notifications ?', 'Wie verwalte ich Benachrichtigungen?', 'Bildirimleri nasıl yönetirim?', 'Como gerencio as notificações?', '如何管理通知？', 'मैं सूचनाएँ कैसे प्रबंधित करूँ?', '通知を管理するには？', 'Как управлять уведомлениями?'],
    'من صفحة الحساب ثم «الإشعارات» يمكنك تشغيل أو إيقاف أنواع التنبيهات التي تريدها.': ['Go to Account, then Notifications, to turn the alert types you want on or off.', 'Ve a Cuenta y luego a Notificaciones para activar o desactivar los avisos que quieras.', 'Dans Compte, ouvrez Notifications pour activer ou désactiver les alertes souhaitées.', 'Öffne unter Konto die Benachrichtigungen, um gewünschte Hinweise ein- oder auszuschalten.', 'Hesap > Bildirimler bölümünden istediğin uyarıları açıp kapatabilirsin.', 'Acesse Conta e depois Notificações para ativar ou desativar os alertas desejados.', '进入账户中的通知设置，即可开启或关闭所需提醒。', 'खाता > सूचनाएँ में जाकर अपनी पसंद के अलर्ट चालू या बंद करें।', 'アカウントの「通知」から、必要な通知をオン／オフにできます。', 'Откройте Аккаунт → Уведомления, чтобы включить или отключить нужные оповещения.'],
    'أين أجد إعدادات الخصوصية؟': ['Where can I find privacy settings?', '¿Dónde encuentro la configuración de privacidad?', 'Où trouver les paramètres de confidentialité ?', 'Wo finde ich die Datenschutzeinstellungen?', 'Gizlilik ayarlarını nerede bulabilirim?', 'Onde encontro as configurações de privacidade?', '在哪里可以找到隐私设置？', 'मुझे गोपनीयता सेटिंग कहाँ मिलेगी?', 'プライバシー設定はどこにありますか？', 'Где находятся настройки конфиденциальности?'],
    'من صفحة الحساب افتح «الخصوصية» للوصول إلى بيانات الحساب وحذف الحساب وسياسة الخصوصية.': ['Open Privacy on the Account page to access account data, account deletion, and the privacy policy.', 'Abre Privacidad en Cuenta para acceder a los datos, eliminar la cuenta y consultar la política.', 'Ouvrez Confidentialité dans Compte pour accéder aux données, supprimer le compte et consulter la politique.', 'Öffne Datenschutz unter Konto, um Kontodaten, Kontolöschung und Datenschutzhinweise aufzurufen.', 'Hesap sayfasındaki Gizlilik bölümünden hesap verilerine, hesap silmeye ve gizlilik politikasına ulaşabilirsin.', 'Abra Privacidade em Conta para acessar os dados, excluir a conta e consultar a política.', '在账户页面打开隐私设置，可查看账户数据、删除账户和隐私政策。', 'खाता पृष्ठ पर गोपनीयता खोलकर खाता डेटा, खाता हटाने और नीति तक पहुँचें।', 'アカウント画面の「プライバシー」から、データやアカウント削除、ポリシーを確認できます。', 'Откройте «Конфиденциальность» в аккаунте, чтобы просмотреть данные, удалить аккаунт и прочитать политику.'],
    'اكتب رسالتك أولاً.': ['Write your message first.', 'Escribe tu mensaje primero.', 'Rédigez d’abord votre message.', 'Schreibe zuerst deine Nachricht.', 'Önce mesajını yaz.', 'Escreva sua mensagem primeiro.', '请先输入消息。', 'पहले अपना संदेश लिखें।', '先にメッセージを入力してください。', 'Сначала напишите сообщение.'],
    'تم إرسال رسالتك بنجاح! شكرًا لتواصلك معنا. ❤️': ['Your message was sent successfully! Thank you for contacting us. ❤️', '¡Tu mensaje se envió correctamente! Gracias por contactarnos. ❤️', 'Votre message a été envoyé ! Merci de nous avoir contactés. ❤️', 'Deine Nachricht wurde gesendet! Danke für deine Nachricht. ❤️', 'Mesajın başarıyla gönderildi! Bizimle iletişime geçtiğin için teşekkürler. ❤️', 'Sua mensagem foi enviada! Obrigado por entrar em contato. ❤️', '消息发送成功！感谢你的联系。❤️', 'आपका संदेश सफलतापूर्वक भेजा गया! संपर्क करने के लिए धन्यवाद। ❤️', 'メッセージを送信しました。お問い合わせありがとうございます。❤️', 'Сообщение успешно отправлено! Спасибо за обращение. ❤️'],
    'نحن هنا لمساعدتك والإجابة عن استفساراتك.': ['We are here to help and answer your questions.', 'Estamos aquí para ayudarte y responder tus preguntas.', 'Nous sommes là pour vous aider et répondre à vos questions.', 'Wir helfen dir gerne und beantworten deine Fragen.', 'Yardım etmek ve sorularını yanıtlamak için buradayız.', 'Estamos aqui para ajudar e responder às suas dúvidas.', '我们随时为你提供帮助并解答疑问。', 'हम आपकी मदद करने और सवालों के जवाब देने के लिए यहाँ हैं।', 'ご質問への回答やサポートをいたします。', 'Мы готовы помочь и ответить на ваши вопросы.'],
    'أرسل لنا رسالتك': ['Send us your message', 'Envíanos tu mensaje', 'Envoyez-nous votre message', 'Sende uns deine Nachricht', 'Bize mesaj gönder', 'Envie sua mensagem', '给我们发送消息', 'हमें अपना संदेश भेजें', 'メッセージを送信', 'Отправьте нам сообщение'],
    'الموضوع': ['Subject', 'Asunto', 'Sujet', 'Betreff', 'Konu', 'Assunto', '主题', 'विषय', '件名', 'Тема'],
    'اكتب موضوع الرسالة': ['Enter the message subject', 'Escribe el asunto del mensaje', 'Saisissez le sujet du message', 'Gib den Betreff ein', 'Mesaj konusunu yaz', 'Digite o assunto da mensagem', '输入消息主题', 'संदेश का विषय लिखें', 'メッセージの件名を入力', 'Введите тему сообщения'],
    'الرسالة': ['Message', 'Mensaje', 'Message', 'Nachricht', 'Mesaj', 'Mensagem', '消息', 'संदेश', 'メッセージ', 'Сообщение'],
    'اكتب رسالتك هنا...': ['Write your message here...', 'Escribe tu mensaje aquí...', 'Écrivez votre message ici...', 'Schreibe deine Nachricht hier...', 'Mesajını buraya yaz...', 'Escreva sua mensagem aqui...', '在此输入消息…', 'अपना संदेश यहाँ लिखें...', 'ここにメッセージを入力...', 'Напишите сообщение здесь...'],
    'إرسال الرسالة': ['Send message', 'Enviar mensaje', 'Envoyer le message', 'Nachricht senden', 'Mesajı gönder', 'Enviar mensagem', '发送消息', 'संदेश भेजें', 'メッセージを送信', 'Отправить сообщение'],
    'خصوصيتك مهمة بالنسبة لنا، لذلك لا تكتب كلمات المرور أو أي بيانات حساسة داخل الرسالة.': ['Your privacy matters. Do not include passwords or sensitive information in your message.', 'Tu privacidad importa. No incluyas contraseñas ni datos sensibles en el mensaje.', 'Votre confidentialité est importante. N’incluez pas de mots de passe ni de données sensibles.', 'Deine Privatsphäre ist wichtig. Gib keine Passwörter oder sensiblen Daten in der Nachricht an.', 'Gizliliğin önemli. Mesajına parola veya hassas bilgi yazma.', 'Sua privacidade é importante. Não inclua senhas ou dados sensíveis na mensagem.', '你的隐私很重要，请勿在消息中填写密码或敏感信息。', 'आपकी गोपनीयता महत्वपूर्ण है。 संदेश में पासवर्ड या संवेदनशील जानकारी न लिखें。', 'プライバシー保護のため、パスワードや機密情報は記載しないでください。', 'Ваша конфиденциальность важна. Не указывайте пароли и конфиденциальные данные.'],
    'تم إيقاف جميع الإشعارات': ['All notifications have been turned off', 'Se han desactivado todas las notificaciones', 'Toutes les notifications ont été désactivées', 'Alle Benachrichtigungen wurden ausgeschaltet', 'Tüm bildirimler kapatıldı', 'Todas as notificações foram desativadas', '所有通知均已关闭', 'सभी सूचनाएँ बंद कर दी गई हैं', 'すべての通知をオフにしました', 'Все уведомления отключены'],
    'حدد وقت تذكير الوجبة': ['Set meal reminder time', 'Establece la hora del recordatorio de comida', 'Définir l’heure du rappel de repas', 'Zeit für die Mahlzeit-Erinnerung festlegen', 'Öğün hatırlatma saatini ayarla', 'Definir horário do lembrete de refeição', '设置用餐提醒时间', 'भोजन अनुस्मारक का समय निर्धारित करें', '食事リマインダーの時刻を設定', 'Установите время напоминания о еде'],
    'حفظ الوقت': ['Save time', 'Guardar hora', 'Enregistrer l’heure', 'Zeit speichern', 'Saati kaydet', 'Salvar horário', '保存时间', 'समय सहेजें', '時刻を保存', 'Сохранить время'],
    'يمكنك إضافة 10 أوقات للوجبة الخفيفة كحد أقصى': ['You can add up to 10 snack reminder times', 'Puedes añadir hasta 10 recordatorios para snacks', 'Vous pouvez ajouter jusqu’à 10 rappels de collation', 'Du kannst bis zu 10 Snack-Erinnerungen hinzufügen', 'En fazla 10 atıştırmalık hatırlatması ekleyebilirsin', 'Você pode adicionar até 10 horários para lanches', '最多可添加 10 个零食提醒时间', 'आप अधिकतम 10 स्नैक रिमाइंडर समय जोड़ सकते हैं', '間食のリマインダー時刻は最大10件まで追加できます', 'Можно добавить не более 10 напоминаний о перекусе'],
    'أضف وقت الوجبة الخفيفة': ['Add snack time', 'Añadir hora del snack', 'Ajouter l’heure de la collation', 'Snack-Zeit hinzufügen', 'Atıştırmalık saati ekle', 'Adicionar horário do lanche', '添加零食时间', 'स्नैक का समय जोड़ें', '間食の時刻を追加', 'Добавить время перекуса'],
    'إضافة الوقت': ['Add time', 'Añadir hora', 'Ajouter l’heure', 'Zeit hinzufügen', 'Saat ekle', 'Adicionar horário', '添加时间', 'समय जोड़ें', '時刻を追加', 'Добавить время'],
    'هذا الوقت مضاف بالفعل': ['This time has already been added', 'Esta hora ya está añadida', 'Cette heure a déjà été ajoutée', 'Diese Zeit wurde bereits hinzugefügt', 'Bu saat zaten eklendi', 'Este horário já foi adicionado', '此时间已添加', 'यह समय पहले ही जोड़ा जा चुका है', 'この時刻はすでに追加されています', 'Это время уже добавлено'],
    'تحديد الوقت': ['Set time', 'Establecer hora', 'Définir l’heure', 'Zeit festlegen', 'Saat belirle', 'Definir horário', '设置时间', 'समय निर्धारित करें', '時刻を設定', 'Установить время'],
    'تعديل الوقت': ['Edit time', 'Editar hora', 'Modifier l’heure', 'Zeit bearbeiten', 'Saati düzenle', 'Editar horário', '编辑时间', 'समय संपादित करें', '時刻を編集', 'Изменить время'],
    'لم يحدد': ['Not set', 'Sin definir', 'Non défini', 'Nicht festgelegt', 'Belirlenmedi', 'Não definido', '未设置', 'सेट नहीं है', '未設定', 'Не задано'],
    'العادات': ['Habits', 'Hábitos', 'Habitudes', 'Gewohnheiten', 'Alışkanlıklar', 'Hábitos', '习惯', 'आदतें', '習慣', 'Привычки'],
    'تابع عاداتك اليومية وحافظ على تقدمك.': ['Track your daily habits and keep making progress.', 'Sigue tus hábitos diarios y mantén tu progreso.', 'Suivez vos habitudes quotidiennes et continuez à progresser.', 'Verfolge deine täglichen Gewohnheiten und bleib dran.', 'Günlük alışkanlıklarını takip et ve ilerlemeyi sürdür.', 'Acompanhe seus hábitos diários e continue avançando.', '跟踪每日习惯，持续进步。', 'अपनी दैनिक आदतों पर नज़र रखें और आगे बढ़ते रहें।', '毎日の習慣を記録して、成長を続けましょう。', 'Следите за ежедневными привычками и продолжайте двигаться вперёд.'],
    'المهام': ['Tasks', 'Tareas', 'Tâches', 'Aufgaben', 'Görevler', 'Tarefas', '任务', 'कार्य', 'タスク', 'Задачи'],
    'تذكيرات تساعدك على إكمال خطتك.': ['Reminders that help you complete your plan.', 'Recordatorios que te ayudan a completar tu plan.', 'Des rappels pour vous aider à terminer votre plan.', 'Erinnerungen, die dir helfen, deinen Plan abzuschließen.', 'Planını tamamlamana yardımcı olan hatırlatmalar.', 'Lembretes que ajudam você a concluir seu plano.', '帮助你完成计划的提醒。', 'योजना पूरी करने में मदद करने वाले रिमाइंडर।', '計画の達成を助けるリマインダー。', 'Напоминания, помогающие выполнить план.'],
    'إنجاز جديد': ['New achievement', 'Nuevo logro', 'Nouvelle réussite', 'Neuer Erfolg', 'Yeni başarı', 'Nova conquista', '新成就', 'नई उपलब्धि', '新しい達成', 'Новое достижение'],
    'احتفل بتقدمك عندما تحقق إنجازًا.': ['Celebrate your progress when you achieve a goal.', 'Celebra tu progreso cuando logres algo.', 'Célébrez vos progrès lorsque vous atteignez un objectif.', 'Feiere deinen Fortschritt, wenn du etwas erreichst.', 'Bir hedefe ulaştığında ilerlemeni kutla.', 'Comemore seu progresso ao alcançar uma conquista.', '达成成就时，庆祝自己的进步。', 'उपलब्धि हासिल करने पर अपनी प्रगति का जश्न मनाएँ।', '目標を達成したら、自分の成長を祝いましょう。', 'Отмечайте свой прогресс при достижении целей.'],
    'تذكيرات الطعام': ['Meal reminders', 'Recordatorios de comidas', 'Rappels de repas', 'Mahlzeiten-Erinnerungen', 'Öğün hatırlatmaları', 'Lembretes de refeições', '用餐提醒', 'भोजन रिमाइंडर', '食事リマインダー', 'Напоминания о еде'],
    'حدد أوقات وجباتك لتتكرر يومياً تلقائياً.': ['Set meal times to repeat automatically every day.', 'Configura las horas de comida para que se repitan cada día.', 'Définissez les heures des repas pour les répéter automatiquement chaque jour.', 'Lege Essenszeiten fest, die sich täglich automatisch wiederholen.', 'Öğün saatlerini her gün otomatik tekrarlanacak şekilde ayarla.', 'Defina horários de refeições para repetir automaticamente todos os dias.', '设置每天自动重复的用餐时间。', 'भोजन का समय निर्धारित करें ताकि वे हर दिन अपने आप दोहराएँ।', '毎日自動で繰り返す食事時刻を設定します。', 'Установите время приёмов пищи для ежедневного повтора.'],
    'الوجبة الخفيفة': ['Snack', 'Merienda', 'Collation', 'Snack', 'Atıştırmalık', 'Lanche', '零食', 'स्नैक', '間食', 'Перекус'],
    'تذكير': ['Reminder', 'Recordatorio', 'Rappel', 'Erinnerung', 'Hatırlatma', 'Lembrete', '提醒', 'रिमाइंडर', 'リマインダー', 'Напоминание'],
    'حذف الوقت': ['Delete time', 'Eliminar hora', 'Supprimer l’heure', 'Zeit löschen', 'Saati sil', 'Excluir horário', '删除时间', 'समय हटाएँ', '時刻を削除', 'Удалить время'],
    'إضافة وقت للوجبة الخفيفة': ['Add snack time', 'Añadir hora del snack', 'Ajouter l’heure de la collation', 'Snack-Zeit hinzufügen', 'Atıştırmalık saati ekle', 'Adicionar horário do lanche', '添加零食时间', 'स्नैक का समय जोड़ें', '間食の時刻を追加', 'Добавить время перекуса'],
    'حان وقت شرب الماء': ['Time to drink water', 'Hora de beber agua', 'C’est l’heure de boire de l’eau', 'Zeit, Wasser zu trinken', 'Su içme zamanı', 'Hora de beber água', '该喝水了', 'पानी पीने का समय', '水を飲む時間です', 'Пора выпить воды'],
    'أضف أوقاتاً متعددة للتذكير يومياً.': ['Add multiple reminder times each day.', 'Añade varios horarios de recordatorio al día.', 'Ajoutez plusieurs heures de rappel chaque jour.', 'Füge mehrere Erinnerungszeiten pro Tag hinzu.', 'Her gün için birden fazla hatırlatma saati ekle.', 'Adicione vários horários de lembrete por dia.', '每天可添加多个提醒时间。', 'हर दिन कई रिमाइंडर समय जोड़ें।', '毎日複数のリマインダー時刻を追加できます。', 'Добавьте несколько напоминаний на каждый день.'],
    'وقت التذكير': ['Reminder time', 'Hora del recordatorio', 'Heure du rappel', 'Erinnerungszeit', 'Hatırlatma saati', 'Horário do lembrete', '提醒时间', 'रिमाइंडर समय', 'リマインダー時刻', 'Время напоминания'],
    'إضافة وقت تذكير': ['Add reminder time', 'Añadir hora de recordatorio', 'Ajouter une heure de rappel', 'Erinnerungszeit hinzufügen', 'Hatırlatma saati ekle', 'Adicionar horário de lembrete', '添加提醒时间', 'रिमाइंडर समय जोड़ें', 'リマインダー時刻を追加', 'Добавить время напоминания'],
    'إلغاء الكل': ['Cancel all', 'Cancelar todo', 'Tout annuler', 'Alle abbrechen', 'Tümünü iptal et', 'Cancelar tudo', '全部取消', 'सभी रद्द करें', 'すべてキャンセル', 'Отменить всё'],
    'تم': ['Done', 'Hecho', 'Terminé', 'Fertig', 'Tamam', 'Concluído', '完成', 'हो गया', '完了', 'Готово'],
    'الإفطار': ['Breakfast', 'Desayuno', 'Petit-déjeuner', 'Frühstück', 'Kahvaltı', 'Café da manhã', '早餐', 'नाश्ता', '朝食', 'Завтрак'],
    'الغداء': ['Lunch', 'Almuerzo', 'Déjeuner', 'Mittagessen', 'Öğle yemeği', 'Almoço', '午餐', 'दोपहर का भोजन', '昼食', 'Обед'],
    'العشاء': ['Dinner', 'Cena', 'Dîner', 'Abendessen', 'Akşam yemeği', 'Jantar', '晚餐', 'रात का खाना', '夕食', 'Ужин'],
    'حفظ': ['Save', 'Guardar', 'Enregistrer', 'Speichern', 'Kaydet', 'Salvar', '保存', 'सहेजें', '保存', 'Сохранить'],
    'أضف وقت تذكير شرب الماء': ['Add a water reminder time', 'Añadir hora para recordar beber agua', 'Ajouter une heure de rappel pour boire de l’eau', 'Erinnerungszeit zum Wassertrinken hinzufügen', 'Su içme hatırlatma saati ekle', 'Adicionar horário para lembrar de beber água', '添加喝水提醒时间', 'पानी पीने का रिमाइंडर समय जोड़ें', '水分補給のリマインダー時刻を追加', 'Добавить время напоминания о воде'],
    'عدّل وقت التذكير': ['Edit reminder time', 'Editar hora del recordatorio', 'Modifier l’heure du rappel', 'Erinnerungszeit bearbeiten', 'Hatırlatma saatini düzenle', 'Editar horário do lembrete', '编辑提醒时间', 'रिमाइंडर समय बदलें', 'リマインダー時刻を編集', 'Изменить время напоминания'],
    'يمكنك إضافة 20 وقت تذكير كحد أقصى': ['You can add up to 20 reminder times', 'Puedes añadir hasta 20 recordatorios', 'Vous pouvez ajouter jusqu’à 20 heures de rappel', 'Du kannst bis zu 20 Erinnerungszeiten hinzufügen', 'En fazla 20 hatırlatma saati ekleyebilirsin', 'Você pode adicionar até 20 horários de lembrete', '最多可添加 20 个提醒时间', 'आप अधिकतम 20 रिमाइंडर समय जोड़ सकते हैं', 'リマインダー時刻は最大20件まで追加できます', 'Можно добавить не более 20 напоминаний'],
    'احتفظ بوقت واحد على الأقل للتذكير': ['Keep at least one reminder time', 'Conserva al menos una hora de recordatorio', 'Conservez au moins une heure de rappel', 'Lass mindestens eine Erinnerungszeit bestehen', 'En az bir hatırlatma saati bırak', 'Mantenha pelo menos um horário de lembrete', '至少保留一个提醒时间', 'कम से कम एक रिमाइंडर समय रखें', '少なくとも1つのリマインダー時刻を残してください', 'Оставьте хотя бы одно время напоминания'],
    'تعذر اختيار الصورة.': ['Could not select image.', 'No se pudo seleccionar la imagen.', 'Impossible de sélectionner l’image.', 'Bild konnte nicht ausgewählt werden.', 'Görsel seçilemedi.', 'Não foi possível selecionar a imagem.', '无法选择图片。', 'छवि नहीं चुनी जा सकी।', '画像を選択できませんでした。', 'Не удалось выбрать изображение.'],
    'تعذر حفظ الصورة، حاول مرة أخرى.': ['Could not save image. Please try again.', 'No se pudo guardar la imagen. Inténtalo de nuevo.', 'Impossible d’enregistrer l’image. Réessayez.', 'Bild konnte nicht gespeichert werden. Bitte erneut versuchen.', 'Görsel kaydedilemedi. Lütfen tekrar dene.', 'Não foi possível salvar a imagem. Tente novamente.', '无法保存图片，请重试。', 'छवि सहेजी नहीं जा सकी। कृपया पुनः प्रयास करें।', '画像を保存できませんでした。もう一度お試しください。', 'Не удалось сохранить изображение. Попробуйте ещё раз.'],
    'اكتب اسمك أولاً.': ['Enter your name first.', 'Escribe tu nombre primero.', 'Saisissez d’abord votre nom.', 'Gib zuerst deinen Namen ein.', 'Önce adını yaz.', 'Digite seu nome primeiro.', '请先输入姓名。', 'पहले अपना नाम लिखें।', '先に名前を入力してください。', 'Сначала введите имя.'],
    'تعذر حفظ الملف الشخصي، حاول مرة أخرى.': ['Could not save profile. Please try again.', 'No se pudo guardar el perfil. Inténtalo de nuevo.', 'Impossible d’enregistrer le profil. Réessayez.', 'Profil konnte nicht gespeichert werden. Bitte erneut versuchen.', 'Profil kaydedilemedi. Lütfen tekrar dene.', 'Não foi possível salvar o perfil. Tente novamente.', '无法保存个人资料，请重试。', 'प्रोफ़ाइल सहेजी नहीं जा सकी। कृपया पुनः प्रयास करें।', 'プロフィールを保存できませんでした。もう一度お試しください。', 'Не удалось сохранить профиль. Попробуйте ещё раз.'],
    'صورتك، هويتك في FLUMEA': ['Your photo, your identity in FLUMEA', 'Tu foto, tu identidad en FLUMEA', 'Votre photo, votre identité dans FLUMEA', 'Dein Foto, deine Identität in FLUMEA', 'Fotoğrafın, FLUMEA kimliğin', 'Sua foto, sua identidade no FLUMEA', '你的照片，你在 FLUMEA 的身份', 'आपकी फ़ोटो, FLUMEA में आपकी पहचान', 'あなたの写真、FLUMEAでのあなたらしさ', 'Ваше фото — ваша личность в FLUMEA'],
    'اضغط على الصورة لتغييرها': ['Tap the photo to change it', 'Pulsa la foto para cambiarla', 'Appuyez sur la photo pour la modifier', 'Tippe auf das Foto, um es zu ändern', 'Değiştirmek için fotoğrafa dokun', 'Toque na foto para alterá-la', '点击照片即可更换', 'बदलने के लिए फ़ोटो पर टैप करें', '写真をタップして変更', 'Нажмите на фото, чтобы изменить его'],
  };
  final locale = FlumeaLocalizations.of(context).locale;
  if (locale.languageCode == 'ar') return source;
  final values = extra[source];
  if (values != null) {
    final index = FlumeaLanguageController.languages.indexWhere((item) => item.code == locale.languageCode);
    if (index > 0 && index <= values.length) return values[index - 1];
  }
  return FlumeaLocalizations.of(context).text(source);
}

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String _t(String key) => _accountLocalizedText(context, key);

  static const Color navy = Color(0xFF102A4C);
  static const Color blue = Color(0xFF1976D2);
  static const Color lightBlue = Color(0xFFEAF3FF);

  final SupabaseClient _supabase = Supabase.instance.client;
  final ImagePicker _imagePicker = ImagePicker();

  String _fullName = 'صديقي';
  String? _avatarUrl;
  bool _loading = true;
  bool _uploadingAvatar = false;

  bool _habitNotifications = true;
  bool _taskNotifications = true;
  bool _achievementNotifications = true;
  bool _waterNotifications = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreferences();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    // Show the last known profile immediately; refresh it from Supabase below.
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedName = prefs.getString('flumea_profile_name_${user.id}');
      final cachedAvatar = prefs.getString('flumea_profile_avatar_${user.id}');
      if (mounted && ((cachedName?.isNotEmpty ?? false) || (cachedAvatar?.isNotEmpty ?? false))) {
        setState(() {
          if (cachedName != null && cachedName.isNotEmpty) _fullName = cachedName;
          if (cachedAvatar != null && cachedAvatar.isNotEmpty) _avatarUrl = cachedAvatar;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('FLUMEA account profile cache read error: $e');
    }

    try {
      final data = await _supabase
          .from('profiles')
          .select('full_name, avatar_url')
          .eq('id', user.id)
          .maybeSingle();

      final metadata = user.userMetadata;
      final metadataName = (metadata?['full_name'] ??
              metadata?['name'] ??
              metadata?['display_name'])
          ?.toString()
          .trim();
      final metadataAvatar = (metadata?['avatar_url'] ?? metadata?['picture'])
          ?.toString()
          .trim();
      final emailName = user.email?.split('@').first.trim();

      final storedName = data?['full_name']?.toString().trim() ?? '';
      final storedAvatar = data?['avatar_url']?.toString().trim() ?? '';

      // استخدم بيانات الحساب الحقيقية عند عدم وجود ملف شخصي،
      // أو عند وجود الاسم الافتراضي القديم الذي كان يظهر ثابتاً.
      final resolvedName = storedName.isNotEmpty && storedName != 'حسين'
          ? storedName
          : ((metadataName != null && metadataName.isNotEmpty)
              ? metadataName
              : ((emailName != null && emailName.isNotEmpty)
                  ? emailName
                  : 'صديقي'));
      final resolvedAvatar = storedAvatar.isNotEmpty
          ? storedAvatar
          : ((metadataAvatar != null && metadataAvatar.isNotEmpty)
              ? metadataAvatar
              : null);

      // احفظ القيم الحقيقية في profiles عند الحاجة حتى تستخدمها
      // الصفحة الرئيسية وصفحة الحساب معاً.
      final updates = <String, dynamic>{
        'id': user.id,
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (storedName.isEmpty || storedName == 'حسين') {
        updates['full_name'] = resolvedName;
      }
      if (storedAvatar.isEmpty && resolvedAvatar != null) {
        updates['avatar_url'] = resolvedAvatar;
      }
      // Persist the profile cache before rendering; the optional profile
      // repair must never delay the visible account screen.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('flumea_profile_name_${user.id}', resolvedName);
      if (resolvedAvatar != null && resolvedAvatar.isNotEmpty) {
        await prefs.setString('flumea_profile_avatar_${user.id}', resolvedAvatar);
      }

      if (!mounted) return;
      setState(() {
        _fullName = resolvedName;
        _avatarUrl = resolvedAvatar;
        _loading = false;
      });

      if (updates.length > 2) {
        unawaited(_supabase.from('profiles').upsert(updates).then<void>(
          (_) {},
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('FLUMEA profile repair error: $error');
          },
        ));
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickAvatar() async {
    if (_uploadingAvatar) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9E0E7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  _accountLocalizedText(context, 'اختيار صورة الحساب'),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: lightBlue,
                    child: Icon(Icons.photo_library, color: blue),
                  ),
                  title: Text(_t('اختيار من المعرض')),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: lightBlue,
                    child: Icon(Icons.camera_alt, color: navy),
                  ),
                  title: Text(_t('التقاط صورة بالكاميرا')),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return;

    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (picked == null) return;

      await _uploadAvatar(picked);
    } catch (e) {
      if (!mounted) return;
      _showFlumeaNotification(
        title: _t('تعذر اختيار الصورة'),
        message: _t('حدث خطأ أثناء اختيار الصورة.'),
        icon: Icons.error_outline_rounded,
        accent: const Color(0xFFE53935),
      );
    }
  }

  Future<void> _uploadAvatar(XFile picked) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _uploadingAvatar = true);

    try {
      final extension = _extensionFor(picked.path);
      final contentType = _contentTypeFor(extension);
      final path = '${user.id}/avatar.$extension';

      final oldUrl = _avatarUrl;
      if (oldUrl != null && oldUrl.isNotEmpty) {
        final oldPath = _storagePathFromPublicUrl(oldUrl);
        if (oldPath != null && oldPath != path) {
          await _supabase.storage.from('avatars').remove([oldPath]);
        }
      }

      await _supabase.storage.from('avatars').upload(
            path,
            File(picked.path),
            fileOptions: FileOptions(
              upsert: true,
              contentType: contentType,
            ),
          );

      final publicUrl = _supabase.storage.from('avatars').getPublicUrl(path);
      final cacheBustedUrl = '$publicUrl?v=${DateTime.now().millisecondsSinceEpoch}';

      await _supabase.from('profiles').upsert({
        'id': user.id,
        'avatar_url': cacheBustedUrl,
        'updated_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      setState(() {
        _avatarUrl = cacheBustedUrl;
        _uploadingAvatar = false;
      });

    } on StorageException catch (e) {
      if (!mounted) return;
      setState(() => _uploadingAvatar = false);
      _showFlumeaNotification(
        title: _t('تعذر رفع الصورة'),
        message: e.message,
        icon: Icons.error_outline_rounded,
        accent: const Color(0xFFE53935),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _uploadingAvatar = false);
      _showFlumeaNotification(
        title: _t('تعذر حفظ صورة الحساب'),
        message: _t('حاول مرة أخرى.'),
        icon: Icons.error_outline_rounded,
        accent: const Color(0xFFE53935),
      );
    }
  }

  String _extensionFor(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'png';
    if (lower.endsWith('.webp')) return 'webp';
    if (lower.endsWith('.heic')) return 'heic';
    return 'jpg';
  }

  String _contentTypeFor(String extension) {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      default:
        return 'image/jpeg';
    }
  }

  String? _storagePathFromPublicUrl(String url) {
    final marker = '/storage/v1/object/public/avatars/';
    final index = url.indexOf(marker);
    if (index == -1) return null;
    final pathWithQuery = url.substring(index + marker.length);
    return pathWithQuery.split('?').first;
  }

  Future<void> _editProfile() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => FlumeaEditProfileScreen(
          initialName: _fullName,
          initialAvatarUrl: _avatarUrl,
        ),
      ),
    );

    if (!mounted || result == null || result.trim().isEmpty) return;
    await _loadProfile();

  }

  Future<void> _loadNotificationPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    // سياسة الإشعارات الجديدة: نُبقي فقط التنبيهات المهمة افتراضيًا.
    // المهام والإنجازات مهمة، بينما العادات وشرب الماء اختياريان.
    if (prefs.getInt('flumea_notification_policy_version') != 2) {
      await prefs.setBool('flumea_notify_habits', false);
      await prefs.setBool('flumea_notify_tasks', true);
      await prefs.setBool('flumea_notify_achievements', true);
      await prefs.setBool('flumea_notify_water', false);
      await prefs.setInt('flumea_notification_policy_version', 2);
    }

    if (!mounted) return;

    setState(() {
      _habitNotifications = prefs.getBool('flumea_notify_habits') ?? false;
      _taskNotifications = prefs.getBool('flumea_notify_tasks') ?? true;
      _achievementNotifications =
          prefs.getBool('flumea_notify_achievements') ?? true;
      _waterNotifications = prefs.getBool('flumea_notify_water') ?? false;
    });
  }

  Future<void> _setNotificationPreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _showFlumeaNotification({
    required String title,
    required String message,
    required IconData icon,
    required Color accent,
  }) async {
    // هذه رسائل داخل التطبيق وليست إشعارات خارجية.
    // نعرضها داخل FLUMEA حتى لا يتحول كل خطأ بسيط إلى إشعار مزعج للمستخدم.
    if (!mounted) return;
    FlumeaNotificationService.showTopMessage(
      context,
      message,
      success: false,
    );
  }

  Future<void> _showNotifications() async {
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const NotificationsScreen(),
      ),
    );
    await _loadNotificationPreferences();
  }

  Widget _notificationItem({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
    required bool enabled,
    required Color primary,
    required Color secondary,
    required ValueChanged<bool> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background =
        isDark ? const Color(0xFF151A20) : const Color(0xFFF7F9FC);
    final border =
        isDark ? const Color(0xFF2A3540) : const Color(0xFFE4EBF2);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 10, 13, 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: border),
      ),
      child: Row(
        // LTR هنا حتى يبقى زر التشغيل في أقصى اليسار دائماً.
        textDirection: TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Switch.adaptive(
            value: enabled,
            onChanged: onChanged,
            activeTrackColor: const Color(0xFF20C997),
            activeThumbColor: Colors.white,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              // RTL: الأيقونة أقصى اليمين، والنص مباشرة إلى يسارها.
              textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: MediaQuery.sizeOf(context).width < 600 ? 23 * 0.90 : 23,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: Text(
                          title,
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: primary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      SizedBox(
                        width: double.infinity,
                        child: Text(
                          message,
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: secondary,
                            fontSize: 11.2,
                            height: 1.35,
                          ),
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
    );
  }

  Future<void> _showAppearance() async {
    final currentMode = FlumeaThemeController.mode.value;

    final selectedMode = await showDialog<ThemeMode>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        final surface = Theme.of(dialogContext).colorScheme.surface;
        final primary = Theme.of(dialogContext).colorScheme.onSurface;
        final secondary = isDark
            ? const Color(0xFFB8C2CC)
            : const Color(0xFF8290A2);
        final border = isDark
            ? const Color(0xFF2A3540)
            : const Color(0xFFE4EBF2);

        Widget option({
          required ThemeMode mode,
          required IconData icon,
          required String title,
          required String subtitle,
        }) {
          final selected = currentMode == mode;
          final accent = mode == ThemeMode.dark
              ? const Color(0xFF6EA8FF)
              : const Color(0xFFF2A93B);

          return InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.of(dialogContext).pop(mode),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: selected
                    ? (isDark
                        ? const Color(0xFF1B2B3D)
                        : const Color(0xFFEAF3FF))
                    : surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? accent : border,
                  width: selected ? 1.6 : 1,
                ),
              ),
              child: Row(
                textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: accent, size: 24.3),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: primary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: secondary,
                            fontSize: 11.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: selected ? accent : secondary,
                  ),
                ],
              ),
            ),
          );
        }

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 30,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: secondary.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1B2B3D)
                            : lightBlue,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.palette_outlined,
                        color: blue,
                        size: MediaQuery.sizeOf(context).width < 600 ? 27 * 0.90 : 27,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _t('appearance'),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: primary,
                              fontSize: 19.8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _t('اختر الشكل الذي يناسب تجربتك في FLUMEA'),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: secondary,
                              fontSize: 11.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                option(
                  mode: ThemeMode.light,
                  icon: Icons.light_mode_rounded,
                  title: _t('light'),
                  subtitle: _t('ألوان واضحة ومشرقة'),
                ),
                const SizedBox(height: 10),
                option(
                  mode: ThemeMode.dark,
                  icon: Icons.dark_mode_rounded,
                  title: _t('dark'),
                  subtitle: _t('مظهر هادئ ومريح للعين'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selectedMode == null || selectedMode == currentMode) return;

    await FlumeaThemeController.setMode(selectedMode);
  }

  Future<void> _signOut() async {
    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        final surface = Theme.of(dialogContext).colorScheme.surface;
        final primary = Theme.of(dialogContext).colorScheme.onSurface;
        final secondary =
            isDark ? const Color(0xFFB8C2CC) : const Color(0xFF718096);

        return Directionality(
          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
          child: AlertDialog(
            backgroundColor: surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            contentPadding: const EdgeInsets.fromLTRB(24, 22, 24, 10),
            titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            title: Column(
              children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE7E7),
                    borderRadius: BorderRadius.circular(21),
                  ),
                  child: Icon(
                    Icons.logout_rounded,
                    color: Color(0xFFD93B3B),
                    size: MediaQuery.sizeOf(context).width < 600 ? 32 * 0.90 : 32,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _t('logout'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: primary,
                    fontSize: 20.7,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            content: Text(
              _t('هل أنت متأكد أنك تريد تسجيل الخروج؟\nيمكنك تسجيل الدخول مرة أخرى في أي وقت.'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: secondary,
                fontSize: 13.1,
                height: 1.6,
              ),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: blue,
                        side: BorderSide(
                          color: isDark
                              ? const Color(0xFF3B4B5B)
                              : const Color(0xFFD9E4EF),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _t('البقاء'),
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD93B3B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _t('logout'),
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _supabase.auth.signOut();

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;
      _showFlumeaNotification(
        title: _t('تعذر تسجيل الخروج'),
        message: _t('حاول مرة أخرى.'),
        icon: Icons.error_outline_rounded,
        accent: const Color(0xFFE53935),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(
              MediaQuery.sizeOf(context).width < 600 ? 0.90 : 1.0,
            ),
          ),
          // The bottom navigation already handles the device bottom inset.
          // Avoid applying the same inset to the scrollable account body.
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                SizedBox(
                  height: 74,
                  child: Row(
                    textDirection: FlumeaLanguageController.isRtl ? TextDirection.ltr : TextDirection.rtl,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FLUMEA',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: MediaQuery.sizeOf(context).width < 600 ? 15 : 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4.0,
                          color: isDark ? Colors.white : navy,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: FlumeaLanguageController.isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: Text(
                                _t('account'),
                                textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
                                style: TextStyle(
                                  fontSize: MediaQuery.sizeOf(context).width < 600 ? 22 : 26,
                                  height: 1.05,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? const Color(0xFFF2F6FA)
                                      : navy,
                                ),
                              ),
                            ),
                            SizedBox(height: 5),
                            SizedBox(
                              width: double.infinity,
                              child: Text(
                                _t('إدارة حسابك وتخصيص تجربتك'),
                                textAlign: FlumeaLanguageController.isRtl ? TextAlign.right : TextAlign.left,
                                style: TextStyle(
                                  fontSize: 14.4,
                                  color: isDark
                                      ? const Color(0xFFB8C2CC)
                                      : const Color(0xFF7B8798),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // بطاقة الملف الشخصي
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                  constraints: const BoxConstraints(minHeight: 174),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: isDark
                          ? const [
                              Color(0xFF17212B),
                              Color(0xFF1B2733),
                            ]
                          : const [
                              Color(0xFFF2FBFA),
                              Color(0xFFF8FBFF),
                            ],
                    ),
                    border: Border.all(
                      color: Color(0xFFE4EBF2),
                    ),
                  ),
                  child: Row(
                    textDirection: TextDirection.ltr,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: _pickAvatar,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 92,
                              height: 92,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFE3F5F1),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: _avatarUrl != null && _avatarUrl!.isNotEmpty
                                  ? Image.network(
                                      _avatarUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => Icon(
                                        Icons.person,
                                        size: MediaQuery.sizeOf(context).width < 600 ? 58 * 0.90 : 58,
                                        color: navy,
                                      ),
                                    )
                                  : Icon(
                                      Icons.person,
                                      size: MediaQuery.sizeOf(context).width < 600 ? 58 * 0.90 : 58,
                                      color: navy,
                                    ),
                            ),
                            Positioned(
                              bottom: -2,
                              left: -4,
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: navy,
                                ),
                                child: _uploadingAvatar
                                    ? const Padding(
                                        padding: EdgeInsets.all(8),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                        ),
                                      )
                                    : Icon(
                                        Icons.camera_alt,
                                        size: MediaQuery.sizeOf(context).width < 600 ? 18 * 0.90 : 18,
                                        color: Colors.white,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: Text(
                                _loading ? '...' : _fullName,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 22.5,
                                  height: 1.15,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : navy,
                                ),
                              ),
                            ),
                            const SizedBox(height: 7),
                            SizedBox(
                              width: double.infinity,
                              child: Text(
                                _t('✨  نسخة أفضل من نفسي كل يوم'),
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 12.6,
                                  color: Color(0xFF718096),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Align(
                              alignment: Alignment.centerRight,
                              child: OutlinedButton.icon(
                                onPressed: _editProfile,
                                icon: Icon(
                                  Icons.edit,
                                  size: MediaQuery.sizeOf(context).width < 600 ? 19 * 0.90 : 19,
                                  color: blue,
                                ),
                                label: Text(
                                  _t('تعديل الملف الشخصي'),
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                    color: blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color(0xFFE4EBF2),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                _sectionCard(
                  title: _t('settings'),
                  icon: Icons.settings,
                  children: [
                    ValueListenableBuilder<Locale>(
                      valueListenable: FlumeaLanguageController.locale,
                      builder: (context, locale, _) {
                        final language = FlumeaLanguageController.selected;
                        return _settingRow(
                          icon: Icons.language,
                          title: _t('language'),
                          subtitle: language.nativeName,
                          color: blue,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const LanguageScreen(),
                              ),
                            );
                          },
                        );
                      },
                    ),
                    ValueListenableBuilder<ThemeMode>(
                      valueListenable: FlumeaThemeController.mode,
                      builder: (context, mode, _) {
                        return _settingRow(
                          icon: Icons.dark_mode,
                          title: _t('appearance'),
                          subtitle: mode == ThemeMode.dark ? _t('dark') : _t('light'),
                          color: blue,
                          onTap: _showAppearance,
                        );
                      },
                    ),
                    _settingRow(
                      icon: Icons.notifications_none_rounded,
                      title: _t('notifications'),
                      subtitle: _t('notifications_subtitle'),
                      color: blue,
                      onTap: _showNotifications,
                    ),
                    _settingRow(
                      icon: Icons.lock,
                      title: _t('privacy'),
                      subtitle: _t('privacy_subtitle'),
                      color: navy,
                      last: true,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PrivacyScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                _sectionCard(
                  title: _t('الدعم والمساعدة'),
                  icon: Icons.help_outline,
                  children: [
                    _settingRow(
                      icon: Icons.headset_mic,
                      title: _t('مركز المساعدة'),
                      subtitle: _t('الأسئلة الشائعة'),
                      color: blue,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const FlumeaHelpCenterScreen(),
                          ),
                        );
                      },
                    ),
                    _settingRow(
                      icon: Icons.mail_outline,
                      title: _t('تواصل معنا'),
                      subtitle: _t('نحن هنا لمساعدتك'),
                      color: navy,
                      last: true,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const FlumeaContactScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const Spacer(),
                const SizedBox(height: 12),

                Container(
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE7E7),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: const Color(0xFFFFD2D2),
                    ),
                  ),
                  child: TextButton.icon(
                    onPressed: _signOut,
                    icon: const Icon(
                      Icons.logout,
                      color: Color(0xFFD93B3B),
                    ),
                    label: Text(
                      _t('logout'),
                      style: TextStyle(
                        color: Color(0xFFD93B3B),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
        ),
        bottomNavigationBar: FlumeaBottomNavigation(
          selectedIndex: 3,
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE5EBF1),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
            child: Row(
              textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
              children: [
                Icon(
                  icon,
                  color: navy,
                  size: MediaQuery.sizeOf(context).width < 600 ? 28 * 0.90 : 28,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 19.8,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _settingRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    bool last = false,
    bool iconOnLeft = false,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.onSurface;
    final secondary = isDark ? const Color(0xFFB8C2CC) : const Color(0xFF8290A2);
    final divider = isDark ? const Color(0xFF2A3540) : const Color(0xFFE9EEF3);
    final iconBackground = isDark ? const Color(0xFF223247) : lightBlue;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          border: last
              ? null
              : Border(
                  bottom: BorderSide(
                    color: divider,
                  ),
                ),
        ),
        child: Row(
          textDirection: TextDirection.ltr,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: iconOnLeft
              ? [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: MediaQuery.sizeOf(context).width < 600 ? 27 * 0.90 : 27,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    Icons.chevron_left,
                    color: Color(0xFF718096),
                    size: MediaQuery.sizeOf(context).width < 600 ? 27 * 0.90 : 27,
                  ),
                  const Spacer(),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            title,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 15.3,
                              fontWeight: FontWeight.bold,
                              color: primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            subtitle,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 11.7,
                              color: secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ]
              : [
                  Icon(
                    Icons.chevron_left,
                    color: Color(0xFF718096),
                    size: MediaQuery.sizeOf(context).width < 600 ? 27 * 0.90 : 27,
                  ),
                  const Spacer(),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            title,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 15.3,
                              fontWeight: FontWeight.bold,
                              color: primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            subtitle,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 11.7,
                              color: secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: MediaQuery.sizeOf(context).width < 600 ? 27 * 0.90 : 27,
                    ),
                  ),
                ],
        ),
      ),
    );
  }
}


class FlumeaEditProfileScreen extends StatefulWidget {
  const FlumeaEditProfileScreen({
    super.key,
    required this.initialName,
    required this.initialAvatarUrl,
  });

  final String initialName;
  final String? initialAvatarUrl;

  @override
  State<FlumeaEditProfileScreen> createState() =>
      _FlumeaEditProfileScreenState();
}

class _FlumeaEditProfileScreenState extends State<FlumeaEditProfileScreen> {
  String _t(String key) => _accountLocalizedText(context, key);

  static const Color navy = Color(0xFF102A4C);
  static const Color blue = Color(0xFF1976D2);

  final SupabaseClient _supabase = Supabase.instance.client;
  final ImagePicker _picker = ImagePicker();
  late final TextEditingController _nameController;

  String? _avatarUrl;
  bool _saving = false;
  bool _uploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _avatarUrl = widget.initialAvatarUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    if (_uploadingAvatar) return;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        final primary = Theme.of(sheetContext).colorScheme.onSurface;
        return Directionality(
          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _t('تغيير صورة الحساب'),
                    style: TextStyle(
                      color: primary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFEAF3FF),
                      child: Icon(Icons.photo_library_rounded, color: blue),
                    ),
                    title: Text(_t('اختيار من المعرض')),
                    onTap: () =>
                        Navigator.pop(sheetContext, ImageSource.gallery),
                  ),
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFEAF3FF),
                      child: Icon(Icons.camera_alt_rounded, color: navy),
                    ),
                    title: Text(_t('التقاط صورة بالكاميرا')),
                    onTap: () =>
                        Navigator.pop(sheetContext, ImageSource.camera),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (source == null) return;

    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );
      if (picked == null) return;
      await _uploadAvatar(picked);
    } catch (_) {
      if (!mounted) return;
      _showMessage(_t('تعذر اختيار الصورة.'));
    }
  }

  Future<void> _uploadAvatar(XFile picked) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _uploadingAvatar = true);

    try {
      final extension = _extensionFor(picked.path);
      final contentType = _contentTypeFor(extension);
      final path = '${user.id}/avatar.$extension';

      await _supabase.storage.from('avatars').upload(
        path,
        File(picked.path),
        fileOptions: FileOptions(
          upsert: true,
          contentType: contentType,
        ),
      );

      final publicUrl = _supabase.storage.from('avatars').getPublicUrl(path);
      final cacheBustedUrl =
          '$publicUrl?v=${DateTime.now().millisecondsSinceEpoch}';

      await _supabase.from('profiles').upsert({
        'id': user.id,
        'avatar_url': cacheBustedUrl,
        'updated_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;
      setState(() {
        _avatarUrl = cacheBustedUrl;
        _uploadingAvatar = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _uploadingAvatar = false);
      _showMessage(_t('تعذر حفظ الصورة، حاول مرة أخرى.'));
    }
  }

  String _extensionFor(String path) {
    final dot = path.lastIndexOf('.');
    if (dot == -1) return 'jpg';
    final ext = path.substring(dot + 1).toLowerCase();
    return ['jpg', 'jpeg', 'png', 'webp', 'heic'].contains(ext)
        ? (ext == 'jpeg' ? 'jpg' : ext)
        : 'jpg';
  }

  String _contentTypeFor(String extension) {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      default:
        return 'image/jpeg';
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showMessage(_t('اكتب اسمك أولاً.'));
      return;
    }

    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _saving = true);

    try {
      await _supabase.from('profiles').upsert({
        'id': user.id,
        'full_name': name,
        'avatar_url': _avatarUrl,
        'updated_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;
      Navigator.of(context).pop(name);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage(_t('تعذر حفظ الملف الشخصي، حاول مرة أخرى.'));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.right,
          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.onSurface;
    final secondary =
        isDark ? const Color(0xFFB8C2CC) : const Color(0xFF8290A2);
    final surface = Theme.of(context).colorScheme.surface;
    final border =
        isDark ? const Color(0xFF2A3540) : const Color(0xFFE4EBF2);

    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          surfaceTintColor: Colors.transparent,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF182433)
                    : const Color(0xFFEAF3FF),
                shape: BoxShape.circle,
                border: Border.all(color: border),
              ),
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_forward_rounded),
                color: primary,
                tooltip: _t('back'),
              ),
            ),
          ),
          title: Text(
            _t('تعديل الملف الشخصي'),
            style: TextStyle(
              color: primary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: isDark
                        ? const [Color(0xFF17212B), Color(0xFF1B2733)]
                        : const [Color(0xFFEFFBF8), Color(0xFFF4F8FF)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: border),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickAvatar,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 124,
                            height: 124,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDark
                                  ? const Color(0xFF243140)
                                  : const Color(0xFFE3F5F1),
                              border: Border.all(
                                color: isDark
                                    ? const Color(0xFF3A4B5F)
                                    : Colors.white,
                                width: 5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x18000000),
                                  blurRadius: 18,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: _avatarUrl != null && _avatarUrl!.isNotEmpty
                                ? Image.network(
                                    _avatarUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Icon(
                                      Icons.person_rounded,
                                      size: MediaQuery.sizeOf(context).width < 600 ? 68 * 0.90 : 68,
                                      color: isDark ? Colors.white70 : navy,
                                    ),
                                  )
                                : Icon(
                                    Icons.person_rounded,
                                    size: MediaQuery.sizeOf(context).width < 600 ? 68 * 0.90 : 68,
                                    color: isDark ? Colors.white70 : navy,
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            left: -2,
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                color: navy,
                                shape: BoxShape.circle,
                              ),
                              child: _uploadingAvatar
                                  ? const Padding(
                                      padding: EdgeInsets.all(10),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    )
                                  : Icon(
                                      Icons.camera_alt_rounded,
                                      color: Colors.white,
                                      size: MediaQuery.sizeOf(context).width < 600 ? 21 * 0.90 : 21,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _t('صورتك، هويتك في FLUMEA'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: primary,
                        fontSize: 17.1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _t('اضغط على الصورة لتغييرها'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: secondary, fontSize: 12.2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _t('معلوماتك الشخصية'),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: primary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _nameController,
                      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                      textAlign: TextAlign.right,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: _t('name'),
                        hintText: _t('اكتب اسمك'),
                        prefixIcon: const Icon(
                          Icons.person_outline_rounded,
                          color: blue,
                        ),
                        filled: true,
                        fillColor:
                            isDark ? const Color(0xFF151A20) : const Color(0xFFF7F9FC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide(color: border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide(color: border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(color: blue, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 21,
                          height: 21,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(
                    _saving ? _t('جارٍ الحفظ...') : _t('حفظ التغييرات'),
                    style: const TextStyle(
                      fontSize: 14.4,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: blue.withValues(alpha: 0.55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class FlumeaHelpCenterScreen extends StatelessWidget {
  const FlumeaHelpCenterScreen({super.key});

  String _t(BuildContext context, String key) =>
      _accountLocalizedText(context, key);

  static const Color navy = Color(0xFF102A4C);
  static const Color blue = Color(0xFF1976D2);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.onSurface;
    final secondary =
        isDark ? const Color(0xFFB8C2CC) : const Color(0xFF8290A2);

    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Text(
                      'FLUMEA',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF182433)
                            : const Color(0xFFEAF3FF),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF314155)
                              : const Color(0xFFDCE7F2),
                        ),
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        color: primary,
                        tooltip: FlumeaLocalizations.of(context).text('back'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              _t(context, 'مركز المساعدة'),
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: primary,
                                fontSize: 27,
                                height: 1.05,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              _t(context, 'إجابات سريعة لأهم الأسئلة حول FLUMEA.'),
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: secondary,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF3FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.headset_mic_rounded,
                        color: blue,
                        size: MediaQuery.sizeOf(context).width < 600 ? 35 * 0.90 : 35,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _faqCard(
                  context,
                  icon: Icons.person_outline_rounded,
                  color: const Color(0xFF1976D2),
                  question: _t(context, 'كيف أعدل بيانات حسابي؟'),
                  answer:
                      _t(context, 'من صفحة الحساب اضغط على «تعديل الملف الشخصي» لتغيير اسمك أو صورة الحساب.'),
                  primary: primary,
                  secondary: secondary,
                ),
                _faqCard(
                  context,
                  icon: Icons.check_circle_outline_rounded,
                  color: const Color(0xFF20C997),
                  question: _t(context, 'كيف أتابع المهام والعادات؟'),
                  answer:
                      _t(context, 'استخدم صفحة الخطة لإضافة مهامك وعاداتك اليومية، ثم تابع تقدمك من صفحة التقدم.'),
                  primary: primary,
                  secondary: secondary,
                ),
                _faqCard(
                  context,
                  icon: Icons.restaurant_outlined,
                  color: const Color(0xFFE6A62C),
                  question: _t(context, 'كيف أسجل الطعام والسعرات؟'),
                  answer:
                      _t(context, 'يمكنك إضافة وجباتك من قسم الطعام وتسجيل السعرات ومتابعة ما تم اختياره ضمن هدفك اليومي.'),
                  primary: primary,
                  secondary: secondary,
                ),
                _faqCard(
                  context,
                  icon: Icons.notifications_none_rounded,
                  color: const Color(0xFF42A5F5),
                  question: _t(context, 'كيف أتحكم بالإشعارات؟'),
                  answer:
                      _t(context, 'من صفحة الحساب ثم «الإشعارات» يمكنك تشغيل أو إيقاف أنواع التنبيهات التي تريدها.'),
                  primary: primary,
                  secondary: secondary,
                ),
                _faqCard(
                  context,
                  icon: Icons.lock_outline_rounded,
                  color: navy,
                  question: _t(context, 'أين أجد إعدادات الخصوصية؟'),
                  answer:
                      _t(context, 'من صفحة الحساب افتح «الخصوصية» للوصول إلى بيانات الحساب وحذف الحساب وسياسة الخصوصية.'),
                  primary: primary,
                  secondary: secondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _faqCard(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String question,
    required String answer,
    required Color primary,
    required Color secondary,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE4EBF2),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color, size: 22.5),
          ),
          title: Text(
            question,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: primary,
              fontSize: 14.4,
              fontWeight: FontWeight.w800,
            ),
          ),
          children: [
            SizedBox(
              width: double.infinity,
              child: Text(
                answer,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: secondary,
                  fontSize: 12.6,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FlumeaContactScreen extends StatefulWidget {
  const FlumeaContactScreen({super.key});

  @override
  State<FlumeaContactScreen> createState() => _FlumeaContactScreenState();
}

class _FlumeaContactScreenState extends State<FlumeaContactScreen> {
  String _t(String key) => _accountLocalizedText(context, key);

  static const Color blue = Color(0xFF1976D2);

  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      _showContactSnackBar(
        _t('اكتب رسالتك أولاً.'),
        icon: Icons.edit_note_rounded,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    _messageController.clear();
    _subjectController.clear();

    _showContactSnackBar(
      _t('تم إرسال رسالتك بنجاح! شكرًا لتواصلك معنا. ❤️'),
      icon: Icons.check_circle_rounded,
    );
  }

  void _showContactSnackBar(String message, {required IconData icon}) {
    final overlay = Overlay.of(context);
    late final OverlayEntry entry;

    entry = OverlayEntry(
      builder: (overlayContext) {
        final top = MediaQuery.of(overlayContext).padding.top + 12;

        return Positioned(
          top: top,
          left: 18,
          right: 18,
          child: Material(
            color: Colors.transparent,
            child: SafeArea(
              bottom: false,
              child: Container(
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF102A4C),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 18,
                      offset: Offset(0, 7),
                    ),
                  ],
                ),
                child: Directionality(
                  textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          icon,
                          color: const Color(0xFF55D6B2),
                          size: MediaQuery.sizeOf(context).width < 600 ? 22 * 0.90 : 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          message,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.1,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);

    Future<void>.delayed(const Duration(seconds: 3), () {
      if (entry.mounted) {
        entry.remove();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.onSurface;
    final secondary =
        isDark ? const Color(0xFFB8C2CC) : const Color(0xFF8290A2);
    final fieldFill = isDark ? const Color(0xFF151A20) : const Color(0xFFF7F9FC);
    final border = isDark ? const Color(0xFF2A3540) : const Color(0xFFE4EBF2);

    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Text(
                      'FLUMEA',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF182433)
                            : const Color(0xFFEAF3FF),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF314155)
                              : const Color(0xFFDCE7F2),
                        ),
                      ),
                      child: IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        color: primary,
                        tooltip: _t('back'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              _t('تواصل معنا'),
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: primary,
                                fontSize: 27,
                                height: 1.05,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              _t('نحن هنا لمساعدتك والإجابة عن استفساراتك.'),
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: secondary,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF3FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.mail_outline_rounded,
                        color: blue,
                        size: MediaQuery.sizeOf(context).width < 600 ? 35 * 0.90 : 35,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _t('أرسل لنا رسالتك'),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: primary,
                          fontSize: 18.9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _subjectController,
                        textAlign: TextAlign.right,
                        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                        decoration: InputDecoration(
                          labelText: _t('الموضوع'),
                          hintText: _t('اكتب موضوع الرسالة'),
                          filled: true,
                          fillColor: fieldFill,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: border),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _messageController,
                        minLines: 6,
                        maxLines: 8,
                        textAlign: TextAlign.right,
                        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                        decoration: InputDecoration(
                          labelText: _t('الرسالة'),
                          hintText: _t('اكتب رسالتك هنا...'),
                          alignLabelWithHint: true,
                          filled: true,
                          fillColor: fieldFill,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: border),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 54,
                        child: FilledButton.icon(
                          onPressed: _sendMessage,
                          icon: const Icon(Icons.send_rounded),
                          label: Text(
                            _t('إرسال الرسالة'),
                            style: TextStyle(
                              fontSize: 14.4,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(17),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF17212B)
                        : const Color(0xFFEFFBF8),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF2A3540)
                          : const Color(0xFFD7F1EA),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.support_agent_rounded,
                        color: Color(0xFF20B995),
                        size: MediaQuery.sizeOf(context).width < 600 ? 32 * 0.90 : 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _t('خصوصيتك مهمة بالنسبة لنا، لذلك لا تكتب كلمات المرور أو أي بيانات حساسة داخل الرسالة.'),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: primary,
                            fontSize: 12.2,
                            height: 1.5,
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


class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _t(String key) => _accountLocalizedText(context, key);

  static const Color _blue = Color(0xFF1976D2);
  static const Color _mint = Color(0xFF20C997);

  bool _habits = false;
  bool _tasks = true;
  bool _achievements = true;
  bool _water = false;
  bool _food = false;
  bool _loading = true;
  TimeOfDay? _breakfastTime;
  TimeOfDay? _lunchTime;
  TimeOfDay? _dinnerTime;
  List<TimeOfDay> _snackTimes = <TimeOfDay>[];
  TimeOfDay _waterTime = const TimeOfDay(hour: 9, minute: 0);
  List<TimeOfDay> _waterTimes = <TimeOfDay>[const TimeOfDay(hour: 9, minute: 0)];

  @override
  void initState() {
    super.initState();
    _load();
  }

  TimeOfDay? _parseStoredTime(String? value) {
    if (value == null) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _storeTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _habits = prefs.getBool('flumea_notify_habits') ?? false;
      _tasks = prefs.getBool('flumea_notify_tasks') ?? true;
      _achievements = prefs.getBool('flumea_notify_achievements') ?? true;
      _water = prefs.getBool('flumea_notify_water') ?? false;
      _food = prefs.getBool('flumea_notify_food') ?? false;
      _breakfastTime = _parseStoredTime(prefs.getString('flumea_food_breakfast_time'));
      _lunchTime = _parseStoredTime(prefs.getString('flumea_food_lunch_time'));
      _dinnerTime = _parseStoredTime(prefs.getString('flumea_food_dinner_time'));
      _snackTimes = (prefs.getStringList('flumea_food_snack_times') ?? <String>[])
          .map(_parseStoredTime).whereType<TimeOfDay>().take(10).toList();
      _waterTime = TimeOfDay(
        hour: prefs.getInt('flumea_water_hour') ?? 9,
        minute: prefs.getInt('flumea_water_minute') ?? 0,
      );
      final savedTimes = prefs.getStringList('flumea_water_times') ?? <String>[];
      _waterTimes = savedTimes.map((value) {
        final parts = value.split(':');
        if (parts.length != 2) return _waterTime;
        return TimeOfDay(
          hour: int.tryParse(parts[0]) ?? _waterTime.hour,
          minute: int.tryParse(parts[1]) ?? _waterTime.minute,
        );
      }).toList();
      if (_waterTimes.isEmpty) _waterTimes = <TimeOfDay>[_waterTime];
      _loading = false;
    });
  }

  Future<void> _setOption(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('flumea_notifications_master_enabled', true);
    await prefs.setBool(key, value);
    if (key == 'flumea_notify_habits') {
      if (value) {
        await FlumeaNotificationService.instance.syncHabitReminders(
          hasHabits: true,
          allHabitsCompleted: false,
        );
      } else {
        await FlumeaNotificationService.instance.syncHabitReminders(
          hasHabits: false,
          allHabitsCompleted: false,
        );
      }
    }
    if (key == 'flumea_notify_water') {
      if (value) {
        await FlumeaNotificationService.instance.syncWaterReminders(_waterTimes);
      } else {
        await FlumeaNotificationService.instance.cancelWaterReminder();
      }
    }
    if (key == 'flumea_notify_food') {
      if (value) {
        await _syncFoodReminders();
      } else {
        await FlumeaNotificationService.instance.cancelFoodReminders();
      }
    }
  }

  Future<void> _cancelAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('flumea_notifications_master_enabled', false);
    await prefs.setBool('flumea_notify_habits', false);
    await prefs.setBool('flumea_notify_tasks', false);
    await prefs.setBool('flumea_notify_achievements', false);
    await prefs.setBool('flumea_notify_water', false);
    await prefs.setBool('flumea_notify_food', false);
    await FlumeaNotificationService.instance.cancelAllNotifications();
    if (!mounted) return;
    setState(() {
      _habits = false;
      _tasks = false;
      _achievements = false;
      _water = false;
      _food = false;
    });
    FlumeaNotificationService.showTopMessage(
      context,
      _t('تم إيقاف جميع الإشعارات'),
      success: true,
    );
  }

  Future<void> _syncFoodReminders() async {
    await FlumeaNotificationService.instance.syncFoodReminders(
      breakfast: _breakfastTime,
      lunch: _lunchTime,
      dinner: _dinnerTime,
      snacks: _snackTimes,
    );
  }

  Future<void> _saveFoodTimes() async {
    final prefs = await SharedPreferences.getInstance();
    Future<void> saveOne(String key, TimeOfDay? time) async {
      if (time == null) {
        await prefs.remove(key);
      } else {
        await prefs.setString(key, _storeTime(time));
      }
    }
    await saveOne('flumea_food_breakfast_time', _breakfastTime);
    await saveOne('flumea_food_lunch_time', _lunchTime);
    await saveOne('flumea_food_dinner_time', _dinnerTime);
    await prefs.setStringList(
      'flumea_food_snack_times',
      _snackTimes.map(_storeTime).toList(),
    );
    if (_food) await _syncFoodReminders();
  }

  Future<void> _chooseFoodTime(String meal, {int? snackIndex}) async {
    final current = snackIndex != null
        ? _snackTimes[snackIndex]
        : meal == 'breakfast'
            ? _breakfastTime
            : meal == 'lunch'
                ? _lunchTime
                : _dinnerTime;
    final selected = await showFlumeaTimePicker(
      context,
      initialTime: current ?? const TimeOfDay(hour: 8, minute: 0),
      title: _t('حدد وقت تذكير الوجبة'),
      cancelText: _t('cancel'),
      confirmText: _t('حفظ الوقت'),
    );
    if (selected == null || !mounted) return;

    setState(() {
      if (snackIndex != null) {
        _snackTimes[snackIndex] = selected;
      } else if (meal == 'breakfast') {
        _breakfastTime = selected;
      } else if (meal == 'lunch') {
        _lunchTime = selected;
      } else {
        _dinnerTime = selected;
      }
      _snackTimes.sort((a, b) =>
          (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
    });
    await _saveFoodTimes();
  }

  Future<void> _addSnackTime() async {
    if (_snackTimes.length >= 10) {
      FlumeaNotificationService.showTopMessage(
        context, _t('يمكنك إضافة 10 أوقات للوجبة الخفيفة كحد أقصى'));
      return;
    }
    final selected = await showFlumeaTimePicker(
      context,
      initialTime: const TimeOfDay(hour: 16, minute: 0),
      title: _t('أضف وقت الوجبة الخفيفة'),
      cancelText: _t('cancel'),
      confirmText: _t('إضافة الوقت'),
    );
    if (selected == null || !mounted) return;
    if (_snackTimes.any((t) => t.hour == selected.hour && t.minute == selected.minute)) {
      FlumeaNotificationService.showTopMessage(context, _t('هذا الوقت مضاف بالفعل'));
      return;
    }
    setState(() => _snackTimes.add(selected));
    _snackTimes.sort((a, b) =>
        (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
    await _saveFoodTimes();
  }

  Future<void> _removeSnackTime(int index) async {
    setState(() => _snackTimes.removeAt(index));
    await _saveFoodTimes();
  }

  Widget _foodMealTimeRow(
    String title, String key, TimeOfDay? time,
    Color primary, Color secondary, bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF202A35) : const Color(0xFFF3F7FC),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
        children: [
          IconButton(
            tooltip: time == null ? _t('تحديد الوقت') : _t('تعديل الوقت'),
            onPressed: () => _chooseFoodTime(key),
            icon: Icon(time == null ? Icons.add_alarm_rounded : Icons.edit_outlined, color: _blue, size: 20),
          ),
          const Spacer(),
          Text(title, style: TextStyle(color: primary, fontSize: 12.5, fontWeight: FontWeight.w700)),
          const SizedBox(width: 10),
          Text(time?.format(context) ?? _t('لم يحدد'), style: TextStyle(color: time == null ? secondary : _blue, fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(width: 4),
          const Icon(Icons.schedule_rounded, color: _blue, size: 19),
        ],
      ),
    );
  }

  Future<void> _chooseWaterTime({int? index}) async {
    final initial = index != null && index < _waterTimes.length
        ? _waterTimes[index]
        : _waterTime;
    final selected = await showFlumeaTimePicker(
      context,
      initialTime: initial,
      title: index == null ? _t('أضف وقت تذكير شرب الماء') : _t('عدّل وقت التذكير'),
      cancelText: _t('cancel'),
      confirmText: _t('حفظ الوقت'),
    );
    if (selected == null || !mounted) return;

    final updated = List<TimeOfDay>.from(_waterTimes);
    if (index == null) {
      if (updated.any((t) => t.hour == selected.hour && t.minute == selected.minute)) {
        FlumeaNotificationService.showTopMessage(context, _t('هذا الوقت مضاف بالفعل'));
        return;
      }
      if (updated.length >= 20) {
        FlumeaNotificationService.showTopMessage(context, _t('يمكنك إضافة 20 وقت تذكير كحد أقصى'));
        return;
      }
      updated.add(selected);
    } else {
      updated[index] = selected;
    }
    updated.sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
    setState(() {
      _waterTimes = updated;
      _waterTime = updated.first;
    });
    final prefs = await SharedPreferences.getInstance();
    final savedTimes = updated.map((t) {
      final hour = t.hour.toString().padLeft(2, '0');
      final minute = t.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }).toList();
    await prefs.setStringList('flumea_water_times', savedTimes);
    await prefs.setInt('flumea_water_hour', _waterTime.hour);
    await prefs.setInt('flumea_water_minute', _waterTime.minute);
    if (_water) {
      await FlumeaNotificationService.instance.syncWaterReminders(_waterTimes);
    }
  }

  Future<void> _removeWaterTime(int index) async {
    if (_waterTimes.length <= 1) {
      FlumeaNotificationService.showTopMessage(context, _t('احتفظ بوقت واحد على الأقل للتذكير'));
      return;
    }
    final updated = List<TimeOfDay>.from(_waterTimes)..removeAt(index);
    setState(() {
      _waterTimes = updated;
      _waterTime = updated.first;
    });
    final prefs = await SharedPreferences.getInstance();
    final savedTimes = updated.map((t) {
      final hour = t.hour.toString().padLeft(2, '0');
      final minute = t.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }).toList();
    await prefs.setStringList('flumea_water_times', savedTimes);
    if (_water) {
      await FlumeaNotificationService.instance.syncWaterReminders(_waterTimes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final primary = scheme.onSurface;
    final secondary = isDark ? const Color(0xFFB8C2CC) : const Color(0xFF8290A2);
    final card = scheme.surface;
    final border = isDark ? const Color(0xFF2A3540) : const Color(0xFFE4EBF2);

    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          Row(
                            textDirection: TextDirection.ltr,
                            children: [
                              Text(
                                'FLUMEA',
                                style: TextStyle(
                                  color: isDark ? const Color(0xFF8AB4F8) : const Color(0xFF102A4C),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 4,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: () => Navigator.of(context).pop(),
                                tooltip: _t('back'),
                                icon: Icon(Icons.arrow_forward_rounded, color: primary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            textDirection: TextDirection.ltr,
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: _blue.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(17),
                                ),
                                child: const Icon(Icons.notifications_active_outlined, color: _blue, size: 27),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: Text(_t('notifications'), textAlign: TextAlign.right, style: TextStyle(color: primary, fontSize: 25, fontWeight: FontWeight.w800))),
                                    const SizedBox(height: 4),
                                    SizedBox(width: double.infinity, child: Text(_t('اختر التنبيهات التي تساعدك دون إزعاج.'), textAlign: TextAlign.right, style: TextStyle(color: secondary, fontSize: 13, height: 1.4))),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _notificationCard(
                            icon: Icons.check_circle_outline_rounded,
                            color: _mint,
                            title: _t('العادات'),
                            subtitle: _t('تابع عاداتك اليومية وحافظ على تقدمك.'),
                            value: _habits,
                            onChanged: (v) async { setState(() => _habits = v); await _setOption('flumea_notify_habits', v); },
                            card: card, border: border, primary: primary, secondary: secondary,
                          ),
                          const SizedBox(height: 12),
                          _notificationCard(
                            icon: Icons.flag_outlined,
                            color: _blue,
                            title: _t('المهام'),
                            subtitle: _t('تذكيرات تساعدك على إكمال خطتك.'),
                            value: _tasks,
                            onChanged: (v) async { setState(() => _tasks = v); await _setOption('flumea_notify_tasks', v); },
                            card: card, border: border, primary: primary, secondary: secondary,
                          ),
                          const SizedBox(height: 12),
                          _notificationCard(
                            icon: Icons.emoji_events_outlined,
                            color: const Color(0xFFFFA726),
                            title: _t('إنجاز جديد'),
                            subtitle: _t('احتفل بتقدمك عندما تحقق إنجازًا.'),
                            value: _achievements,
                            onChanged: (v) async { setState(() => _achievements = v); await _setOption('flumea_notify_achievements', v); },
                            card: card, border: border, primary: primary, secondary: secondary,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(20), border: Border.all(color: border)),
                            child: Column(
                              children: [
                                Row(
                                  textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                                  children: [
                                    Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFE6A62C).withValues(alpha: 0.14), shape: BoxShape.circle), child: const Icon(Icons.restaurant_menu_rounded, color: Color(0xFFE6A62C))),
                                    const SizedBox(width: 10),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                      Text(_t('تذكيرات الطعام'), textAlign: TextAlign.right, style: TextStyle(color: primary, fontSize: 14, fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 3),
                                      Text(_t('حدد أوقات وجباتك لتتكرر يومياً تلقائياً.'), textAlign: TextAlign.right, style: TextStyle(color: secondary, fontSize: 11.5)),
                                    ])),
                                    Switch.adaptive(value: _food, activeTrackColor: _mint, onChanged: (v) async { setState(() => _food = v); await _setOption('flumea_notify_food', v); }),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                _foodMealTimeRow(_t('الإفطار'), 'breakfast', _breakfastTime, primary, secondary, isDark),
                                _foodMealTimeRow(_t('الغداء'), 'lunch', _lunchTime, primary, secondary, isDark),
                                _foodMealTimeRow(_t('العشاء'), 'dinner', _dinnerTime, primary, secondary, isDark),
                                const SizedBox(height: 12),
                                Row(children: [
                                  const Icon(Icons.restaurant_rounded, color: Color(0xFFE6A62C), size: 21),
                                  const SizedBox(width: 7),
                                  Expanded(child: Text(_t('الوجبة الخفيفة'), textAlign: TextAlign.right, style: TextStyle(color: primary, fontSize: 13, fontWeight: FontWeight.w800))),
                                  Text('${_snackTimes.length}/10', style: TextStyle(color: secondary, fontSize: 11)),
                                ]),
                                ..._snackTimes.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final time = entry.value;
                                  return Container(
                                    margin: const EdgeInsets.only(top: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(color: isDark ? const Color(0xFF202A35) : const Color(0xFFF3F7FC), borderRadius: BorderRadius.circular(13)),
                                    child: Row(children: [
                                      IconButton(tooltip: _t('حذف الوقت'), onPressed: () => _removeSnackTime(index), icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE45B5B), size: 20)),
                                      IconButton(tooltip: _t('تعديل الوقت'), onPressed: () => _chooseFoodTime('snack', snackIndex: index), icon: const Icon(Icons.edit_outlined, color: _blue, size: 19)),
                                      const Spacer(),
                                      Text('${_t('تذكير')} ${index + 1}', style: TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.w700)),
                                      const SizedBox(width: 10),
                                      Text(time.format(context), style: const TextStyle(color: _blue, fontSize: 13, fontWeight: FontWeight.w800)),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.schedule_rounded, color: _blue, size: 19),
                                    ]),
                                  );
                                }),
                                const SizedBox(height: 8),
                                SizedBox(width: double.infinity, child: OutlinedButton.icon(
                                  onPressed: _addSnackTime,
                                  icon: const Icon(Icons.add_rounded),
                                  label: Text(_t('إضافة وقت للوجبة الخفيفة')),
                                  style: OutlinedButton.styleFrom(foregroundColor: _blue, side: BorderSide(color: _blue.withValues(alpha: 0.35)), padding: const EdgeInsets.symmetric(vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                                )),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(20), border: Border.all(color: border)),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFF42A5F5).withValues(alpha: 0.13), shape: BoxShape.circle), child: const Icon(Icons.water_drop_outlined, color: Color(0xFF42A5F5))),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Directionality(
                                        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _t('حان وقت شرب الماء'),
                                              textAlign: TextAlign.right,
                                              style: TextStyle(
                                                color: primary,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              _t('أضف أوقاتاً متعددة للتذكير يومياً.'),
                                              textAlign: TextAlign.right,
                                              style: TextStyle(
                                                color: secondary,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Switch.adaptive(value: _water, activeTrackColor: _mint, onChanged: (v) async { setState(() => _water = v); await _setOption('flumea_notify_water', v); }),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ..._waterTimes.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final time = entry.value;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(color: isDark ? const Color(0xFF202A35) : const Color(0xFFEAF3FF), borderRadius: BorderRadius.circular(14)),
                                      child: Row(children: [
                                        IconButton(tooltip: _t('حذف الوقت'), onPressed: () => _removeWaterTime(index), icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE45B5B), size: 20)),
                                        IconButton(tooltip: _t('تعديل الوقت'), onPressed: () => _chooseWaterTime(index: index), icon: const Icon(Icons.edit_outlined, color: _blue, size: 19)),
                                        const Spacer(),
                                        Text('${_t('وقت التذكير')} ${index + 1}', style: TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.w700)),
                                        const SizedBox(width: 10),
                                        Text(time.format(context), style: const TextStyle(color: _blue, fontSize: 14, fontWeight: FontWeight.w800)),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.schedule_rounded, color: _blue, size: 20),
                                      ]),
                                    ),
                                  );
                                }),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () => _chooseWaterTime(),
                                    icon: const Icon(Icons.add_rounded),
                                    label: Text(_t('إضافة وقت تذكير')),
                                    style: OutlinedButton.styleFrom(foregroundColor: _blue, side: BorderSide(color: _blue.withValues(alpha: 0.35)), padding: const EdgeInsets.symmetric(vertical: 11), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _cancelAll,
                              icon: const Icon(Icons.notifications_off_outlined),
                              label: Text(_t('إلغاء الكل')),
                              style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFE45B5B), side: const BorderSide(color: Color(0xFFE8B9B9)), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: FilledButton.styleFrom(backgroundColor: isDark ? const Color(0xFF223247) : const Color(0xFFEAF3FF), foregroundColor: _blue, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                              child: Text(_t('تم'), style: TextStyle(fontWeight: FontWeight.w800)),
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

  Widget _notificationCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color card,
    required Color border,
    required Color primary,
    required Color secondary,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(19), border: Border.all(color: border)),
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          Switch.adaptive(value: value, onChanged: onChanged, activeTrackColor: _mint),
          const SizedBox(width: 9),
          Expanded(
            child: Row(
              textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
              children: [
                Container(width: 40, height: 40, decoration: BoxDecoration(color: color.withValues(alpha: 0.13), shape: BoxShape.circle), child: Icon(icon, color: color, size: 21)),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [SizedBox(width: double.infinity, child: Text(title, textAlign: TextAlign.right, style: TextStyle(color: primary, fontSize: 13.5, fontWeight: FontWeight.w800))), const SizedBox(height: 3), SizedBox(width: double.infinity, child: Text(subtitle, textAlign: TextAlign.right, style: TextStyle(color: secondary, fontSize: 11.5, height: 1.35)))])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
