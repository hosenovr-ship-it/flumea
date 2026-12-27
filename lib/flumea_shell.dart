import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'plan_screen.dart';
import 'progress_screen.dart';
import 'account_screen.dart';
import 'flumea_navigation_controller.dart';

/// Mount each tab only when the user first opens it. This avoids starting
/// every Supabase request and notification task at the same time on launch.
/// Once opened, each tab stays mounted so its state and scroll position persist.
class FlumeaShell extends StatefulWidget {
  const FlumeaShell({super.key});

  @override
  State<FlumeaShell> createState() => _FlumeaShellState();
}

class _FlumeaShellState extends State<FlumeaShell> {
  static const List<Widget> _pages = <Widget>[
    HomeScreen(),
    PlanScreen(),
    ProgressScreen(),
    AccountScreen(),
  ];

  final Set<int> _visitedTabs = <int>{0};

  @override
  void initState() {
    super.initState();
    FlumeaNavigationController.index.addListener(_handleTabChanged);
  }

  void _handleTabChanged() {
    final selected = FlumeaNavigationController.index.value
        .clamp(0, _pages.length - 1)
        .toInt();
    if (_visitedTabs.add(selected) && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    FlumeaNavigationController.index.removeListener(_handleTabChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: FlumeaNavigationController.index,
      builder: (context, selectedIndex, _) {
        final safeIndex = selectedIndex.clamp(0, _pages.length - 1).toInt();
        return IndexedStack(
          index: safeIndex,
          children: List<Widget>.generate(
            _pages.length,
            (index) => _visitedTabs.contains(index)
                ? _pages[index]
                : const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
