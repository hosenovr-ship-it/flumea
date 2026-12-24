import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'language_controller.dart';
import 'flumea_localizations.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = Theme.of(context).colorScheme.onSurface;
    return Scaffold(
      appBar: AppBar(
        title: Text(FlumeaLocalizations.of(context).text('اللغة')),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<Locale>(
        valueListenable: FlumeaLanguageController.locale,
        builder: (context, locale, _) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: FlumeaLanguageController.languages.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final language = FlumeaLanguageController.languages[index];
            final selected = locale.languageCode == language.code;
            return Material(
              color: isDark ? const Color(0xFF1B2633) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                leading: Container(
                  width: 48,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: isDark ? const Color(0xFF3A4A59) : const Color(0xFFDCE4EC),
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x10000000), blurRadius: 4, offset: Offset(0, 1)),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: CustomPaint(
                    painter: _FlatFlagPainter(language.code),
                    size: const Size(48, 38),
                  ),
                ),
                title: Text(language.nativeName,
                    style: TextStyle(color: foreground, fontWeight: FontWeight.w600)),
                subtitle: Text(language.name),
                trailing: selected
                    ? const Icon(Icons.check_circle, color: Color(0xFF1976D2))
                    : const Icon(Icons.circle_outlined),
                onTap: () async {
                  await FlumeaLanguageController.setLanguage(language.code);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FlatFlagPainter extends CustomPainter {
  final String code;
  const _FlatFlagPainter(this.code);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()..style = PaintingStyle.fill;
    void rect(Color color, double left, double top, double width, double height) {
      p.color = color;
      canvas.drawRect(Rect.fromLTWH(left, top, width, height), p);
    }
    void circle(Color color, Offset center, double radius) {
      p.color = color;
      canvas.drawCircle(center, radius, p);
    }
    const white = Colors.white;
    const black = Color(0xFF171717);
    const red = Color(0xFFD62828);
    const blue = Color(0xFF174A9C);
    const green = Color(0xFF16834A);
    const gold = Color(0xFFFFD43B);

    switch (code) {
      case 'fr':
        rect(blue, 0, 0, w / 3, h); rect(white, w / 3, 0, w / 3, h); rect(red, 2 * w / 3, 0, w / 3, h); break;
      case 'de':
        rect(black, 0, 0, w, h / 3); rect(red, 0, h / 3, w, h / 3); rect(gold, 0, 2 * h / 3, w, h / 3); break;
      case 'ru':
        rect(white, 0, 0, w, h / 3); rect(blue, 0, h / 3, w, h / 3); rect(red, 0, 2 * h / 3, w, h / 3); break;
      case 'es':
        rect(red, 0, 0, w, h * .25); rect(gold, 0, h * .25, w, h * .5); rect(red, 0, h * .75, w, h * .25); break;
      case 'pt':
        rect(green, 0, 0, w * .42, h); rect(red, w * .42, 0, w * .58, h); circle(gold, Offset(w * .42, h * .5), h * .15); break;
      case 'tr':
        rect(red, 0, 0, w, h); circle(white, Offset(w * .43, h * .5), h * .27); circle(red, Offset(w * .49, h * .46), h * .22);
        _star(canvas, Offset(w * .69, h * .5), h * .16, white); break;
      case 'ja':
        rect(white, 0, 0, w, h); circle(const Color(0xFFBC002D), Offset(w * .5, h * .5), h * .25); break;
      case 'zh':
        rect(const Color(0xFFDE2910), 0, 0, w, h); _star(canvas, Offset(w * .22, h * .3), h * .16, gold);
        _star(canvas, Offset(w * .43, h * .16), h * .055, gold); _star(canvas, Offset(w * .51, h * .32), h * .055, gold);
        _star(canvas, Offset(w * .51, h * .52), h * .055, gold); _star(canvas, Offset(w * .42, h * .68), h * .055, gold); break;
      case 'hi':
        rect(const Color(0xFFFF9933), 0, 0, w, h / 3); rect(white, 0, h / 3, w, h / 3); rect(const Color(0xFF138808), 0, 2 * h / 3, w, h / 3);
        circle(const Color(0xFF000080), Offset(w * .5, h * .5), h * .14); circle(white, Offset(w * .5, h * .5), h * .09); break;
      case 'ar':
        rect(red, 0, 0, w, h / 3); rect(white, 0, h / 3, w, h / 3); rect(black, 0, 2 * h / 3, w, h / 3);
        p.color = green; for (int i = 0; i < 3; i++) { canvas.drawRect(Rect.fromLTWH(w * .36, h * (.39 + i * .07), w * .28, h * .025), p); } break;
      case 'en':
        rect(const Color(0xFFB22234), 0, 0, w, h);
        for (int i = 0; i < 7; i++) { rect(white, 0, h * (i * 2 + 1) / 13, w, h / 13); }
        rect(const Color(0xFF3C3B6E), 0, 0, w * .46, h * .54);
        p.color = white;
        for (int row = 0; row < 4; row++) { for (int col = 0; col < 5; col++) { canvas.drawCircle(Offset(w * (.05 + col * .085), h * (.07 + row * .13)), 0.7, p); } }
        break;
    }
  }

  void _star(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final angle = -1.5708 + i * 3.1415926535 / 5;
      final r = i.isEven ? radius : radius * .43;
      final point = Offset(center.dx + r * _cos(angle), center.dy + r * _sin(angle));
      if (i == 0) { path.moveTo(point.dx, point.dy); } else { path.lineTo(point.dx, point.dy); }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  double _cos(double x) => _Trig.cos(x);
  double _sin(double x) => _Trig.sin(x);

  @override
  bool shouldRepaint(covariant _FlatFlagPainter oldDelegate) => oldDelegate.code != code;
}

class _Trig {
  static double cos(double x) => _lookup(x, true);
  static double sin(double x) => _lookup(x, false);
  static double _lookup(double x, bool cosine) {
    // Dart's math functions are imported below through this small local helper.
    return cosine ? _cosValue(x) : _sinValue(x);
  }
}

double _cosValue(double x) => math.cos(x);
double _sinValue(double x) => math.sin(x);
