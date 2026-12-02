import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/widgets/floating_nav_bar.dart';
import 'package:velora_app/core/widgets/gradient_background.dart';

/// The shared shell for the four tab screens.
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
    final velora = Theme.of(context).velora;

    return Scaffold(
      extendBody: true,
      backgroundColor: velora.canvasTop,
      body: AppCanvas(child: child),
      floatingActionButton: floatingActionButton,
      bottomSheet: bottomBar,
      bottomNavigationBar: FloatingNavBar(
        currentIndex: navIndex,
        onTap: onNavTap,
      ),
    );
  }
}
