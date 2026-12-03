import 'package:flutter/material.dart';
import 'ui_tokens.dart';

InputDecorationThemeData accountFieldTheme(BuildContext context, {double radius = 14}) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color, width: width));
  final normal = border(theme.brightness == Brightness.dark
      ? colors.outline : XbUiTokens.cardBorderLight);
  return InputDecorationThemeData(
    filled: true,
    fillColor: theme.brightness == Brightness.dark
        ? colors.surfaceContainerLow : XbUiTokens.inputFillLight,
    border: normal,
    enabledBorder: normal,
    focusedBorder: border(colors.primary, 1.5),
    errorBorder: border(colors.error),
    focusedErrorBorder: border(colors.error, 1.5),
    errorMaxLines: 3,
  );
}
