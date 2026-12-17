import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'plan_screen.dart';
import 'progress_screen.dart';
import 'account_screen.dart';
import 'flumea_localizations.dart';
import 'language_controller.dart';

class FlumeaBottomNavigation extends StatelessWidget {
  final int selectedIndex;

  const FlumeaBottomNavigation({
    super.key,
    required this.selectedIndex,
  });

  void _navigate(BuildContext context, int index) {
    if (index == selectedIndex) return;

    Widget page;

    switch (index) {
      case 0:
        page = const HomeScreen();
        break;
      case 1:
        page = const PlanScreen();
        break;
      case 2:
        page = const ProgressScreen();
        break;
      case 3:
        page = const AccountScreen();
        break;
      default:
        return;
    }

    Navigator.pushReplacement(
      context,
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // Switch pages immediately, without the default sliding animation.
          return child;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const turquoise = Color(0xFF20C7B7);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navigationBackground =
        isDark ? const Color(0xFF111217) : Colors.white;
    final topBorderColor =
        isDark ? const Color(0xFF2B3440) : const Color(0xFFEFE5EE);

    final strings = FlumeaLocalizations.of(context);
    return Directionality(
      textDirection: FlumeaLanguageController.isRtl
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: SafeArea(
        top: false,
        child: Container(
          height: 78,
          decoration: BoxDecoration(
            color: navigationBackground,
            border: Border(
              top: BorderSide(
                color: topBorderColor,
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: strings.text('home'),
                  selected: selectedIndex == 0,
                  color: turquoise,
                  onTap: () => _navigate(context, 0),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.calendar_month_outlined,
                  activeIcon: Icons.calendar_month,
                  label: strings.text('plan'),
                  selected: selectedIndex == 1,
                  color: turquoise,
                  onTap: () => _navigate(context, 1),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.bar_chart_outlined,
                  activeIcon: Icons.bar_chart,
                  label: strings.text('progress'),
                  selected: selectedIndex == 2,
                  color: turquoise,
                  onTap: () => _navigate(context, 2),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: strings.text('account'),
                  selected: selectedIndex == 3,
                  color: turquoise,
                  onTap: () => _navigate(context, 3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? activeIcon : icon,
                size: 24,
                color: color,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
