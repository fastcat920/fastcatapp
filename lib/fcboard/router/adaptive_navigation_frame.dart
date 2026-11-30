import 'package:flutter/material.dart';

/// Keep the route subtree in the same slot when a window folds or resizes.
class AdaptiveNavigationFrame extends StatelessWidget {
  const AdaptiveNavigationFrame({
    super.key,
    required this.sideNavigation,
    required this.bottomNavigation,
    required this.child,
    this.hideNavigation = false,
  });

  final Widget sideNavigation;
  final Widget bottomNavigation;
  final Widget child;
  final bool hideNavigation;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final side = constraints.maxWidth >= 600;
      return Scaffold(
        body: Row(
          children: [
            if (!hideNavigation && side)
              SafeArea(right: false, child: sideNavigation)
            else
              const SizedBox.shrink(),
            Expanded(
              child: SafeArea(top: false, bottom: false, child: child),
            ),
          ],
        ),
        bottomNavigationBar: hideNavigation || side ? null : bottomNavigation,
      );
    });
  }
}
