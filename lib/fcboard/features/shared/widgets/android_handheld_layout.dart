import 'dart:math' as math;
import 'dart:ui' show Display;

import 'package:fl_clash/common/system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class AndroidHandheldLayout {
  static bool get enabled =>
      defaultTargetPlatform == TargetPlatform.android && !system.isTV;

  static const contentWidth = 760.0;
  static const navigationWidth = 440.0;
  static const navigationBottomGap = 8.0;
  static const navigationTopGap = 4.0;

  static bool locksPortrait(Display display) =>
      display.size.shortestSide / display.devicePixelRatio < 600;

  static double navigationHeight(TextScaler scaler) =>
      math.max(64.0, 50.0 + (scaler.scale(11) * 1.2).ceilToDouble());

  static double navigationSpace(TextScaler scaler) =>
      navigationHeight(scaler) + navigationTopGap + navigationBottomGap;
}

/// Constrain the content, leaving the Scaffold background, scroll-edge color
/// and system bars full width. Dialogs, scanners and web views own their layout.
class FastCatPageScaffold extends StatelessWidget {
  const FastCatPageScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.backgroundColor,
    this.bottomNavigationBar,
    this.rootPage = false,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar;
  final bool rootPage;

  @override
  Widget build(BuildContext context) {
    final handheld = AndroidHandheldLayout.enabled;
    final bar = appBar;
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: handheld && rootPage && bar is AppBar
          ? _HandheldRootBar(source: bar)
          : bar,
      body: handheld ? _pageWidth(body) : body,
      bottomNavigationBar: handheld && bottomNavigationBar != null
          ? _pageWidth(bottomNavigationBar!, heightFactor: 1)
          : bottomNavigationBar,
    );
  }

  Widget _pageWidth(Widget child, {double? heightFactor}) => Align(
        alignment: Alignment.topCenter,
        heightFactor: heightFactor,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
              maxWidth: AndroidHandheldLayout.contentWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      );
}

class _HandheldRootBar extends StatelessWidget implements PreferredSizeWidget {
  const _HandheldRootBar({required this.source});

  final AppBar source;

  @override
  Size get preferredSize => source.preferredSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(builder: (context, constraints) {
      final gutter = math.max(
          0.0, (constraints.maxWidth - AndroidHandheldLayout.contentWidth) / 2);
      final hasBack = source.automaticallyImplyLeading &&
          (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);
      return AppBar(
        title: source.title,
        centerTitle: false,
        automaticallyImplyLeading: false,
        leading: hasBack
            ? Padding(
                padding: EdgeInsetsDirectional.only(start: gutter),
                child: const BackButton(),
              )
            : null,
        leadingWidth: hasBack ? gutter + kToolbarHeight : null,
        titleSpacing: (hasBack ? 0 : gutter) + (source.titleSpacing ?? 16),
        actions: source.actions,
        actionsPadding: EdgeInsetsDirectional.only(end: gutter),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: theme.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
                .copyWith(statusBarColor: Colors.transparent)
            : SystemUiOverlayStyle.dark
                .copyWith(statusBarColor: Colors.transparent),
        backgroundColor: WidgetStateColor.resolveWith((states) =>
            states.contains(WidgetState.scrolledUnder)
                ? theme.colorScheme.surfaceContainerHigh.withValues(alpha: 0.92)
                : Colors.transparent),
      );
    });
  }
}
