import 'package:flutter/material.dart';
import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';

/// Keep the route subtree in the same slot when a window folds or resizes.
class AdaptiveNavigationFrame extends StatelessWidget {
  const AdaptiveNavigationFrame({
    super.key,
    required this.sideNavigation,
    required this.bottomNavigation,
    required this.child,
    this.hideNavigation = false,
    this.bottomOnly = false,
    this.extendBody = false,
  });

  final Widget sideNavigation;
  final Widget bottomNavigation;
  final Widget child;
  final bool hideNavigation;
  final bool bottomOnly;
  final bool extendBody;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final side = !bottomOnly && constraints.maxWidth >= 600;
      return Scaffold(
        extendBody: extendBody && !side && !hideNavigation,
        body: Row(
          children: [
            if (!hideNavigation && side)
              SafeArea(right: false, child: sideNavigation)
            else
              const SizedBox.shrink(),
            Expanded(
              child: AndroidNavigationOverlap(
                bottom: AndroidHandheldLayout.enabled &&
                        extendBody &&
                        !side &&
                        !hideNavigation
                    ? AndroidHandheldLayout.navigationSpace(
                            MediaQuery.textScalerOf(context)) +
                        MediaQuery.viewPaddingOf(context).bottom
                    : 0,
                child: SafeArea(top: false, bottom: false, child: child),
              ),
            ),
          ],
        ),
        bottomNavigationBar: hideNavigation || side ? null : bottomNavigation,
      );
    });
  }
}
