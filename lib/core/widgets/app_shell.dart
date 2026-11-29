import 'package:flutter/material.dart';

import 'package:velora_app/core/widgets/gradient_background.dart';
import 'package:velora_app/core/widgets/v_bottom_nav.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.child,
    required this.navIndex,
    required this.onNavTap,
    this.floatingActionButton,
    this.bottomBar,
  });

  final Widget child;
  final int navIndex;
  final ValueChanged<int> onNavTap;
  final Widget? floatingActionButton;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: GradientBackground(child: child),
      bottomSheet: bottomBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: VBottomNav(currentIndex: navIndex, onTap: onNavTap),
    );
  }
}
