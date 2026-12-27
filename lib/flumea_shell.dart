import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'plan_screen.dart';
import 'progress_screen.dart';
import 'account_screen.dart';
import 'flumea_navigation_controller.dart';

/// All four main tabs are mounted together at app startup.
/// IndexedStack keeps every tab alive and preserves its state/scroll position.
class FlumeaShell extends StatelessWidget {
  const FlumeaShell({super.key});

  static const List<Widget> _pages = <Widget>[
    HomeScreen(),
    PlanScreen(),
    ProgressScreen(),
    AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: FlumeaNavigationController.index,
      builder: (context, selectedIndex, _) {
        final safeIndex = selectedIndex.clamp(0, _pages.length - 1).toInt();
        return IndexedStack(
          index: safeIndex,
          children: _pages,
        );
      },
    );
  }
}
