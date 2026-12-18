import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flumea/language_controller.dart';


String _habitServiceMessage(String key) {
  final language = FlumeaLanguageController.languageCode;
  const messages = <String, Map<String, String>>{
    'ar': {'login_required': 'يجب تسجيل الدخول أولاً'},
    'en': {'login_required': 'Please log in first'},
    'es': {'login_required': 'Inicia sesión primero'},
    'fr': {'login_required': 'Veuillez d’abord vous connecter'},
    'de': {'login_required': 'Bitte melde dich zuerst an'},
    'tr': {'login_required': 'Lütfen önce giriş yapın'},
    'pt': {'login_required': 'Faça login primeiro'},
    'zh': {'login_required': '请先登录'},
    'hi': {'login_required': 'कृपया पहले लॉग इन करें'},
    'ja': {'login_required': '先にログインしてください'},
    'ru': {'login_required': 'Сначала войдите в систему'},
  };
  return messages[language]?[key] ?? messages['en']![key] ?? key;
}

class HabitService {
  final SupabaseClient _client =
      Supabase.instance.client;

  String? get _userId =>
      _client.auth.currentUser?.id;

  // ============================================================
  // جلب عادات المستخدم
  // ============================================================

  Future<List<Map<String, dynamic>>>
      getHabits() async {
    final userId = _userId;

    if (userId == null) {
      throw Exception(
        'يجب تسجيل الدخول أولاً',
      );
    }

    final response = await _client
        .from('habits')
        .select()
        .eq('user_id', userId)
        .order(
          'created_at',
          ascending: true,
        );

    return List<Map<String, dynamic>>.from(
      response,
    );
  }

  // ============================================================
  // إضافة عادة جديدة
  // ============================================================

  Future<Map<String, dynamic>> addHabit({
    required String name,
    String description = '',
    bool completed = false,
  }) async {
    final userId = _userId;

    if (userId == null) {
      throw Exception(
        'يجب تسجيل الدخول أولاً',
      );
    }

    final data =
        <String, dynamic>{
      'user_id': userId,
      'name': name,
      'description': description,
      'completed': completed,
    };

    final response = await _client
        .from('habits')
        .insert(data)
        .select()
        .single();

    return Map<String, dynamic>.from(
      response,
    );
  }

  // ============================================================
  // تحديث حالة العادة
  // ============================================================

  Future<void> updateHabit({
    required String id,
    bool? completed,
    String? name,
    String? description,
  }) async {
    final userId = _userId;

    if (userId == null) {
      throw Exception(
        'يجب تسجيل الدخول أولاً',
      );
    }

    final data =
        <String, dynamic>{};

    if (completed != null) {
      data['completed'] =
          completed;
    }

    if (name != null) {
      data['name'] = name;
    }

    if (description != null) {
      data['description'] =
          description;
    }

    if (data.isEmpty) {
      return;
    }

    await _client
        .from('habits')
        .update(data)
        .eq('id', id)
        .eq(
          'user_id',
          userId,
        );
  }

  // ============================================================
  // حذف عادة
  // ============================================================

  Future<void> deleteHabit(
    String id,
  ) async {
    final userId = _userId;

    if (userId == null) {
      throw Exception(
        'يجب تسجيل الدخول أولاً',
      );
    }

    await _client
        .from('habits')
        .delete()
        .eq('id', id)
        .eq(
          'user_id',
          userId,
        );
  }

  // ============================================================
  // إعادة العادة إلى غير مكتملة
  // ============================================================

  Future<void> resetHabit(
    String id,
  ) async {
    final userId = _userId;

    if (userId == null) {
      throw Exception(
        'يجب تسجيل الدخول أولاً',
      );
    }

    await _client
        .from('habits')
        .update({
      'completed': false,
    })
        .eq('id', id)
        .eq(
          'user_id',
          userId,
        );
  }
}
