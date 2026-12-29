import 'dart:math' as math;
import 'package:flutter/material.dart';

/// FLUMEA's own 12-hour analog time picker. Its layout is independent of
/// Android version, device manufacturer and the system's time-picker style.
Future<TimeOfDay?> showFlumeaTimePicker(
  BuildContext context, {
  required TimeOfDay initialTime,
  String? title,
  String? cancelText,
  String? confirmText,
}) {
  return showDialog<TimeOfDay>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => _FlumeaTimePickerDialog(
      initialTime: initialTime,
      title: title ?? MaterialLocalizations.of(context).timePickerDialHelpText,
      cancelText: cancelText ?? MaterialLocalizations.of(context).cancelButtonLabel,
      confirmText: confirmText ?? MaterialLocalizations.of(context).okButtonLabel,
    ),
  );
}

class _FlumeaTimePickerDialog extends StatefulWidget {
  final TimeOfDay initialTime;
  final String title;
  final String cancelText;
  final String confirmText;
  const _FlumeaTimePickerDialog({required this.initialTime, required this.title, required this.cancelText, required this.confirmText});

  @override
  State<_FlumeaTimePickerDialog> createState() => _FlumeaTimePickerDialogState();
}

class _FlumeaTimePickerDialogState extends State<_FlumeaTimePickerDialog> {
  static const teal = Color(0xFF2FB5A4);
  static const ink = Color(0xFF263247);
  static const dial = Color(0xFFE1EBE9);
  late int hour;
  late int minute;
  late bool isPm;
  bool selectingMinute = false;

  @override
  void initState() {
    super.initState();
    final value = widget.initialTime;
    hour = value.hourOfPeriod == 0 ? 12 : value.hourOfPeriod;
    minute = value.minute;
    isPm = value.period == DayPeriod.pm;
  }

  void _select(Offset local, double size) {
    final center = Offset(size / 2, size / 2);
    final delta = local - center;
    final angle = (math.atan2(delta.dx, -delta.dy) + 2 * math.pi) % (2 * math.pi);
    final index = ((angle / (2 * math.pi) * 12).round()) % 12;
    setState(() {
      if (selectingMinute) {
        minute = index * 5;
      } else {
        hour = index == 0 ? 12 : index;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Keep the light theme exactly as designed. In dark mode, use a brighter
    // teal selection and stronger neutral surfaces for clear contrast.
    final surface = dark ? const Color(0xFF171D26) : const Color(0xFFF8FAF9);
    final text = dark ? const Color(0xFFF3F6FA) : ink;
    final mutedDial = dark ? const Color(0xFF303D49) : dial;
    final selectedFill = dark ? const Color(0xFF168F83) : const Color(0xFF9CEFE1);
    final selectedText = dark ? Colors.white : const Color(0xFF064E47);
    final inactiveTimeBox = dark ? const Color(0xFF293542) : const Color(0xFFE1EBE9);
    final outline = dark ? const Color(0xFF71808F) : const Color(0xFF7D8988);
    final width = MediaQuery.sizeOf(context).width;
    final dialSize = math.min(width - 88, 310.0);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final amLabel = isArabic ? 'ص' : 'AM';
    final pmLabel = isArabic ? 'م' : 'PM';

    return Dialog(
      backgroundColor: surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Align(alignment: AlignmentDirectional.centerEnd, child: Text(widget.title, style: TextStyle(color: text, fontSize: 18, fontWeight: FontWeight.w800))),
            const SizedBox(height: 22),
            Directionality(textDirection: TextDirection.ltr, child: Row(children: [
              _timeBox(hour.toString(), !selectingMinute, selectedFill, text, selectedText, inactiveTimeBox, () => setState(() => selectingMinute = false)),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(':', style: TextStyle(color: text, fontSize: 38, fontWeight: FontWeight.w800))),
              _timeBox(minute.toString().padLeft(2, '0'), selectingMinute, selectedFill, text, selectedText, inactiveTimeBox, () => setState(() => selectingMinute = true)),
              const SizedBox(width: 9),
              Container(width: 54, height: 92, decoration: BoxDecoration(border: Border.all(color: outline), borderRadius: BorderRadius.circular(15)), child: Column(children: [
                Expanded(child: _periodButton(amLabel, !isPm, text, selectedFill, selectedText, () => setState(() => isPm = false))),
                Container(height: 1, color: outline),
                Expanded(child: _periodButton(pmLabel, isPm, text, selectedFill, selectedText, () => setState(() => isPm = true))),
              ])),
            ])),
            const SizedBox(height: 22),
            SizedBox(width: dialSize, height: dialSize, child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => _select(details.localPosition, dialSize),
              onPanUpdate: (details) => _select(details.localPosition, dialSize),
              child: CustomPaint(painter: _ClockDialPainter(value: selectingMinute ? minute ~/ 5 : hour % 12, minuteMode: selectingMinute, background: mutedDial, selected: teal, foreground: text)),
            )),
            const SizedBox(height: 20),
            Row(children: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(widget.cancelText, style: const TextStyle(color: teal, fontWeight: FontWeight.w800))),
              const Spacer(),
              FilledButton(onPressed: () => Navigator.pop(context, TimeOfDay(hour: (hour % 12) + (isPm ? 12 : 0), minute: minute)), style: FilledButton.styleFrom(backgroundColor: teal, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: Text(widget.confirmText, style: const TextStyle(fontWeight: FontWeight.w800))),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _timeBox(String value, bool active, Color fill, Color text, Color selectedText, Color inactiveFill, VoidCallback onTap) => Expanded(child: GestureDetector(onTap: onTap, child: Container(height: 82, alignment: Alignment.center, decoration: BoxDecoration(color: active ? fill : inactiveFill, borderRadius: BorderRadius.circular(17)), child: Text(value, style: TextStyle(color: active ? selectedText : text, fontSize: 48, fontWeight: FontWeight.w800)))));

  Widget _periodButton(String value, bool active, Color text, Color fill, Color selectedText, VoidCallback onTap) => Expanded(child: InkWell(onTap: onTap, child: Container(alignment: Alignment.center, decoration: BoxDecoration(color: active ? fill : Colors.transparent, borderRadius: BorderRadius.circular(12)), child: Text(value, style: TextStyle(color: active ? selectedText : text, fontSize: 16, fontWeight: FontWeight.w800)))));
}

class _ClockDialPainter extends CustomPainter {
  final int value;
  final bool minuteMode;
  final Color background;
  final Color selected;
  final Color foreground;
  _ClockDialPainter({required this.value, required this.minuteMode, required this.background, required this.selected, required this.foreground});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    canvas.drawCircle(center, radius, Paint()..color = background);
    final angle = value * math.pi / 6;
    final selectedCenter = center + Offset(math.sin(angle), -math.cos(angle)) * (radius * .76);
    canvas.drawLine(center, selectedCenter, Paint()..color = selected..strokeWidth = 3..strokeCap = StrokeCap.round);
    canvas.drawCircle(center, 5, Paint()..color = selected);
    canvas.drawCircle(selectedCenter, radius * .105, Paint()..color = selected);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final point = center + Offset(math.sin(a), -math.cos(a)) * (radius * .76);
      final label = minuteMode ? (i * 5).toString().padLeft(2, '0') : (i == 0 ? '12' : '$i');
      final painter = TextPainter(text: TextSpan(text: label, style: TextStyle(color: i == value ? Colors.white : foreground, fontSize: minuteMode ? 17 : 19, fontWeight: i == value ? FontWeight.w800 : FontWeight.w500)), textDirection: TextDirection.ltr)..layout();
      painter.paint(canvas, point - Offset(painter.width / 2, painter.height / 2));
    }
  }
  @override
  bool shouldRepaint(covariant _ClockDialPainter old) => old.value != value || old.minuteMode != minuteMode || old.background != background || old.foreground != foreground;
}
