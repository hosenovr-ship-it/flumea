// ignore_for_file: unused_catch_clause

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'flumea_shell.dart';
import 'flumea_localizations.dart';
import 'language_controller.dart';


String _loginText(BuildContext context, String key) {
  final language = FlumeaLocalizations.of(context).locale.languageCode;
  const catalog = <String, Map<String, String>>{
    'ar': {
      'welcome': 'مرحباً بك في FLUMEA',
      'choose_method': 'اختر طريقة التسجيل أو تسجيل الدخول',
      'google': 'متابعة باستخدام Google',
      'email_continue': 'متابعة باستخدام البريد الإلكتروني',
      'or': 'أو',
      'terms': 'بالتسجيل، أنت توافق على الشروط والأحكام وسياسة الخصوصية',
      'login': 'تسجيل الدخول',
      'create_account': 'إنشاء حساب',
      'welcome_back': 'مرحباً بعودتك 👋',
      'create_in_flumea': 'أنشئ حسابك في FLUMEA',
      'login_continue': 'سجّل الدخول للمتابعة',
      'enter_details': 'أدخل بياناتك لإنشاء حساب جديد',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'submit_login': 'تسجيل الدخول',
      'submit_create': 'إنشاء الحساب',
      'no_account': 'ليس لديك حساب؟ إنشاء حساب',
      'has_account': 'لديك حساب بالفعل؟ تسجيل الدخول',
      'password_rule': 'كلمة المرور يجب أن تكون 8 أحرف على الأقل.',
      'required': 'يرجى إدخال البريد الإلكتروني وكلمة المرور',
      'password_short': 'كلمة المرور يجب أن تكون 8 أحرف على الأقل',
      'login_success': 'تم تسجيل الدخول بنجاح',
      'create_success': 'تم إنشاء الحساب بنجاح',
      'confirm_email': 'تم إنشاء الحساب. تحقق من بريدك الإلكتروني لتأكيد الحساب.',
      'login_failed': 'تعذر تسجيل الدخول',
      'login_retry': 'تعذر تسجيل الدخول، حاول مرة أخرى',
      'google_failed': 'تعذر تسجيل الدخول باستخدام Google',
      'google_token_missing': 'لم يتم الحصول على Google ID Token.',
    },
    'en': {
      'welcome': 'Welcome to FLUMEA',
      'choose_method': 'Choose a method to sign up or log in',
      'google': 'Continue with Google',
      'email_continue': 'Continue with email',
      'or': 'OR',
      'terms': 'By signing up, you agree to the Terms and Privacy Policy',
      'login': 'Log in',
      'create_account': 'Create account',
      'welcome_back': 'Welcome back 👋',
      'create_in_flumea': 'Create your FLUMEA account',
      'login_continue': 'Log in to continue',
      'enter_details': 'Enter your details to create a new account',
      'email': 'Email address',
      'password': 'Password',
      'submit_login': 'Log in',
      'submit_create': 'Create account',
      'no_account': "Don't have an account? Create one",
      'has_account': 'Already have an account? Log in',
      'password_rule': 'Password must be at least 8 characters.',
      'required': 'Please enter your email and password',
      'password_short': 'Password must be at least 8 characters',
      'login_success': 'Logged in successfully',
      'create_success': 'Account created successfully',
      'confirm_email': 'Account created. Check your email to confirm your account.',
      'login_failed': 'Unable to log in',
      'login_retry': 'Unable to log in. Please try again',
      'google_failed': 'Unable to sign in with Google',
      'google_token_missing': 'Google ID Token was not received.',
    },
    'es': {
      'welcome': 'Bienvenido a FLUMEA', 'choose_method': 'Elige cómo registrarte o iniciar sesión',
      'google': 'Continuar con Google', 'email_continue': 'Continuar con correo electrónico',
      'or': 'O', 'terms': 'Al registrarte, aceptas los términos y la política de privacidad',
      'login': 'Iniciar sesión', 'create_account': 'Crear una cuenta', 'welcome_back': '¡Bienvenido de nuevo! 👋',
      'create_in_flumea': 'Crea tu cuenta de FLUMEA', 'login_continue': 'Inicia sesión para continuar',
      'enter_details': 'Introduce tus datos para crear una cuenta', 'email': 'Correo electrónico',
      'password': 'Contraseña', 'submit_login': 'Iniciar sesión', 'submit_create': 'Crear cuenta',
      'no_account': '¿No tienes cuenta? Crear cuenta', 'has_account': '¿Ya tienes cuenta? Iniciar sesión',
      'password_rule': 'La contraseña debe tener al menos 8 caracteres.', 'required': 'Introduce tu correo y contraseña',
      'password_short': 'La contraseña debe tener al menos 8 caracteres', 'login_success': 'Sesión iniciada correctamente',
      'create_success': 'Cuenta creada correctamente', 'confirm_email': 'Cuenta creada. Revisa tu correo para confirmarla.',
      'login_failed': 'No se pudo iniciar sesión', 'login_retry': 'No se pudo iniciar sesión. Inténtalo de nuevo',
      'google_failed': 'No se pudo iniciar sesión con Google', 'google_token_missing': 'No se recibió el token de Google.',
    },
    'fr': {
      'welcome': 'Bienvenue sur FLUMEA', 'choose_method': 'Choisissez une méthode d’inscription ou de connexion',
      'google': 'Continuer avec Google', 'email_continue': 'Continuer avec l’e-mail', 'or': 'OU',
      'terms': 'En vous inscrivant, vous acceptez les conditions et la politique de confidentialité',
      'login': 'Se connecter', 'create_account': 'Créer un compte', 'welcome_back': 'Bon retour 👋',
      'create_in_flumea': 'Créez votre compte FLUMEA', 'login_continue': 'Connectez-vous pour continuer',
      'enter_details': 'Saisissez vos informations pour créer un compte', 'email': 'Adresse e-mail',
      'password': 'Mot de passe', 'submit_login': 'Se connecter', 'submit_create': 'Créer le compte',
      'no_account': 'Pas de compte ? Créer un compte', 'has_account': 'Déjà un compte ? Se connecter',
      'password_rule': 'Le mot de passe doit contenir au moins 8 caractères.', 'required': 'Saisissez votre e-mail et votre mot de passe',
      'password_short': 'Le mot de passe doit contenir au moins 8 caractères', 'login_success': 'Connexion réussie',
      'create_success': 'Compte créé avec succès', 'confirm_email': 'Compte créé. Vérifiez votre e-mail pour le confirmer.',
      'login_failed': 'Connexion impossible', 'login_retry': 'Connexion impossible. Réessayez',
      'google_failed': 'Connexion avec Google impossible', 'google_token_missing': 'Jeton Google ID non reçu.',
    },
    'de': {
      'welcome': 'Willkommen bei FLUMEA', 'choose_method': 'Wähle eine Methode zur Registrierung oder Anmeldung',
      'google': 'Mit Google fortfahren', 'email_continue': 'Mit E-Mail fortfahren', 'or': 'ODER',
      'terms': 'Mit der Registrierung stimmst du den Bedingungen und der Datenschutzerklärung zu',
      'login': 'Anmelden', 'create_account': 'Konto erstellen', 'welcome_back': 'Willkommen zurück 👋',
      'create_in_flumea': 'Erstelle dein FLUMEA-Konto', 'login_continue': 'Melde dich an, um fortzufahren',
      'enter_details': 'Gib deine Daten ein, um ein Konto zu erstellen', 'email': 'E-Mail-Adresse',
      'password': 'Passwort', 'submit_login': 'Anmelden', 'submit_create': 'Konto erstellen',
      'no_account': 'Noch kein Konto? Konto erstellen', 'has_account': 'Schon ein Konto? Anmelden',
      'password_rule': 'Das Passwort muss mindestens 8 Zeichen lang sein.', 'required': 'Bitte E-Mail und Passwort eingeben',
      'password_short': 'Das Passwort muss mindestens 8 Zeichen lang sein', 'login_success': 'Erfolgreich angemeldet',
      'create_success': 'Konto erfolgreich erstellt', 'confirm_email': 'Konto erstellt. Bestätige es über deine E-Mail.',
      'login_failed': 'Anmeldung nicht möglich', 'login_retry': 'Anmeldung nicht möglich. Bitte erneut versuchen',
      'google_failed': 'Google-Anmeldung nicht möglich', 'google_token_missing': 'Google-ID-Token wurde nicht empfangen.',
    },
    'tr': {
      'welcome': 'FLUMEA’ya hoş geldin', 'choose_method': 'Kayıt olmak veya giriş yapmak için bir yöntem seç',
      'google': 'Google ile devam et', 'email_continue': 'E-posta ile devam et', 'or': 'VEYA',
      'terms': 'Kaydolarak şartları ve gizlilik politikasını kabul edersin',
      'login': 'Giriş yap', 'create_account': 'Hesap oluştur', 'welcome_back': 'Tekrar hoş geldin 👋',
      'create_in_flumea': 'FLUMEA hesabını oluştur', 'login_continue': 'Devam etmek için giriş yap',
      'enter_details': 'Yeni hesap oluşturmak için bilgilerini gir', 'email': 'E-posta adresi',
      'password': 'Şifre', 'submit_login': 'Giriş yap', 'submit_create': 'Hesap oluştur',
      'no_account': 'Hesabın yok mu? Hesap oluştur', 'has_account': 'Zaten hesabın var mı? Giriş yap',
      'password_rule': 'Şifre en az 8 karakter olmalıdır.', 'required': 'Lütfen e-posta ve şifreni gir',
      'password_short': 'Şifre en az 8 karakter olmalıdır', 'login_success': 'Giriş başarılı',
      'create_success': 'Hesap başarıyla oluşturuldu', 'confirm_email': 'Hesap oluşturuldu. Onaylamak için e-postanı kontrol et.',
      'login_failed': 'Giriş yapılamadı', 'login_retry': 'Giriş yapılamadı. Tekrar dene',
      'google_failed': 'Google ile giriş yapılamadı', 'google_token_missing': 'Google ID Token alınamadı.',
    },
    'pt': {
      'welcome': 'Bem-vindo ao FLUMEA', 'choose_method': 'Escolha como se cadastrar ou entrar',
      'google': 'Continuar com Google', 'email_continue': 'Continuar com e-mail', 'or': 'OU',
      'terms': 'Ao se cadastrar, você aceita os termos e a política de privacidade',
      'login': 'Entrar', 'create_account': 'Criar conta', 'welcome_back': 'Boas-vindas de volta 👋',
      'create_in_flumea': 'Crie sua conta FLUMEA', 'login_continue': 'Entre para continuar',
      'enter_details': 'Insira seus dados para criar uma conta', 'email': 'Endereço de e-mail',
      'password': 'Senha', 'submit_login': 'Entrar', 'submit_create': 'Criar conta',
      'no_account': 'Não tem uma conta? Criar conta', 'has_account': 'Já tem uma conta? Entrar',
      'password_rule': 'A senha deve ter pelo menos 8 caracteres.', 'required': 'Informe seu e-mail e senha',
      'password_short': 'A senha deve ter pelo menos 8 caracteres', 'login_success': 'Login realizado com sucesso',
      'create_success': 'Conta criada com sucesso', 'confirm_email': 'Conta criada. Verifique seu e-mail para confirmá-la.',
      'login_failed': 'Não foi possível entrar', 'login_retry': 'Não foi possível entrar. Tente novamente',
      'google_failed': 'Não foi possível entrar com o Google', 'google_token_missing': 'Token de ID do Google não recebido.',
    },
    'zh': {
      'welcome': '欢迎使用 FLUMEA', 'choose_method': '选择注册或登录方式', 'google': '使用 Google 继续',
      'email_continue': '使用电子邮件继续', 'or': '或', 'terms': '注册即表示你同意服务条款和隐私政策',
      'login': '登录', 'create_account': '创建账户', 'welcome_back': '欢迎回来 👋',
      'create_in_flumea': '创建你的 FLUMEA 账户', 'login_continue': '登录以继续',
      'enter_details': '输入信息以创建新账户', 'email': '电子邮件', 'password': '密码',
      'submit_login': '登录', 'submit_create': '创建账户', 'no_account': '还没有账户？创建账户',
      'has_account': '已有账户？登录', 'password_rule': '密码至少需要 8 个字符。',
      'required': '请输入电子邮件和密码', 'password_short': '密码至少需要 8 个字符',
      'login_success': '登录成功', 'create_success': '账户创建成功', 'confirm_email': '账户已创建。请检查邮箱并确认。',
      'login_failed': '无法登录', 'login_retry': '无法登录，请重试', 'google_failed': '无法使用 Google 登录',
      'google_token_missing': '未获取到 Google ID Token。',
    },
    'hi': {
      'welcome': 'FLUMEA में आपका स्वागत है', 'choose_method': 'साइन अप या लॉग इन करने का तरीका चुनें',
      'google': 'Google के साथ जारी रखें', 'email_continue': 'ईमेल के साथ जारी रखें', 'or': 'या',
      'terms': 'साइन अप करके आप शर्तों और गोपनीयता नीति से सहमत होते हैं',
      'login': 'लॉग इन करें', 'create_account': 'खाता बनाएँ', 'welcome_back': 'वापसी पर स्वागत है 👋',
      'create_in_flumea': 'अपना FLUMEA खाता बनाएँ', 'login_continue': 'जारी रखने के लिए लॉग इन करें',
      'enter_details': 'नया खाता बनाने के लिए विवरण दर्ज करें', 'email': 'ईमेल पता',
      'password': 'पासवर्ड', 'submit_login': 'लॉग इन करें', 'submit_create': 'खाता बनाएँ',
      'no_account': 'खाता नहीं है? खाता बनाएँ', 'has_account': 'पहले से खाता है? लॉग इन करें',
      'password_rule': 'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए।', 'required': 'कृपया ईमेल और पासवर्ड दर्ज करें',
      'password_short': 'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए', 'login_success': 'सफलतापूर्वक लॉग इन हुआ',
      'create_success': 'खाता सफलतापूर्वक बनाया गया', 'confirm_email': 'खाता बन गया। पुष्टि के लिए ईमेल देखें।',
      'login_failed': 'लॉग इन नहीं हो सका', 'login_retry': 'लॉग इन नहीं हो सका। फिर कोशिश करें',
      'google_failed': 'Google से लॉग इन नहीं हो सका', 'google_token_missing': 'Google ID Token प्राप्त नहीं हुआ।',
    },
    'ja': {
      'welcome': 'FLUMEAへようこそ', 'choose_method': '登録またはログイン方法を選択してください',
      'google': 'Googleで続行', 'email_continue': 'メールアドレスで続行', 'or': 'または',
      'terms': '登録すると、利用規約とプライバシーポリシーに同意したことになります',
      'login': 'ログイン', 'create_account': 'アカウントを作成', 'welcome_back': 'おかえりなさい 👋',
      'create_in_flumea': 'FLUMEAアカウントを作成', 'login_continue': 'ログインして続行',
      'enter_details': '新しいアカウントを作成する情報を入力してください', 'email': 'メールアドレス',
      'password': 'パスワード', 'submit_login': 'ログイン', 'submit_create': 'アカウントを作成',
      'no_account': 'アカウントをお持ちでないですか？作成する', 'has_account': 'すでにアカウントをお持ちですか？ログイン',
      'password_rule': 'パスワードは8文字以上で入力してください。', 'required': 'メールアドレスとパスワードを入力してください',
      'password_short': 'パスワードは8文字以上で入力してください', 'login_success': 'ログインしました',
      'create_success': 'アカウントを作成しました', 'confirm_email': 'アカウントを作成しました。メールを確認してください。',
      'login_failed': 'ログインできませんでした', 'login_retry': 'ログインできませんでした。もう一度お試しください',
      'google_failed': 'Googleでログインできませんでした', 'google_token_missing': 'Google ID Tokenを取得できませんでした。',
    },
    'ru': {
      'welcome': 'Добро пожаловать в FLUMEA', 'choose_method': 'Выберите способ регистрации или входа',
      'google': 'Продолжить с Google', 'email_continue': 'Продолжить с электронной почтой', 'or': 'ИЛИ',
      'terms': 'Регистрируясь, вы принимаете условия и политику конфиденциальности',
      'login': 'Войти', 'create_account': 'Создать аккаунт', 'welcome_back': 'С возвращением 👋',
      'create_in_flumea': 'Создайте аккаунт FLUMEA', 'login_continue': 'Войдите, чтобы продолжить',
      'enter_details': 'Введите данные для создания аккаунта', 'email': 'Электронная почта',
      'password': 'Пароль', 'submit_login': 'Войти', 'submit_create': 'Создать аккаунт',
      'no_account': 'Нет аккаунта? Создать аккаунт', 'has_account': 'Уже есть аккаунт? Войти',
      'password_rule': 'Пароль должен содержать не менее 8 символов.', 'required': 'Введите электронную почту и пароль',
      'password_short': 'Пароль должен содержать не менее 8 символов', 'login_success': 'Вход выполнен успешно',
      'create_success': 'Аккаунт успешно создан', 'confirm_email': 'Аккаунт создан. Проверьте почту для подтверждения.',
      'login_failed': 'Не удалось войти', 'login_retry': 'Не удалось войти. Попробуйте ещё раз',
      'google_failed': 'Не удалось войти через Google', 'google_token_missing': 'Не удалось получить Google ID Token.',
    },
  };
  final translations = catalog[language] ?? catalog['ar']!;
  return translations[key] ?? catalog['en']![key] ?? key;
}


const String _googleWebClientId =
    '106036859936-2seqm33h1h9um8pl5dusdatjuc4lhljt.apps.googleusercontent.com';

class _GoogleAuth {
  static final GoogleSignIn _signIn = GoogleSignIn.instance;
  static Future<void>? _initializeFuture;

  static Future<void> initialize() {
    return _initializeFuture ??= _signIn.initialize(
      serverClientId: _googleWebClientId,
    );
  }

  static Future<AuthResponse> signIn() async {
    await initialize();

    final googleAccount = await _signIn.authenticate();

    final googleAuthentication = googleAccount.authentication;
    final idToken = googleAuthentication.idToken;

    if (idToken == null) {
      throw const AuthException('لم يتم الحصول على Google ID Token.');
    }

    return Supabase.instance.client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
    );
  }
}


SnackBar _flumeaSnackBar({
  required String message,
  required bool success,
}) {
  return SnackBar(
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    elevation: 8,
    duration: const Duration(seconds: 3),
    backgroundColor: success
        ? const Color(0xFF168A62)
        : const Color(0xFF263246),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    content: Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            shape: BoxShape.circle,
          ),
          child: Icon(
            success ? Icons.check_rounded : Icons.error_outline_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            message,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
        ),
      ],
    ),
  );
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                SizedBox(height: MediaQuery.sizeOf(context).width < 600 ? 14 : 24),

                Text(
                  _loginText(context, 'welcome'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: MediaQuery.sizeOf(context).width < 600 ? 20 : 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF102A4C),
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  _loginText(context, 'choose_method'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: MediaQuery.sizeOf(context).width < 600 ? 12.5 : 16,
                    color: Color(0xFF8A97AD),
                  ),
                ),

                SizedBox(height: MediaQuery.sizeOf(context).width < 600 ? 20 : 26),

                // Google
                _loginButton(
                  icon: SvgPicture.string(
                    '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">
  <path fill="#EA4335" d="M24 9.5c3.54 0 6.72 1.22 9.22 3.6l6.85-6.85C35.9 2.64 30.47 0 24 0 14.61 0 6.55 5.38 2.64 13.22l7.98 6.2C12.5 13.28 17.76 9.5 24 9.5z"/>
  <path fill="#4285F4" d="M46.5 24.5c0-1.6-.15-3.14-.42-4.63H24v9.05h12.65c-.55 2.91-2.19 5.38-4.67 7.03l7.53 5.84C43.9 37.64 46.5 31.56 46.5 24.5z"/>
  <path fill="#FBBC05" d="M10.62 28.58A14.48 14.48 0 0 1 9.5 24c0-1.59.4-3.12 1.12-4.58l-7.98-6.2A24 24 0 0 0 0 24c0 3.88.93 7.56 2.64 10.78l7.98-6.2z"/>
  <path fill="#34A853" d="M24 48c6.47 0 11.9-2.14 15.84-5.82l-7.53-5.84c-2.08 1.4-4.74 2.23-8.31 2.23-6.24 0-11.5-3.78-13.38-9.42l-7.98 6.2C6.55 42.62 14.61 48 24 48z"/>
</svg>
                    ''',
                    width: 30,
                    height: 30,
                  ),
                  text: _loginText(context, 'google'),
                  onTap: () async {
                    try {
                      await _GoogleAuth.signIn();

                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        _flumeaSnackBar(
                          message: _loginText(context, 'login_success'),
                          success: true,
                        ),
                      );

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FlumeaShell(),
                        ),
                      );
                    } on GoogleSignInException catch (error) {
                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        _flumeaSnackBar(
                          message: _loginText(context, 'google_failed'),
                          success: false,
                        ),
                      );
                    } on AuthException catch (error) {
                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        _flumeaSnackBar(
                          message: _loginText(context, 'login_failed'),
                          success: false,
                        ),
                      );
                    } catch (error) {
                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        _flumeaSnackBar(
                          message: _loginText(context, 'google_failed'),
                          success: false,
                        ),
                      );
                    }
                  },
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        color: const Color(0xFFE1E6ED),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        _loginText(context, 'or'),
                        style: TextStyle(
                          fontSize: MediaQuery.sizeOf(context).width < 600 ? 14 : 16,
                          color: Color(0xFF8A97AD),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: const Color(0xFFE1E6ED),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Email
                _loginButton(
                  icon: const Icon(
                    Icons.email_outlined,
                    color: Color(0xFF102A4C),
                    size: 28,
                  ),
                  text: _loginText(context, 'email_continue'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EmailAuthScreen(),
                      ),
                    );
                  },
                ),

                SizedBox(height: MediaQuery.sizeOf(context).width < 600 ? 16 : 22),

                Text(
                  _loginText(context, 'terms'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: MediaQuery.sizeOf(context).width < 600 ? 11 : 13,
                    color: Color(0xFF8A97AD),
                    height: 1.5,
                  ),
                ),

                SizedBox(height: MediaQuery.sizeOf(context).width < 600 ? 14 : 20),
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

  static Widget _loginButton({
    required Widget icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(
            color: Color(0xFFE1E6ED),
            width: 1.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Center(child: icon),
            ),
            Expanded(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF102A4C),
                ),
              ),
            ),
            const SizedBox(width: 52),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// شاشة تسجيل الدخول بالبريد الإلكتروني
// ==========================================

class EmailAuthScreen extends StatefulWidget {
  const EmailAuthScreen({super.key});

  @override
  State<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends State<EmailAuthScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _showMessage(_loginText(context, 'required'));
      return;
    }

    if (password.length < 8) {
      _showMessage(_loginText(context, 'password_short'));
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      if (isLogin) {
        await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: password,
        );

        if (!mounted) return;

        _showMessage(_loginText(context, 'login_success'), success: true);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const FlumeaShell(),
          ),
        );
      } else {
        final response =
            await Supabase.instance.client.auth.signUp(
          email: email,
          password: password,
        );

        if (!mounted) return;

        if (response.session == null) {
          _showMessage(
            _loginText(context, 'confirm_email'),
            success: true,
          );
        } else {
          _showMessage(_loginText(context, 'create_success'), success: true);

          if (!mounted) return;

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const FlumeaShell(),
            ),
          );
        }
      }
    } on AuthException catch (error) {
      if (!mounted) return;

      _showMessage(_loginText(context, 'login_failed'), success: false);
    } catch (error) {
      if (!mounted) return;

      _showMessage(_loginText(context, 'login_retry'), success: false);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void _showMessage(
    String message, {
    bool success = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      _flumeaSnackBar(
        message: message,
        success: success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: const Color(0xFF102A4C),
          title: Text(
            isLogin ? _loginText(context, 'login') : _loginText(context, 'create_account'),
            style: const TextStyle(
              color: Color(0xFF102A4C),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),

                const Icon(
                  Icons.lock_outline,
                  size: 60,
                  color: Color(0xFF102A4C),
                ),

                const SizedBox(height: 16),

                Text(
                  isLogin
                      ? _loginText(context, 'welcome_back')
                      : _loginText(context, 'create_in_flumea'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF102A4C),
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  isLogin
                      ? _loginText(context, 'login_continue')
                      : _loginText(context, 'enter_details'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF8A97AD),
                  ),
                ),

                const SizedBox(height: 24),

                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: _loginText(context, 'email'),
                    hintText: 'example@email.com',
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  decoration: InputDecoration(
                    labelText: _loginText(context, 'password'),
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  height: 58,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF102A4C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 25,
                            height: 25,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            isLogin
                                ? _loginText(context, 'login')
                                : _loginText(context, 'submit_create'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                TextButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          setState(() {
                            isLogin = !isLogin;
                          });
                        },
                  child: Text(
                    isLogin
                        ? _loginText(context, 'no_account')
                        : _loginText(context, 'has_account'),
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF102A4C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  _loginText(context, 'password_rule'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF8A97AD),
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
