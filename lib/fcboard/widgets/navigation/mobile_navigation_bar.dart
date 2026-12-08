import 'dart:ui' as ui;

import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'support_unread_badge.dart';
import 'package:fl_clash/fcboard/features/shared/styles/font_weights.dart';
import 'package:flutter/material.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/fcboard/features/update_check/providers/update_check_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 移动端底部导航栏
class MobileNavigationBar extends ConsumerWidget {
  final int selectedIndex;
  final Function(int) onDestinationSelected;

  const MobileNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final hasUpdate = ref.watch(
      updateCheckProvider.select((state) => state.hasUpdate),
    );

    final items = Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _MobileNavItem(
          index: 0,
          selectedIndex: selectedIndex,
          icon: Icons.home_outlined,
          selectedIcon: Icons.home,
          label: appLocalizations.fcboardHome,
          onTap: onDestinationSelected,
        ),
        _MobileNavItem(
          index: 1,
          selectedIndex: selectedIndex,
          icon: Icons.shopping_bag_outlined,
          selectedIcon: Icons.shopping_bag,
          label: appLocalizations.fcboardPlans,
          onTap: onDestinationSelected,
        ),
        _MobileNavItem(
          index: 2,
          selectedIndex: selectedIndex,
          icon: Icons.group_add_outlined,
          selectedIcon: Icons.group_add,
          label: appLocalizations.invite,
          onTap: onDestinationSelected,
        ),
        _MobileNavItem(
          index: 3,
          selectedIndex: selectedIndex,
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
          label: appLocalizations.fcboardMine,
          showBadge: hasUpdate,
          onTap: onDestinationSelected,
        ),
      ],
    );
    if (AndroidHandheldLayout.enabled) {
      return Stack(children: [
        const Positioned.fill(
            child: AndroidNavigationGlass(denseEdge: Alignment.bottomCenter)),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                16,
                AndroidHandheldLayout.navigationTopGap,
                16,
                AndroidHandheldLayout.navigationBottomGap),
            child: Align(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                    maxWidth: AndroidHandheldLayout.navigationWidth),
                child: Material(
                  color: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  shadowColor: colorScheme.shadow.withValues(alpha: 0.3),
                  elevation: 3,
                  shape: StadiumBorder(
                      side: BorderSide(
                          color: colorScheme.outlineVariant
                              .withValues(alpha: 0.55))),
                  clipBehavior: Clip.antiAlias,
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      height: AndroidHandheldLayout.navigationHeight(
                          MediaQuery.textScalerOf(context)),
                      padding: const EdgeInsets.all(4),
                      color: colorScheme.surfaceContainerLow
                          .withValues(alpha: isDark ? .90 : .85),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AnimatedAlign(
                            alignment: AlignmentDirectional(
                                -1.0 + 2 * selectedIndex / 3, 0),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            child: FractionallySizedBox(
                              widthFactor: .25,
                              heightFactor: 1,
                              child: DecoratedBox(
                                decoration: ShapeDecoration(
                                  shape: const StadiumBorder(),
                                  color: colorScheme.onSurface
                                      .withValues(alpha: isDark ? .15 : .08),
                                ),
                              ),
                            ),
                          ),
                          Material(
                              type: MaterialType.transparency, child: items),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]);
    }
    return Material(
      color: isDark ? colorScheme.surface : Colors.white,
      child: Container(
        height: 68 + MediaQuery.paddingOf(context).bottom,
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        decoration: isDark
            ? null
            : const BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Color(0xFFEEF0F4),
                    width: 1,
                  ),
                ),
              ),
        child: items,
      ),
    );
  }
}

class _MobileNavItem extends StatelessWidget {
  const _MobileNavItem({
    required this.index,
    required this.selectedIndex,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.onTap,
    this.showBadge = false,
  });

  final int index;
  final int selectedIndex;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Function(int) onTap;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final isSelected = index == selectedIndex;
    final handheld = AndroidHandheldLayout.enabled;

    return Expanded(
      child: Semantics(
        selected: isSelected,
        child: InkWell(
          onTap: () => onTap(index),
          customBorder: handheld ? const StadiumBorder() : null,
          borderRadius: handheld ? null : BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: handheld ? 0 : 6),
            child: Column(
              mainAxisSize: handheld ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(
                          horizontal: 7, vertical: handheld ? 2 : 7),
                      decoration: BoxDecoration(
                        color: isSelected && !handheld
                            ? colorScheme.primary
                                .withValues(alpha: isDark ? 0.22 : 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: SupportUnreadBadge(
                        enabled: index == 3,
                        child: Icon(
                          isSelected ? selectedIcon : icon,
                          color: isSelected
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                          size: 22,
                        ),
                      ),
                    ),
                    if (showBadge)
                      Positioned(
                        top: -1,
                        right: -1,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  isDark ? colorScheme.surface : Colors.white,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    height: AndroidHandheldLayout.enabled ? 1.2 : null,
                    fontWeight:
                        isSelected ? XbFontWeight.semibold : FontWeight.normal,
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
