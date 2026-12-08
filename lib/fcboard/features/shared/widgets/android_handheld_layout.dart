import 'dart:math' as math;
import 'dart:ui' show Display, ImageFilter;

import 'package:fl_clash/common/system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract final class AndroidHandheldLayout {
  static bool get enabled =>
      defaultTargetPlatform == TargetPlatform.android && !system.isTV;

  static const contentWidth = 760.0;
  static const navigationWidth = 440.0;
  static const edgeTintMinOpacity = 0.0;
  static const edgeTintMaxOpacity = 0.70;
  static const navigationBottomGap = 2.0;
  static const navigationTopGap = 4.0;

  // Read at the route boundary, before its Scaffold consumes the status bar.
  // The enclosing navigation Scaffold reports the measured capsule and system
  // inset together as bottom padding when its body extends underneath.
  static EdgeInsets rootScrollInsets(BuildContext context) {
    if (!enabled) return EdgeInsets.zero;
    final padding = MediaQuery.paddingOf(context);
    return EdgeInsets.only(
      top: padding.top +
          (AppBarTheme.of(context).toolbarHeight ?? kToolbarHeight),
      bottom: math.max(
        padding.bottom,
        navigationSpace(MediaQuery.textScalerOf(context)) +
            MediaQuery.viewPaddingOf(context).bottom,
      ),
    );
  }

  static bool locksPortrait(Display display) =>
      display.size.shortestSide / display.devicePixelRatio < 600;

  static double navigationHeight(TextScaler scaler) =>
      math.max(60.0, 42.0 + (scaler.scale(11) * 1.2).ceilToDouble());

  static double navigationSpace(TextScaler scaler) =>
      navigationHeight(scaler) + navigationTopGap + navigationBottomGap;
}

/// Constrain the content, leaving the Scaffold background, scroll-edge color
/// and system bars full width. Dialogs, scanners and web views own their layout.
class AndroidNavigationOverlap extends InheritedWidget {
  const AndroidNavigationOverlap({
    super.key,
    required this.bottom,
    required super.child,
  });

  final double bottom;

  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<AndroidNavigationOverlap>()
          ?.bottom ??
      0;

  @override
  bool updateShouldNotify(AndroidNavigationOverlap oldWidget) =>
      bottom != oldWidget.bottom;
}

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
    final overlap =
        handheld && !rootPage && MediaQuery.viewInsetsOf(context).bottom == 0
            ? AndroidNavigationOverlap.of(context)
            : 0.0;
    return Padding(
      padding: EdgeInsets.only(bottom: overlap),
      child: Scaffold(
        extendBodyBehindAppBar: handheld && rootPage && bar is AppBar,
        backgroundColor: backgroundColor,
        appBar: handheld && bar is AppBar ? _HandheldRootBar(source: bar) : bar,
        body: handheld ? _pageWidth(body) : body,
        bottomNavigationBar: handheld && bottomNavigationBar != null
            ? _pageWidth(bottomNavigationBar!, heightFactor: 1)
            : bottomNavigationBar,
      ),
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

class _HandheldRootBar extends StatefulWidget implements PreferredSizeWidget {
  const _HandheldRootBar({required this.source});

  final AppBar source;

  @override
  Size get preferredSize => source.preferredSize;

  @override
  State<_HandheldRootBar> createState() => _HandheldRootBarState();
}

class _HandheldRootBarState extends State<_HandheldRootBar> {
  ScrollNotificationObserverState? _observer;
  double _progress = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final observer = ScrollNotificationObserver.maybeOf(context);
    if (_observer == observer) return;
    _observer?.removeListener(_updateTint);
    _observer = observer;
    observer?.addListener(_updateTint);
  }

  void _updateTint(ScrollNotification event) {
    if (event.depth != 0 || event.metrics.axis != Axis.vertical) return;
    final next = (event.metrics.extentBefore / 48).clamp(0.0, 1.0);
    if (next != _progress) setState(() => _progress = next);
  }

  @override
  void dispose() {
    _observer?.removeListener(_updateTint);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final theme = Theme.of(context);
    return LayoutBuilder(builder: (context, constraints) {
      final gutter = math.max(
          0.0, (constraints.maxWidth - AndroidHandheldLayout.contentWidth) / 2);
      final hasBack = source.automaticallyImplyLeading &&
          (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);
      return AppBar(
        toolbarHeight: source.toolbarHeight,
        bottom: source.bottom,
        title: source.title,
        centerTitle: false,
        automaticallyImplyLeading: source.automaticallyImplyLeading,
        leading: source.leading ??
            (hasBack
                ? Padding(
                    padding: EdgeInsetsDirectional.only(start: gutter),
                    child: const BackButton(),
                  )
                : null),
        leadingWidth:
            source.leadingWidth ?? (hasBack ? gutter + kToolbarHeight : null),
        iconTheme: source.iconTheme,
        actionsIconTheme: source.actionsIconTheme,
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
        backgroundColor: Colors.transparent,
        flexibleSpace: _progress == 0
            ? null
            : AndroidNavigationGlass(
                denseEdge: Alignment.topCenter, progress: _progress),
      );
    });
  }
}

class AndroidNavigationGlass extends StatelessWidget {
  const AndroidNavigationGlass(
      {super.key, required this.denseEdge, this.progress = 1});

  final Alignment denseEdge;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final sigma = 50.0 * progress;
    return IgnorePointer(
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: CustomPaint(
            painter: _ScrollEdgePainter(
                Theme.of(context).colorScheme.surface, progress, denseEdge),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _ScrollEdgePainter extends CustomPainter {
  const _ScrollEdgePainter(this.surface, this.progress, this.denseEdge);

  final Color surface;
  final double progress;
  final Alignment denseEdge;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    // Mask only the sampled backdrop so the lighter tint still looks frosted.
    const stops = [0.0, .22, .54, 1.0];
    final blurMask = LinearGradient(
      begin: -denseEdge,
      end: denseEdge,
      colors: [
        Colors.white.withValues(alpha: 0),
        Colors.white.withValues(alpha: .32 * progress),
        Colors.white.withValues(alpha: .85 * progress),
        Colors.white.withValues(alpha: progress),
      ],
      stops: stops,
    );
    canvas.drawRect(
      bounds,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = blurMask.createShader(bounds),
    );
    final tint = LinearGradient(
      begin: -denseEdge,
      end: denseEdge,
      colors: [
        surface.withValues(
            alpha: AndroidHandheldLayout.edgeTintMinOpacity * progress),
        surface.withValues(alpha: .24 * progress),
        surface.withValues(alpha: .64 * progress),
        surface.withValues(
            alpha: AndroidHandheldLayout.edgeTintMaxOpacity * progress),
      ],
      stops: stops,
    );
    canvas.drawRect(bounds, Paint()..shader = tint.createShader(bounds));
  }

  @override
  bool shouldRepaint(_ScrollEdgePainter old) =>
      old.surface != surface ||
      old.progress != progress ||
      old.denseEdge != denseEdge;
}
