import 'package:supabase_flutter/supabase_flutter.dart';
import '../language_controller.dart';


String _taskServiceMessage(String key) {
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
  return messages[language]?[key] ??
      messages['en']![key] ??
      key;
}

class TaskService {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _userId => _client.auth.currentUser?.id;

  Future<List<Map<String, dynamic>>> getTasks({
    DateTime? dueDate,
  }) async {
    final userId = _userId;

    if (userId == null) {
      throw Exception(_taskServiceMessage('login_required'));
    }

    var query = _client
        .from('tasks')
        .select('id,title,description,completed,due_date,time,tag,emoji,color')
        .eq('user_id', userId);

    if (dueDate != null) {
      final dateKey =
          '${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}';
      // Fetch only the selected day's tasks plus legacy rows without a date.
      query = query.or('due_date.eq.$dateKey,due_date.is.null');
    }

    final response = await query.order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> addTask({
    required String title,
    String description = '',
    String time = '',
    String tag = '',
    String emoji = '📝',
    String color = '#1478D4',
    bool completed = false,
    String priority = 'normal',
    DateTime? dueDate,
  }) async {
    final userId = _userId;

    if (userId == null) {
      throw Exception(_taskServiceMessage('login_required'));
    }

    final data = <String, dynamic>{
      'user_id': userId,
      'title': title,
      'description': description,
      'time': time,
      'tag': tag,
      'emoji': emoji,
      'color': color,
      'completed': completed,
      'priority': priority,
    };

    if (dueDate != null) {
      data['due_date'] =
          dueDate.toIso8601String().split('T').first;
    }

    final response = await _client
        .from('tasks')
        .insert(data)
        .select()
        .single();

    return Map<String, dynamic>.from(response);
  }

  Future<void> updateTask({
    required String id,
    bool? completed,
    String? title,
    String? description,
    String? time,
    String? tag,
    String? emoji,
    String? color,
  }) async {
    final userId = _userId;

    if (userId == null) {
      throw Exception(_taskServiceMessage('login_required'));
    }

    final data = <String, dynamic>{};

    if (completed != null) {
      data['completed'] = completed;
    }

    if (title != null) {
      data['title'] = title;
    }

    if (description != null) {
      data['description'] = description;
    }

    if (time != null) {
      data['time'] = time;
    }

    if (tag != null) {
      data['tag'] = tag;
    }

    if (emoji != null) {
      data['emoji'] = emoji;
    }

    if (color != null) {
      data['color'] = color;
    }

    if (data.isEmpty) {
      return;
    }

    await _client
        .from('tasks')
        .update(data)
        .eq('id', id)
        .eq('user_id', userId);
  }

  Future<void> deleteTask(String id) async {
    final userId = _userId;

    if (userId == null) {
      throw Exception(_taskServiceMessage('login_required'));
    }

    await _client
        .from('tasks')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);
  }
}
