import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/widgets.dart';

class OperatorShell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const OperatorShell({super.key, required this.shell});

  static const _items = [
    NavItem(Icons.dashboard_outlined, Icons.dashboard_rounded, 'Today'),
    NavItem(Icons.assignment_outlined, Icons.assignment_rounded, 'Jobs'),
    NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: shell,
      bottomNavigationBar: CustomBottomNavigation(
        currentIndex: shell.currentIndex,
        items: _items,
        onTap: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}
