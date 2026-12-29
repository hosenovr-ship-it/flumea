import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/flumea_notification_service.dart';
import 'flumea_localizations.dart';
import 'language_controller.dart';

// Presentation-only translations for the food tracker. Meal identifiers
// remain Arabic internally because they are the existing Supabase values.
String _foodText(BuildContext context, String key) {
  final language = Localizations.localeOf(context).languageCode;
  const values = <String, List<String>>{
    'breakfast': ['الفطور', 'Breakfast', 'Desayuno', 'Petit-déjeuner', 'Frühstück', 'Kahvaltı', 'Pequeno-almoço', '早餐', 'नाश्ता', '朝食', 'Завтрак'],
    'lunch': ['الغداء', 'Lunch', 'Almuerzo', 'Déjeuner', 'Mittagessen', 'Öğle yemeği', 'Almoço', '午餐', 'दोपहर का भोजन', '昼食', 'Обед'],
    'snack': ['وجبة خفيفة', 'Snack', 'Merienda', 'Collation', 'Snack', 'Atıştırmalık', 'Lanche', '加餐', 'हल्का नाश्ता', '軽食', 'Перекус'],
    'dinner': ['العشاء', 'Dinner', 'Cena', 'Dîner', 'Abendessen', 'Akşam yemeği', 'Jantar', '晚餐', 'रात का खाना', '夕食', 'Ужин'],
    'example': ['مثال', 'Example', 'Ejemplo', 'Exemple', 'Beispiel', 'Örnek', 'Exemplo', '示例', 'उदाहरण', '例', 'Пример'],
    'gram': ['جم', 'g', 'g', 'g', 'g', 'g', 'g', '克', 'ग्राम', 'g', 'г'],
    'of': ['من', 'of', 'de', 'sur', 'von', ' / ', 'de', ' / ', 'में से', ' / ', 'из'],
    'load_error': ['تعذر تحميل الطعام', 'Could not load food', 'No se pudo cargar la comida', 'Impossible de charger les aliments', 'Essen konnte nicht geladen werden', 'Yiyecekler yüklenemedi', 'Não foi possível carregar os alimentos', '无法加载食物', 'भोजन लोड नहीं हो सका', '食事を読み込めませんでした', 'Не удалось загрузить еду'],
    'login_required': ['يجب تسجيل الدخول أولاً لحفظ الطعام.', 'Please sign in first to save food.', 'Inicia sesión para guardar la comida.', 'Connectez-vous pour enregistrer les aliments.', 'Bitte melde dich an, um Essen zu speichern.', 'Yiyecekleri kaydetmek için önce giriş yapın.', 'Inicie sessão para guardar alimentos.', '请先登录以保存食物。', 'भोजन सहेजने के लिए पहले साइन इन करें।', '食事を保存するには先にログインしてください。', 'Войдите, чтобы сохранить еду.'],
    'saved': ['تم حفظ الطعام بنجاح ❤️‍🔥', 'Food saved successfully ❤️‍🔥', 'Comida guardada correctamente ❤️‍🔥', 'Aliments enregistrés ❤️‍🔥', 'Essen erfolgreich gespeichert ❤️‍🔥', 'Yiyecek başarıyla kaydedildi ❤️‍🔥', 'Alimento salvo com sucesso ❤️‍🔥', '食物已成功保存 ❤️‍🔥', 'भोजन सफलतापूर्वक सहेजा गया ❤️‍🔥', '食事を保存しました ❤️‍🔥', 'Еда успешно сохранена ❤️‍🔥'],
    'save_error': ['تعذر حفظ الطعام', 'Could not save food', 'No se pudo guardar la comida', 'Impossible d’enregistrer les aliments', 'Essen konnte nicht gespeichert werden', 'Yiyecek kaydedilemedi', 'Não foi possível salvar o alimento', '无法保存食物', 'भोजन सहेजा नहीं जा सका', '食事を保存できませんでした', 'Не удалось сохранить еду'],
    'deleted': ['تم حذف الوجبة 🗑️', 'Meal deleted 🗑️', 'Comida eliminada 🗑️', 'Repas supprimé 🗑️', 'Mahlzeit gelöscht 🗑️', 'Öğün silindi 🗑️', 'Refeição excluída 🗑️', '餐食已删除 🗑️', 'भोजन हटाया गया 🗑️', '食事を削除しました 🗑️', 'Приём пищи удалён 🗑️'],
    'delete_error': ['تعذر حذف الوجبة', 'Could not delete meal', 'No se pudo eliminar la comida', 'Impossible de supprimer le repas', 'Mahlzeit konnte nicht gelöscht werden', 'Öğün silinemedi', 'Não foi possível excluir a refeição', '无法删除餐食', 'भोजन हटाया नहीं जा सका', '食事を削除できませんでした', 'Не удалось удалить приём пищи'],
    'updated': ['تم تعديل الوجبة بنجاح ❤️‍🔥', 'Meal updated successfully ❤️‍🔥', 'Comida actualizada correctamente ❤️‍🔥', 'Repas modifié avec succès ❤️‍🔥', 'Mahlzeit erfolgreich aktualisiert ❤️‍🔥', 'Öğün başarıyla güncellendi ❤️‍🔥', 'Refeição atualizada com sucesso ❤️‍🔥', '餐食更新成功 ❤️‍🔥', 'भोजन सफलतापूर्वक अपडेट किया गया ❤️‍🔥', '食事を更新しました ❤️‍🔥', 'Приём пищи успешно обновлён ❤️‍🔥'],
    'update_error': ['تعذر تعديل الوجبة', 'Could not update meal', 'No se pudo actualizar la comida', 'Impossible de modifier le repas', 'Mahlzeit konnte nicht aktualisiert werden', 'Öğün güncellenemedi', 'Não foi possível atualizar a refeição', '无法更新餐食', 'भोजन अपडेट नहीं हो सका', '食事を更新できませんでした', 'Не удалось обновить приём пищи'],
    'state_error': ['تعذر حفظ حالة الطعام', 'Could not save food status', 'No se pudo guardar el estado de la comida', 'Impossible d’enregistrer l’état des aliments', 'Essensstatus konnte nicht gespeichert werden', 'Yiyecek durumu kaydedilemedi', 'Não foi possível salvar o estado do alimento', '无法保存食物状态', 'भोजन की स्थिति सहेजी नहीं जा सकी', '食事の状態を保存できませんでした', 'Не удалось сохранить состояние еды'],
    'بيض': ['بيض', 'Eggs', 'Huevos', 'Œufs', 'Eier', 'Yumurta', 'Ovos', '鸡蛋', 'अंडे', '卵', 'Яйца'],
    'دجاج مشوي': ['دجاج مشوي', 'Grilled chicken', 'Pollo a la parrilla', 'Poulet grillé', 'Gegrilltes Hähnchen', 'Izgara tavuk', 'Frango grelhado', '烤鸡肉', 'ग्रिल्ड चिकन', 'グリルチキン', 'Курица-гриль'],
    'تفاحة': ['تفاحة', 'Apple', 'Manzana', 'Pomme', 'Apfel', 'Elma', 'Maçã', '苹果', 'सेब', 'りんご', 'Яблоко'],
    'سمك': ['سمك', 'Fish', 'Pescado', 'Poisson', 'Fisch', 'Balık', 'Peixe', '鱼', 'मछली', '魚', 'Рыба'],
    'طعام': ['طعام', 'Food', 'Comida', 'Aliment', 'Essen', 'Yiyecek', 'Alimento', '食物', 'भोजन', '食べ物', 'Еда'],
  };
  final row = values[key];
  if (row == null) return key;
  const codes = ['ar', 'en', 'es', 'fr', 'de', 'tr', 'pt', 'zh', 'hi', 'ja', 'ru'];
  final index = codes.indexOf(language);
  return row[index < 0 ? 0 : index];
}

class FoodTrackingScreen extends StatefulWidget {
  const FoodTrackingScreen({super.key});

  @override
  State<FoodTrackingScreen> createState() => _FoodTrackingScreenState();
}

class _FoodTrackingScreenState extends State<FoodTrackingScreen> {
  static const Color cardBlue = Color(0xFF092D54);
  static const Color green = Color(0xFF0DB58A);

  final SupabaseClient _supabase = Supabase.instance.client;
  

  DateTime selectedDate = _dateOnly(DateTime.now());
  bool _loading = true;
  bool _saving = false;
  List<MealData> meals = _createEmptyMeals();

  @override
  void initState() {
    super.initState();
    _loadFoods();
  }

  static DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static List<MealData> _createEmptyMeals() {
    return [
      MealData(
        title: 'الفطور',
        icon: Icons.wb_sunny_outlined,
        iconColor: Colors.orange,
        items: [],
      ),
      MealData(
        title: 'الغداء',
        icon: Icons.wb_sunny_outlined,
        iconColor: Colors.orange,
        items: [],
      ),
      MealData(
        title: 'وجبة خفيفة',
        icon: Icons.brightness_5_outlined,
        iconColor: Colors.pinkAccent,
        items: [],
      ),
      MealData(
        title: 'العشاء',
        icon: Icons.nightlight_round,
        iconColor: Colors.amber,
        items: [],
      ),
    ];
  }

  Future<void> _loadFoods() async {
    if (!mounted) return;
    setState(() => _loading = true);

    final user = _supabase.auth.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() {
        meals = _createEmptyMeals();
        _loading = false;
      });
      return;
    }

    try {
      final date = _dateOnly(selectedDate).toIso8601String().split('T').first;

      final rows = await _supabase
          .from('food_logs')
          .select(
            'id, meal_type, food_name, serving_size, calories, protein, carbs, fat, logged_date, selected',
          )
          .eq('user_id', user.id)
          .eq('logged_date', date)
          .order('created_at', ascending: true);

      final loadedMeals = _createEmptyMeals();
      for (final row in rows) {
        final mealTitle = (row['meal_type'] ?? '').toString();
        final meal = loadedMeals.firstWhere(
          (m) => m.title == mealTitle,
          orElse: () => loadedMeals.first,
        );

        meal.items.add(
          FoodItem(
            id: row['id']?.toString(),
            name: (row['food_name'] ?? '').toString(),
            calories: _toInt(row['calories']),
            amount: (row['serving_size'] ?? '').toString(),
            protein: _toDouble(row['protein']),
            carbs: _toDouble(row['carbs']),
            fat: _toDouble(row['fat']),
            selected: row['selected'] == true,
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        meals = loadedMeals;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      FlumeaNotificationService.showTopMessage(
        context,
        '${_foodText(context, 'load_error')}: $error',
        success: false,
      );
    }
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  Iterable<FoodItem> get _allFoods sync* {
    for (final meal in meals) {
      for (final item in meal.items) {
        yield item;
      }
    }
  }

  Iterable<FoodItem> get _selectedFoods => _allFoods.where((item) => item.selected);

  int get totalFoodCalories =>
      _allFoods.fold<int>(0, (sum, item) => sum + item.calories);

  int get completedCalories =>
      _selectedFoods.fold<int>(0, (sum, item) => sum + item.calories);

  double get totalProtein =>
      _selectedFoods.fold<double>(0, (sum, item) => sum + item.protein);

  double get totalCarbs =>
      _selectedFoods.fold<double>(0, (sum, item) => sum + item.carbs);

  double get totalFat =>
      _selectedFoods.fold<double>(0, (sum, item) => sum + item.fat);

  String get formattedDate {
    final language = Localizations.localeOf(context).languageCode;
    const months = {
      'en': ['January','February','March','April','May','June','July','August','September','October','November','December'],
      'es': ['enero','febrero','marzo','abril','mayo','junio','julio','agosto','septiembre','octubre','noviembre','diciembre'],
      'fr': ['janvier','février','mars','avril','mai','juin','juillet','août','septembre','octobre','novembre','décembre'],
      'de': ['Januar','Februar','März','April','Mai','Juni','Juli','August','September','Oktober','November','Dezember'],
      'tr': ['Ocak','Şubat','Mart','Nisan','Mayıs','Haziran','Temmuz','Ağustos','Eylül','Ekim','Kasım','Aralık'],
      'pt': ['janeiro','fevereiro','março','abril','maio','junho','julho','agosto','setembro','outubro','novembro','dezembro'],
      'zh': ['一月','二月','三月','四月','五月','六月','七月','八月','九月','十月','十一月','十二月'],
      'hi': ['जनवरी','फ़रवरी','मार्च','अप्रैल','मई','जून','जुलाई','अगस्त','सितंबर','अक्टूबर','नवंबर','दिसंबर'],
      'ja': ['1月','2月','3月','4月','5月','6月','7月','8月','9月','10月','11月','12月'],
      'ru': ['января','февраля','марта','апреля','мая','июня','июля','августа','сентября','октября','ноября','декабря'],
    };
    const ar = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
    return '${selectedDate.day} ${((months[language] ?? ar)[selectedDate.month - 1])}';
  }

  String get weekdayName {
    final language = Localizations.localeOf(context).languageCode;
    const days = {
      'en': ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'],
      'es': ['lunes','martes','miércoles','jueves','viernes','sábado','domingo'],
      'fr': ['lundi','mardi','mercredi','jeudi','vendredi','samedi','dimanche'],
      'de': ['Montag','Dienstag','Mittwoch','Donnerstag','Freitag','Samstag','Sonntag'],
      'tr': ['Pazartesi','Salı','Çarşamba','Perşembe','Cuma','Cumartesi','Pazar'],
      'pt': ['segunda-feira','terça-feira','quarta-feira','quinta-feira','sexta-feira','sábado','domingo'],
      'zh': ['星期一','星期二','星期三','星期四','星期五','星期六','星期日'],
      'hi': ['सोमवार','मंगलवार','बुधवार','गुरुवार','शुक्रवार','शनिवार','रविवार'],
      'ja': ['月曜日','火曜日','水曜日','木曜日','金曜日','土曜日','日曜日'],
      'ru': ['понедельник','вторник','среда','четверг','пятница','суббота','воскресенье'],
    };
    const ar = ['الاثنين','الثلاثاء','الأربعاء','الخميس','الجمعة','السبت','الأحد'];
    return (days[language] ?? ar)[selectedDate.weekday - 1];
  }

  void selectDate(DateTime date) {
    setState(() => selectedDate = _dateOnly(date));
    _loadFoods();
  }

  Future<void> openAddFood(MealData meal) async {
    final FoodItem? result = await Navigator.push<FoodItem>(
      context,
      MaterialPageRoute(
        builder: (_) => AddCustomFoodScreen(mealTitle: meal.title),
      ),
    );

    if (result == null) return;
    await _saveFoodToSupabase(meal, result);
  }

  Future<void> _saveFoodToSupabase(MealData meal, FoodItem item) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      if (!mounted) return;
      FlumeaNotificationService.showTopMessage(
        context,
        _foodText(context, 'login_required'),
        success: false,
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final date = _dateOnly(selectedDate).toIso8601String().split('T').first;

      final inserted = await _supabase
          .from('food_logs')
          .insert({
            'user_id': user.id,
            'meal_type': meal.title,
            'food_name': item.name,
            'serving_size': item.amount,
            'calories': item.calories,
            'protein': item.protein,
            'carbs': item.carbs,
            'fat': item.fat,
            'logged_date': date,
            'selected': false,
          })
          .select('id')
          .single();

      final savedItem = item.copyWith(id: inserted['id']?.toString(), selected: false);
      if (!mounted) return;
      setState(() {
        meal.items.add(savedItem);
        _saving = false;
      });

      FlumeaNotificationService.showTopMessage(
        context,
        _foodText(context, 'saved'),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      FlumeaNotificationService.showTopMessage(
        context,
        '${_foodText(context, 'save_error')}: $error',
        success: false,
      );
    }
  }

  Future<void> _deleteFood(MealData meal, FoodItem item) async {
    if (item.id == null) {
      setState(() => meal.items.remove(item));
      return;
    }

    try {
      await _supabase.from('food_logs').delete().eq('id', item.id!);
      if (!mounted) return;
      setState(() => meal.items.removeWhere((food) => food.id == item.id));
      FlumeaNotificationService.showTopMessage(
        context,
        _foodText(context, 'deleted'),
      );
    } catch (error) {
      if (!mounted) return;
      FlumeaNotificationService.showTopMessage(
        context,
        '${_foodText(context, 'delete_error')}: $error',
        success: false,
      );
    }
  }

  Future<void> _editFood(MealData meal, FoodItem item) async {
    final FoodItem? result = await Navigator.push<FoodItem>(
      context,
      MaterialPageRoute(
        builder: (_) => AddCustomFoodScreen(
          mealTitle: meal.title,
          initialItem: item,
        ),
      ),
    );

    if (result == null || item.id == null) return;

    try {
      await _supabase.from('food_logs').update({
        'meal_type': meal.title,
        'food_name': result.name,
        'serving_size': result.amount,
        'calories': result.calories,
        'protein': result.protein,
        'carbs': result.carbs,
        'fat': result.fat,
        'selected': item.selected,
      }).eq('id', item.id!);

      if (!mounted) return;
      setState(() {
        final index = meal.items.indexWhere((food) => food.id == item.id);
        if (index != -1) {
          meal.items[index] = result.copyWith(
            id: item.id,
            selected: item.selected,
          );
        }
      });

      FlumeaNotificationService.showTopMessage(
        context,
        _foodText(context, 'updated'),
      );
    } catch (error) {
      if (!mounted) return;
      FlumeaNotificationService.showTopMessage(
        context,
        '${_foodText(context, 'update_error')}: $error',
        success: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final foreground = Theme.of(context).colorScheme.onSurface;
    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        // A dedicated, non-scrollable header sits above the scroll view.
        // Keeping it in the Scaffold body (rather than the scroll content)
        // guarantees that the title and back arrow never move.
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 56,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 56),
                      child: Text(
                        FlumeaLocalizations.of(context).text('food_logging'),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: 4,
                      child: BackButton(
                        color: foreground,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(color: green),
                      )
                    : Stack(
                        children: [
                          SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                      child: Column(
                        children: [
                          _buildDateSelector(),
                          const SizedBox(height: 18),
                          _buildDailySummary(),
                          const SizedBox(height: 18),
                          ...meals.map(
                            (meal) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _buildMealCard(meal),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: ElevatedButton.icon(
                              onPressed: _saving ? null : _showMealPicker,
                              icon: const Icon(Icons.add, size: 27),
                              label: Text(
                                FlumeaLocalizations.of(context).text('add_meal_food'),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: green,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: green.withValues(alpha: .55),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                          if (_saving)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Container(
                                  color: Colors.black.withValues(alpha: .04),
                                  alignment: Alignment.topCenter,
                                  child: const Padding(
                                    padding: EdgeInsets.only(top: 8),
                                    child: LinearProgressIndicator(color: green),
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
      ),
    );
  }

  Widget _buildDateSelector() {
    final current = _dateOnly(selectedDate);
    final sunday = current.subtract(Duration(days: current.weekday % 7));
    final dates = List.generate(7, (index) => sunday.add(Duration(days: index)));

    return SizedBox(
      height: 94,
      child: Row(
        children: [
          for (int index = 0; index < dates.length; index++) ...[
            Expanded(child: _buildDateCard(dates[index])),
            if (index != dates.length - 1) const SizedBox(width: 5),
          ],
        ],
      ),
    );
  }

  Widget _buildDateCard(DateTime date) {
    final isSelected = _sameDate(date, selectedDate);

    return GestureDetector(
      onTap: () => selectDate(date),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.secondaryContainer : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? const Color(0xFF66CDAA) : Theme.of(context).colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _shortWeekday(date),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSelected ? Theme.of(context).colorScheme.onSecondaryContainer : Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${date.day}',
              style: TextStyle(
                color: isSelected ? Theme.of(context).colorScheme.onSecondaryContainer : Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _shortMonth(date),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _sameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _shortWeekday(DateTime date) {
    final language = Localizations.localeOf(context).languageCode;
    const days = {
      'en': ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'],
      'es': ['lun','mar','mié','jue','vie','sáb','dom'],
      'fr': ['lun','mar','mer','jeu','ven','sam','dim'],
      'de': ['Mo','Di','Mi','Do','Fr','Sa','So'],
      'tr': ['Pzt','Sal','Çar','Per','Cum','Cmt','Paz'],
      'pt': ['seg','ter','qua','qui','sex','sáb','dom'],
      'zh': ['周一','周二','周三','周四','周五','周六','周日'],
      'hi': ['सोम','मंगल','बुध','गुरु','शुक्र','शनि','रवि'],
      'ja': ['月','火','水','木','金','土','日'],
      'ru': ['пн','вт','ср','чт','пт','сб','вс'],
    };
    const ar = ['الإثنين','الثلاثاء','الأربعاء','الخميس','الجمعة','السبت','الأحد'];
    return (days[language] ?? ar)[date.weekday - 1];
  }

  String _shortMonth(DateTime date) {
    final language = Localizations.localeOf(context).languageCode;
    const months = {
      'en': ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'],
      'es': ['ene','feb','mar','abr','may','jun','jul','ago','sep','oct','nov','dic'],
      'fr': ['janv.','févr.','mars','avr.','mai','juin','juil.','août','sept.','oct.','nov.','déc.'],
      'de': ['Jan','Feb','Mär','Apr','Mai','Jun','Jul','Aug','Sep','Okt','Nov','Dez'],
      'tr': ['Oca','Şub','Mar','Nis','May','Haz','Tem','Ağu','Eyl','Eki','Kas','Ara'],
      'pt': ['jan','fev','mar','abr','mai','jun','jul','ago','set','out','nov','dez'],
      'zh': ['1月','2月','3月','4月','5月','6月','7月','8月','9月','10月','11月','12月'],
      'hi': ['जन','फ़र','मार्च','अप्रै','मई','जून','जुल','अग','सित','अक्टू','नव','दिस'],
      'ja': ['1月','2月','3月','4月','5月','6月','7月','8月','9月','10月','11月','12月'],
      'ru': ['янв','фев','мар','апр','май','июн','июл','авг','сен','окт','ноя','дек'],
    };
    const ar = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
    return (months[language] ?? ar)[date.month - 1];
  }

  Widget _buildDailySummary() {
    final percentage = totalFoodCalories == 0
        ? 0.0
        : (completedCalories / totalFoodCalories).clamp(0.0, 1.0).toDouble();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBlue,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.chevron_right, color: Colors.white70),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    FlumeaLocalizations.of(context).text('daily_summary'),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$weekdayName، $formattedDate',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _macroItem(
                  FlumeaLocalizations.of(context).text('protein'),
                  '${_formatNumber(totalProtein)} ${_foodText(context, 'gram')}',
                  const Color(0xFF65D8B0),
                ),
              ),
              Expanded(
                child: _macroItem(
                  FlumeaLocalizations.of(context).text('carbs'),
                  '${_formatNumber(totalCarbs)} ${_foodText(context, 'gram')}',
                  const Color(0xFF55B7F5),
                ),
              ),
              Expanded(
                child: _macroItem(
                  FlumeaLocalizations.of(context).text('fat'),
                  '${_formatNumber(totalFat)} ${_foodText(context, 'gram')}',
                  const Color(0xFFA779F7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 112,
                height: 112,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 105,
                      height: 105,
                      child: CircularProgressIndicator(
                        value: percentage,
                        strokeWidth: 9,
                        backgroundColor: Colors.white.withValues(alpha: .12),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF52D5B5),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$completedCalories',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          FlumeaLocalizations.of(context).text('kcal'),
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      FlumeaLocalizations.of(context).text('calories'),
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$completedCalories ${_foodText(context, 'of')} $totalFoodCalories',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: percentage,
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(10),
                      backgroundColor: Colors.white.withValues(alpha: .12),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF55D5B2),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(1);
  }

  Widget _macroItem(String title, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            textAlign: TextAlign.right,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(5),
            ),
            child: FractionallySizedBox(
              widthFactor: .65,
              alignment: Alignment.centerRight,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _exampleFoodFor(String mealTitle) {
    switch (mealTitle) {
      case 'الفطور':
        return 'بيض';
      case 'الغداء':
        return 'دجاج مشوي';
      case 'وجبة خفيفة':
        return 'تفاحة';
      case 'العشاء':
        return 'سمك';
      default:
        return 'طعام';
    }
  }

  Widget _buildMealCard(MealData meal) {
    final calories = meal.items.fold<int>(0, (sum, item) => sum + item.calories);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(meal.icon, color: meal.iconColor, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  FlumeaLocalizations.of(context).text(meal.title),
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 78,
                child: Text(
                  '$calories ${FlumeaLocalizations.of(context).text('kcal')}',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (meal.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_foodText(context, 'example')}: ${_foodText(context, _exampleFoodFor(meal.title))}',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ),
            )
          else
            ...meal.items.map((item) => _buildFoodRow(meal, item)),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _saving ? null : () => openAddFood(meal),
              icon: const Icon(Icons.add, color: Color(0xFF18A980)),
              label: Text(
                FlumeaLocalizations.of(context).text('add_food'),
                style: TextStyle(
                  color: Color(0xFF18A980),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodRow(MealData meal, FoodItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
        children: [
          Expanded(
            child: Column(
              // In RTL, CrossAxisAlignment.start is the right side.
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    item.name,
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${item.amount} • ${item.calories} ${FlumeaLocalizations.of(context).text('kcal')}',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () => _toggleFoodSelection(item),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: item.selected ? green : Theme.of(context).colorScheme.surface,
                border: Border.all(
                  color: item.selected ? green : Theme.of(context).colorScheme.outline,
                  width: 2,
                ),
              ),
              child: item.selected
                  ? const Icon(Icons.check, size: 20, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 42,
            child: PopupMenuButton<String>(
              tooltip: FlumeaLocalizations.of(context).text('food_options'),
              padding: EdgeInsets.zero,
              icon: Icon(Icons.more_vert, color: Theme.of(context).colorScheme.onSurfaceVariant),
              onSelected: (value) async {
                if (value == 'edit') {
                  await _editFood(meal, item);
                } else if (value == 'delete') {
                  await _deleteFood(meal, item);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, color: Color(0xFF18A980)),
                      SizedBox(width: 10),
                      Text(FlumeaLocalizations.of(context).text('edit_meal')),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: Colors.redAccent),
                      SizedBox(width: 10),
                      Text(FlumeaLocalizations.of(context).text('delete_meal')),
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

  Future<void> _toggleFoodSelection(FoodItem item) async {
    final nextValue = !item.selected;
    setState(() => item.selected = nextValue);

    if (item.id == null) return;

    try {
      await _supabase
          .from('food_logs')
          .update({'selected': nextValue})
          .eq('id', item.id!);
    } catch (error) {
      if (!mounted) return;
      setState(() => item.selected = !nextValue);
      FlumeaNotificationService.showTopMessage(
        context,
        '${_foodText(context, 'state_error')}: $error',
        success: false,
      );
    }
  }

  void _showMealPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        final labels = <String, String>{
          'الفطور': _foodText(sheetContext, 'breakfast'),
          'الغداء': _foodText(sheetContext, 'lunch'),
          'وجبة خفيفة': _foodText(sheetContext, 'snack'),
          'العشاء': _foodText(sheetContext, 'dinner'),
        };
        final colors = <String, Color>{
          'الفطور': const Color(0xFFFFF4D9),
          'الغداء': const Color(0xFFEAF3FF),
          'وجبة خفيفة': const Color(0xFFFFECEF),
          'العشاء': const Color(0xFFEDEFFF),
        };
        return Directionality(
          textDirection: FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 42, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(20))),
                  const SizedBox(height: 18),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      children: [
                        IconButton(onPressed: () => Navigator.pop(sheetContext), icon: const Icon(Icons.close_rounded)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(FlumeaLocalizations.of(sheetContext).text('choose_meal'), textAlign: TextAlign.right, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Theme.of(sheetContext).colorScheme.onSurface)),
                              const SizedBox(height: 4),
                              Text(FlumeaLocalizations.of(sheetContext).text('add_meal_food'), textAlign: TextAlign.right, style: TextStyle(fontSize: 13, color: Theme.of(sheetContext).colorScheme.onSurface.withValues(alpha: .58))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...meals.map((meal) {
                    final color = colors[meal.title] ?? const Color(0xFFEDEFFF);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: color,
                        borderRadius: BorderRadius.circular(17),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(17),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            openAddFood(meal);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: meal.iconColor.withValues(alpha: .16))),
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: Row(
                              children: [
                                Icon(Icons.chevron_left_rounded, color: const Color(0xFF263247).withValues(alpha: .70)),
                                const Spacer(),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(labels[meal.title] ?? FlumeaLocalizations.of(sheetContext).text(meal.title), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF263247))),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Icon(meal.icon, color: meal.iconColor, size: 24),
                              ],
                            ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

}

class AddCustomFoodScreen extends StatefulWidget {
  final String mealTitle;
  final FoodItem? initialItem;

  const AddCustomFoodScreen({
    super.key,
    required this.mealTitle,
    this.initialItem,
  });

  @override
  State<AddCustomFoodScreen> createState() => _AddCustomFoodScreenState();
}

class _AddCustomFoodScreenState extends State<AddCustomFoodScreen> {
  final nameController = TextEditingController();
  final caloriesController = TextEditingController();
  final amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    if (item != null) {
      nameController.text = item.name;
      amountController.text = item.amount;
      caloriesController.text = item.calories.toString();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    caloriesController.dispose();
    amountController.dispose();
    super.dispose();
  }

  String _exampleFoodForMeal(String mealTitle) {
    switch (mealTitle) {
      case 'الفطور':
        return 'بيض';
      case 'الغداء':
        return 'دجاج مشوي';
      case 'وجبة خفيفة':
        return 'تفاحة';
      case 'العشاء':
        return 'سمك';
      default:
        return 'طعام';
    }
  }

  void saveFood() {
    final name = nameController.text.trim();
    final calories = int.tryParse(caloriesController.text.trim());
    final amount = amountController.text.trim();

    if (name.isEmpty || calories == null || amount.isEmpty) {
      FlumeaNotificationService.showTopMessage(
        context,
        FlumeaLocalizations.of(context).text('complete_food_info'),
        success: false,
      );
      return;
    }

    // The add-food screen asks only for calories. To keep the daily
    // macro counters useful, estimate macros from the entered calories.
    // These are estimates, not nutrition-label values.
    final protein = calories * 0.25 / 4.0;
    final carbs = calories * 0.50 / 4.0;
    final fat = calories * 0.25 / 9.0;

    Navigator.pop(
      context,
      FoodItem(
        name: name,
        calories: calories,
        amount: amount,
        protein: protein,
        carbs: carbs,
        fat: fat,
        selected: widget.initialItem?.selected ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF142B49)),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            widget.initialItem == null ? FlumeaLocalizations.of(context).text('add_custom_food') : FlumeaLocalizations.of(context).text('edit_food'),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _sectionTitle(FlumeaLocalizations.of(context).text('food_information')),
                const SizedBox(height: 10),
                _field(
                  controller: nameController,
                  label: FlumeaLocalizations.of(context).text('food_name'),
                  hint: '${_foodText(context, 'example')}: ${_foodText(context, _exampleFoodForMeal(widget.mealTitle))}',
                  icon: Icons.restaurant_outlined,
                ),
                const SizedBox(height: 14),
                _field(
                  controller: amountController,
                  label: FlumeaLocalizations.of(context).text('serving_size'),
                  hint: '${_foodText(context, 'example')}: 150 ${_foodText(context, 'gram')}',
                  icon: Icons.scale_outlined,
                ),
                const SizedBox(height: 14),
                _field(
                  controller: caloriesController,
                  label: FlumeaLocalizations.of(context).text('calories'),
                  hint: '${_foodText(context, 'example')}: 350',
                  icon: Icons.local_fire_department_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 28),
                _sectionTitle(FlumeaLocalizations.of(context).text('choose_meal')),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.restaurant_menu, color: Theme.of(context).colorScheme.secondary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          FlumeaLocalizations.of(context).text(widget.mealTitle),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 35),
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: saveFood,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0DB58A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      widget.initialItem == null ? FlumeaLocalizations.of(context).text('save_food') : FlumeaLocalizations.of(context).text('save_changes'),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        title,
        textAlign: TextAlign.right,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        prefixIcon: Icon(icon, color: Theme.of(context).colorScheme.secondary),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.secondary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class MealData {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<FoodItem> items;

  MealData({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.items,
  });
}

class FoodItem {
  final String? id;
  final String name;
  final int calories;
  final String amount;
  final double protein;
  final double carbs;
  final double fat;
  bool selected;

  FoodItem({
    this.id,
    required this.name,
    required this.calories,
    required this.amount,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.selected = false,
  });

  FoodItem copyWith({String? id, bool? selected}) {
    return FoodItem(
      id: id ?? this.id,
      name: name,
      calories: calories,
      amount: amount,
      protein: protein,
      carbs: carbs,
      fat: fat,
      selected: selected ?? this.selected,
    );
  }
}
