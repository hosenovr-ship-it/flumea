import 'package:flutter/material.dart';

import 'flumea_localizations.dart';
import 'language_controller.dart';
import 'flumea_navigation_controller.dart';

class FlumeaBottomNavigation extends StatelessWidget {
  final int selectedIndex;

  const FlumeaBottomNavigation({
    super.key,
    required this.selectedIndex,
  });

  void _navigate(BuildContext context, int index) {
    if (index == selectedIndex) return;
    // Switch the already-mounted tab instead of pushing a new route.
    // This preserves each page's State and prevents repeated Supabase loads.
    FlumeaNavigationController.index.value = index;
  }

  @override
  Widget build(BuildContext context) {
    const turquoise = Color(0xFF20C7B7);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPhone = MediaQuery.sizeOf(context).width < 600;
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
          height: isPhone ? 72 : 78,
          decoration: BoxDecoration(
            color: navigationBackground,
            border: Border(
              top: BorderSide(color: topBorderColor, width: 1),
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
                  isPhone: isPhone,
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
                  isPhone: isPhone,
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
                  isPhone: isPhone,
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
                  isPhone: isPhone,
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
  final bool isPhone;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.color,
    required this.isPhone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isPhone) {
      // Fixed quarter-width slot: selection never changes the item's size.
      return SizedBox.expand(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: double.infinity,
              decoration: BoxDecoration(
                color: selected
                    ? color.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(selected ? activeIcon : icon, size: 22, color: color),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Keep the existing tablet appearance unchanged.
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? activeIcon : icon, size: 24, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
