import 'package:fl_clash/fcboard/features/shared/styles/font_weights.dart';
import 'package:flutter/material.dart';

class HomeBrandTitle extends StatelessWidget {
  const HomeBrandTitle({
    super.key,
    required this.brandName,
    required this.badgeLabel,
    required this.badgeIcon,
    required this.badgeDetail,
    required this.badgeForeground,
    required this.badgeBackground,
    required this.badgeBorder,
  });

  final String brandName;
  final String? badgeLabel;
  final IconData badgeIcon;
  final String badgeDetail;
  final Color badgeForeground, badgeBackground, badgeBorder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = badgeLabel;
    return LayoutBuilder(builder: (context, constraints) {
      if (label != null && constraints.maxWidth < 110) {
        return Tooltip(
          message: '$label — $badgeDetail',
          triggerMode: TooltipTriggerMode.tap,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Flexible(
                child: Image.asset('assets/images/icon.png',
                    width: 30, height: 30)),
            const SizedBox(width: 6),
            Icon(badgeIcon, size: 16, color: badgeForeground),
          ]),
        );
      }
      return Row(mainAxisSize: MainAxisSize.min, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset('assets/images/icon.png', width: 30, height: 30),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Text(brandName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: XbFontWeight.bold)),
        ),
        if (label != null) ...[
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * .52),
            child: Tooltip(
              message: badgeDetail,
              triggerMode: TooltipTriggerMode.tap,
              preferBelow: false,
              showDuration: const Duration(seconds: 6),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                      color: badgeBackground,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: badgeBorder)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(badgeIcon, size: 12, color: badgeForeground),
                    const SizedBox(width: 4),
                    Flexible(
                        child: Text(label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                                color: badgeForeground,
                                fontWeight: XbFontWeight.bold))),
                  ]),
                ),
              ),
            ),
          ),
        ],
      ]);
    });
  }
}
