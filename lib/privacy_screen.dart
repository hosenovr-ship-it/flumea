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
      'current_account':'الحساب الحالي','security_title':'أمان الحساب','security_body':'إدارة كلمة المرور وحماية حسابك',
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
    },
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
                            'اختر كلمة مرور جديدة لحماية حسابك.',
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

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Directionality(
          textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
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
                  textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              _privacyText(context, 'policy'),
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: primary,
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              _privacyText(context, 'policy_intro'),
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
                    const SizedBox(width: 14),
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
                        Icons.description_outlined,
                        color: Color(0xFF8067D8),
                        size: 31,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                _PolicyCard(
                  title: '1. البيانات التي نجمعها',
                  icon: Icons.person_outline_rounded,
                  iconColor: PrivacyScreen.blue,
                  iconBackground: isDark
                      ? const Color(0xFF1C3857)
                      : PrivacyScreen.lightBlue,
                  card: card,
                  border: border,
                  primary: primary,
                  secondary: secondary,
                  children: const [
                    'قد يحتفظ FLUMEA ببيانات الحساب التي تدخلها مثل الاسم والبريد الإلكتروني وصورة الملف الشخصي.',
                    'قد تُحفظ أيضًا البيانات التي تنشئها داخل التطبيق، مثل المهام والعادات والأهداف وسجلات الطعام والتقدم.',
                  ],
                ),
                const SizedBox(height: 16),
                _PolicyCard(
                  title: '2. كيف نستخدم بياناتك',
                  icon: Icons.settings_outlined,
                  iconColor: PrivacyScreen.mint,
                  iconBackground: isDark
                      ? const Color(0xFF12372F)
                      : const Color(0xFFE4F8F3),
                  card: card,
                  border: border,
                  primary: primary,
                  secondary: secondary,
                  children: const [
                    'نستخدم البيانات لتشغيل ميزات FLUMEA وعرض معلومات حسابك وحفظ خططك ومهامك وعاداتك وأهدافك.',
                    'قد نستخدم بياناتك لتقديم الميزات التي تطلبها وتحسين تجربة استخدام التطبيق.',
                  ],
                ),
                const SizedBox(height: 16),
                _PolicyCard(
                  title: '3. حماية بياناتك',
                  icon: Icons.verified_user_outlined,
                  iconColor: PrivacyScreen.mint,
                  iconBackground: isDark
                      ? const Color(0xFF12372F)
                      : const Color(0xFFE4F8F3),
                  card: card,
                  border: border,
                  primary: primary,
                  secondary: secondary,
                  children: const [
                    'نستخدم خدمات Supabase لإدارة المصادقة وقاعدة البيانات والتخزين وفق إعدادات الأمان المطبقة على المشروع.',
                    'لا تشارك كلمة مرور حسابك مع أي شخص، وحافظ على بيانات تسجيل الدخول الخاصة بك.',
                  ],
                ),
                const SizedBox(height: 16),
                _PolicyCard(
                  title: '4. مشاركة البيانات',
                  icon: Icons.share_outlined,
                  iconColor: const Color(0xFFE79B22),
                  iconBackground: isDark
                      ? const Color(0xFF3A2D18)
                      : const Color(0xFFFFF5DF),
                  card: card,
                  border: border,
                  primary: primary,
                  secondary: secondary,
                  children: const [
                    'لا نبيع بياناتك الشخصية. قد تتم معالجة البيانات عبر الخدمات الضرورية لتشغيل ميزات التطبيق، وفق إعدادات تلك الخدمات.',
                  ],
                ),
                const SizedBox(height: 16),
                _PolicyCard(
                  title: '5. حذف بياناتك',
                  icon: Icons.delete_outline_rounded,
                  iconColor: const Color(0xFFE45B5B),
                  iconBackground: isDark
                      ? const Color(0xFF3A2024)
                      : const Color(0xFFFFE9E9),
                  card: card,
                  border: border,
                  primary: primary,
                  secondary: secondary,
                  children: const [
                    'يمكنك استخدام خيار حذف الحساب من إعدادات الخصوصية لبدء حذف حسابك والبيانات المرتبطة به.',
                    'حذف الحساب إجراء نهائي ولا يمكن التراجع عنه بعد اكتماله.',
                  ],
                ),
                const SizedBox(height: 16),
                _PolicyCard(
                  title: '6. تحديث سياسة الخصوصية',
                  icon: Icons.update_outlined,
                  iconColor: const Color(0xFF8067D8),
                  iconBackground: isDark
                      ? const Color(0xFF2D2746)
                      : const Color(0xFFF0ECFF),
                  card: card,
                  border: border,
                  primary: primary,
                  secondary: secondary,
                  children: const [
                    'قد نحدّث هذه السياسة عند إضافة ميزات أو تغييرات جديدة إلى FLUMEA. سيتم عرض النسخة المحدثة داخل التطبيق.',
                  ],
                ),
                const SizedBox(height: 22),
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
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          _privacyText(context, 'policy_footer'),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: primary,
                            fontSize: 13,
                            height: 1.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF17443D)
                              : const Color(0xFFDDF7F0),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.shield_outlined,
                          color: PrivacyScreen.mint,
                          size: 29,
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

class _PolicyCard extends StatelessWidget {
  const _PolicyCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.card,
    required this.border,
    required this.primary,
    required this.secondary,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final Color card;
  final Color border;
  final Color primary;
  final Color secondary;
  final List<String> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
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
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: primary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: iconColor, size: 27),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                text,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: secondary,
                  fontSize: 14.5,
                  height: 1.65,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
