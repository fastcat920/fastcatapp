import 'dart:ui' show FlutterView;

import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The active display can change when a foldable moves between screens, even
/// when the app window itself stays narrow in split-screen.
class AndroidRotationPolicy extends StatefulWidget {
  const AndroidRotationPolicy({super.key, required this.child});
  final Widget child;

  @override
  State<AndroidRotationPolicy> createState() => _AndroidRotationPolicyState();
}

class _AndroidRotationPolicyState extends State<AndroidRotationPolicy>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  FlutterView? _view;
  bool? _portraitLocked;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _view = View.maybeOf(context);
    _updateOrientation();
  }

  @override
  void didChangeMetrics() => _updateOrientation();

  void _updateOrientation() {
    final display = _view?.display;
    if (display == null || display.size.isEmpty) return;
    final lock = AndroidHandheldLayout.locksPortrait(display);
    if (_portraitLocked == lock) return;
    _portraitLocked = lock;
    SystemChrome.setPreferredOrientations(
      lock ? const [DeviceOrientation.portraitUp] : const [],
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _updateOrientation();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
