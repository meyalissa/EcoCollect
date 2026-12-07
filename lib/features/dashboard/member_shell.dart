import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/widgets.dart';

/// Hosts the five member tabs and the floating bottom navigation.
class MemberShell extends StatelessWidget {
  final StatefulNavigationShell shell;
  const MemberShell({super.key, required this.shell});

  static const _items = [
    NavItem(Icons.home_outlined, Icons.home_rounded, 'Home'),
    NavItem(Icons.explore_outlined, Icons.explore_rounded, 'Explore'),
    NavItem(Icons.local_shipping_outlined, Icons.local_shipping_rounded,
        'Collection'),
    NavItem(Icons.card_giftcard_outlined, Icons.card_giftcard_rounded,
        'Rewards'),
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

/// Bottom padding so tab content clears the floating navigation bar.
const kNavClearance = 110.0;
