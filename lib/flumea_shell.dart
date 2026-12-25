import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'plan_screen.dart';
import 'progress_screen.dart';
import 'account_screen.dart';
import 'flumea_navigation_controller.dart';

class FlumeaShell extends StatefulWidget {
  const FlumeaShell({super.key});

  @override
  State<FlumeaShell> createState() => _FlumeaShellState();
}

class _FlumeaShellState extends State<FlumeaShell> {
  late final List<Widget?> _pages = <Widget?>[
    const HomeScreen(),
    null,
    null,
    null,
  ];

  @override
  void initState() {
    super.initState();
    FlumeaNavigationController.index.addListener(_handleTabChange);
  }

  void _handleTabChange() {
    final index = FlumeaNavigationController.index.value;
    if (_pages[index] == null) {
      setState(() {
        switch (index) {
          case 1: _pages[index] = const PlanScreen(); break;
          case 2: _pages[index] = const ProgressScreen(); break;
          case 3: _pages[index] = const AccountScreen(); break;
        }
      });
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    FlumeaNavigationController.index.removeListener(_handleTabChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: FlumeaNavigationController.index,
      builder: (context, selectedIndex, _) => IndexedStack(
        index: selectedIndex,
        children: List<Widget>.generate(
          _pages.length,
          (index) => _pages[index] ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

