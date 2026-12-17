import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'flumea_localizations.dart';
import 'language_controller.dart';

String _readyText(BuildContext context, String key) {
  final language = FlumeaLocalizations.of(context).locale.languageCode;
  const translations = <String, Map<String, String>>{
    'ar': {
      'title': 'كل شيء جاهز!',
      'setup': 'تم ضبط إعداداتك ',
      'journey': '🚀 لنبدأ رحلتك نحو يومك الأفضل',
      'main_goal': 'هدفك الأساسي',
      'goal_value': 'زيادة الإنتاجية وتنظيم يومي',
      'organize': 'ما تنظمه',
      'organize_value': 'المهام، العادات، الطعام، النوم، الرياضة',
      'habits_count': 'عدد العادات',
      'habits_value': '5 عادات',
      'assistant': 'نمط المساعد',
      'assistant_value': 'مختصر جدًا',
      'start': 'ابدأ الآن',
    },
    'en': {
      'title': 'You’re all set!',
      'setup': 'Your settings are ready ',
      'journey': '🚀 Let’s start your journey toward a better day',
      'main_goal': 'Your main goal',
      'goal_value': 'Boost productivity and organize my day',
      'organize': 'What you organize',
      'organize_value': 'Tasks, habits, food, sleep, and exercise',
      'habits_count': 'Number of habits',
      'habits_value': '5 habits',
      'assistant': 'Assistant style',
      'assistant_value': 'Very concise',
      'start': 'Get started',
    },
    'es': {
      'title': '¡Todo está listo!',
      'setup': 'Tus ajustes están listos ',
      'journey': '🚀 Comencemos tu camino hacia un día mejor',
      'main_goal': 'Tu objetivo principal',
      'goal_value': 'Aumentar la productividad y organizar mi día',
      'organize': 'Lo que organizas',
      'organize_value': 'Tareas, hábitos, alimentación, sueño y ejercicio',
      'habits_count': 'Número de hábitos',
      'habits_value': '5 hábitos',
      'assistant': 'Estilo del asistente',
      'assistant_value': 'Muy breve',
      'start': 'Comenzar ahora',
    },
    'fr': {
      'title': 'Tout est prêt !',
      'setup': 'Vos paramètres sont prêts ',
      'journey': '🚀 Commençons votre parcours vers une meilleure journée',
      'main_goal': 'Votre objectif principal',
      'goal_value': 'Améliorer la productivité et organiser ma journée',
      'organize': 'Ce que vous organisez',
      'organize_value': 'Tâches, habitudes, alimentation, sommeil et sport',
      'habits_count': 'Nombre d’habitudes',
      'habits_value': '5 habitudes',
      'assistant': 'Style de l’assistant',
      'assistant_value': 'Très concis',
      'start': 'Commencer',
    },
    'de': {
      'title': 'Alles ist bereit!',
      'setup': 'Deine Einstellungen sind fertig ',
      'journey': '🚀 Beginnen wir deine Reise zu einem besseren Tag',
      'main_goal': 'Dein Hauptziel',
      'goal_value': 'Produktivität steigern und meinen Tag organisieren',
      'organize': 'Was du organisierst',
      'organize_value': 'Aufgaben, Gewohnheiten, Ernährung, Schlaf und Sport',
      'habits_count': 'Anzahl der Gewohnheiten',
      'habits_value': '5 Gewohnheiten',
      'assistant': 'Assistentenstil',
      'assistant_value': 'Sehr kurz',
      'start': 'Jetzt starten',
    },
    'tr': {
      'title': 'Her şey hazır!',
      'setup': 'Ayarların tamamlandı ',
      'journey': '🚀 Daha iyi bir güne doğru yolculuğuna başlayalım',
      'main_goal': 'Ana hedefin',
      'goal_value': 'Verimliliği artırmak ve günümü düzenlemek',
      'organize': 'Düzenlediklerin',
      'organize_value': 'Görevler, alışkanlıklar, beslenme, uyku ve egzersiz',
      'habits_count': 'Alışkanlık sayısı',
      'habits_value': '5 alışkanlık',
      'assistant': 'Asistan tarzı',
      'assistant_value': 'Çok kısa',
      'start': 'Hemen başla',
    },
    'pt': {
      'title': 'Tudo pronto!',
      'setup': 'Suas configurações estão prontas ',
      'journey': '🚀 Vamos começar sua jornada para um dia melhor',
      'main_goal': 'Seu objetivo principal',
      'goal_value': 'Aumentar a produtividade e organizar meu dia',
      'organize': 'O que você organiza',
      'organize_value': 'Tarefas, hábitos, alimentação, sono e exercícios',
      'habits_count': 'Número de hábitos',
      'habits_value': '5 hábitos',
      'assistant': 'Estilo do assistente',
      'assistant_value': 'Muito breve',
      'start': 'Começar agora',
    },
    'zh': {
      'title': '一切准备就绪！',
      'setup': '你的设置已完成 ',
      'journey': '🚀 开始你的旅程，迎接更美好的一天',
      'main_goal': '你的主要目标',
      'goal_value': '提高效率并安排好每天的生活',
      'organize': '你管理的内容',
      'organize_value': '任务、习惯、饮食、睡眠和运动',
      'habits_count': '习惯数量',
      'habits_value': '5 个习惯',
      'assistant': '助手风格',
      'assistant_value': '非常简洁',
      'start': '立即开始',
    },
    'hi': {
      'title': 'सब तैयार है!',
      'setup': 'आपकी सेटिंग पूरी हो गई है ',
      'journey': '🚀 बेहतर दिन की ओर अपनी यात्रा शुरू करें',
      'main_goal': 'आपका मुख्य लक्ष्य',
      'goal_value': 'उत्पादकता बढ़ाना और अपने दिन को व्यवस्थित करना',
      'organize': 'आप क्या व्यवस्थित करते हैं',
      'organize_value': 'कार्य, आदतें, भोजन, नींद और व्यायाम',
      'habits_count': 'आदतों की संख्या',
      'habits_value': '5 आदतें',
      'assistant': 'सहायक की शैली',
      'assistant_value': 'बहुत संक्षिप्त',
      'start': 'अभी शुरू करें',
    },
    'ja': {
      'title': '準備ができました！',
      'setup': '設定が完了しました ',
      'journey': '🚀 より良い一日への旅を始めましょう',
      'main_goal': '主な目標',
      'goal_value': '生産性を高め、毎日を整理する',
      'organize': '管理する項目',
      'organize_value': 'タスク、習慣、食事、睡眠、運動',
      'habits_count': '習慣の数',
      'habits_value': '5つの習慣',
      'assistant': 'アシスタントのスタイル',
      'assistant_value': 'とても簡潔',
      'start': '今すぐ始める',
    },
    'ru': {
      'title': 'Всё готово!',
      'setup': 'Ваши настройки завершены ',
      'journey': '🚀 Начнём путь к вашему лучшему дню',
      'main_goal': 'Ваша главная цель',
      'goal_value': 'Повысить продуктивность и организовать свой день',
      'organize': 'Что вы организуете',
      'organize_value': 'Задачи, привычки, питание, сон и тренировки',
      'habits_count': 'Количество привычек',
      'habits_value': '5 привычек',
      'assistant': 'Стиль помощника',
      'assistant_value': 'Очень краткий',
      'start': 'Начать сейчас',
    },
  };
  final values = translations[language] ?? translations['ar']!;
  return values[key] ?? translations['en']![key] ?? key;
}

class ReadyScreen extends StatelessWidget {
  const ReadyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color darkBlue = Color(0xFF102A4C);
    const Color green = Color(0xFF18B56A);
    const Color grayText = Color(0xFF7B8798);

    return Directionality(
      textDirection: (FlumeaLanguageController.isRtl ? TextDirection.rtl : TextDirection.ltr),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 35, 24, 28),
              child: Column(
                children: [
                  // علامة النجاح
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const SizedBox(
                        width: 180,
                        height: 150,
                      ),

                      // دائرة النجاح
                      Container(
                        width: 120,
                        height: 120,
                        decoration: const BoxDecoration(
                          color: green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 70,
                        ),
                      ),

                      // الزخارف
                      Positioned(
                        top: 5,
                        left: 20,
                        child: _Confetti(
                          color: Color(0xFF18B56A),
                          rotation: -0.5,
                        ),
                      ),
                      Positioned(
                        top: 20,
                        right: 15,
                        child: _Confetti(
                          color: Color(0xFFE83E8C),
                          rotation: 0.4,
                        ),
                      ),
                      Positioned(
                        top: 70,
                        left: 5,
                        child: _Confetti(
                          color: Color(0xFF2276E8),
                          rotation: 0.5,
                        ),
                      ),
                      Positioned(
                        top: 75,
                        right: 0,
                        child: _Confetti(
                          color: Color(0xFFFF8A00),
                          rotation: -0.4,
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 65,
                        child: _Confetti(
                          color: Color(0xFF18B56A),
                          rotation: 0.3,
                        ),
                      ),
                      Positioned(
                        bottom: 15,
                        left: 55,
                        child: _Confetti(
                          color: Color(0xFFFFB800),
                          rotation: -0.6,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  // العنوان
                  Text(
                    _readyText(context, 'title'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: darkBlue,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // النص الأول
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: _readyText(context, 'setup'),
                          style: TextStyle(
                            fontSize: 20,
                            color: grayText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: 'FLUMEA',
                          style: TextStyle(
                            fontSize: 20,
                            color: grayText,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    _readyText(context, 'journey'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 19,
                      color: grayText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // صندوق الملخص
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(
                      18,
                      22,
                      18,
                      22,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFE8ECF0),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        _SummaryItem(
                          icon: Icons.track_changes_rounded,
                          title: _readyText(context, 'main_goal'),
                          value: _readyText(context, 'goal_value'),
                          darkBlue: darkBlue,
                          grayText: grayText,
                        ),

                        const SizedBox(height: 24),

                        _SummaryItem(
                          icon: Icons.fitness_center_rounded,
                          title: _readyText(context, 'organize'),
                          value: _readyText(context, 'organize_value'),
                          darkBlue: darkBlue,
                          grayText: grayText,
                        ),

                        const SizedBox(height: 24),

                        _SummaryItem(
                          icon: Icons.calendar_month_rounded,
                          title: _readyText(context, 'habits_count'),
                          value: _readyText(context, 'habits_value'),
                          darkBlue: darkBlue,
                          grayText: grayText,
                        ),

                        const SizedBox(height: 24),

                        _SummaryItem(
                          icon: Icons.auto_awesome_rounded,
                          title: _readyText(context, 'assistant'),
                          value: _readyText(context, 'assistant_value'),
                          darkBlue: darkBlue,
                          grayText: grayText,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 52),

                  // زر ابدأ الآن
                  SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: ElevatedButton(
                      onPressed: () {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => const HomeScreen(),
    ),
  );
},
                        
                      
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        _readyText(context, 'start'),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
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
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color darkBlue;
  final Color grayText;

  const _SummaryItem({
    required this.icon,
    required this.title,
    required this.value,
    required this.darkBlue,
    required this.grayText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // الأيقونة
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFFF1FBF6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF18B56A),
            size: 32,
          ),
        ),

        const SizedBox(width: 16),

        // النص
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                title,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: darkBlue,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                value,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                  color: grayText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Confetti extends StatelessWidget {
  final Color color;
  final double rotation;

  const _Confetti({
    required this.color,
    required this.rotation,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: Container(
        width: 9,
        height: 24,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}
