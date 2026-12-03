import 'package:flutter/material.dart';

import 'app_typography.dart';

enum AppDialogSize {
  confirmation(400, 24),
  form(480, 16),
  reading(560, 16);

  const AppDialogSize(this.width, this.margin);
  final double width;
  final double margin;
}

class AppDialogSurface extends StatelessWidget {
  final AppDialogSize size;
  final Widget? icon;
  final Widget title;
  final Widget? content;
  final List<Widget>? actions;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsetsGeometry? actionsPadding;
  final ShapeBorder? shape;
  final Color? backgroundColor;
  final bool scrollable;

  const AppDialogSurface({
    super.key,
    this.size = AppDialogSize.confirmation,
    this.icon,
    required this.title,
    this.content,
    this.actions,
    this.contentPadding,
    this.actionsPadding,
    this.shape,
    this.backgroundColor,
    this.scrollable = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppDialogButtons(
      child: AlertDialog(
        constraints: BoxConstraints.tightFor(width: size.width),
        insetPadding:
            EdgeInsets.symmetric(horizontal: size.margin, vertical: 20),
        shape: shape,
        backgroundColor: backgroundColor,
        titleTextStyle:
            appDialogTitleStyle.copyWith(color: theme.colorScheme.onSurface),
        contentTextStyle: appDialogContentStyle.copyWith(
            color: theme.colorScheme.onSurfaceVariant),
        icon: icon,
        title: title,
        content: content,
        actions: actions,
        actionsPadding:
            actionsPadding ?? const EdgeInsets.fromLTRB(20, 0, 20, 20),
        contentPadding: contentPadding,
        actionsOverflowButtonSpacing: 8,
        scrollable: scrollable,
      ),
    );
  }
}

class AppDialogButtons extends StatelessWidget {
  const AppDialogButtons({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final metrics = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
      textStyle: WidgetStatePropertyAll(theme.textTheme.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      )),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      )),
    );
    return Theme(
      data: theme.copyWith(
        filledButtonTheme: FilledButtonThemeData(
            style: metrics.merge(theme.filledButtonTheme.style)),
        outlinedButtonTheme: OutlinedButtonThemeData(
            style: metrics.merge(theme.outlinedButtonTheme.style)),
        textButtonTheme: TextButtonThemeData(
            style: metrics.merge(theme.textButtonTheme.style)),
      ),
      child: child,
    );
  }
}
