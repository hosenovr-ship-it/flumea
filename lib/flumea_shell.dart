import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'plan_screen.dart';
import 'progress_screen.dart';
import 'account_screen.dart';
import 'flumea_navigation_controller.dart';

/// Hosts the four primary tabs in one persistent tree.
/// All tabs are mounted once so their initial data requests can run in parallel;
/// IndexedStack keeps their State alive while the user switches tabs.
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
      builder: (context, selectedIndex, _) => IndexedStack(
        index: selectedIndex.clamp(0, _pages.length - 1).toInt(),
        children: _pages,
      ),
    );
  }
}
