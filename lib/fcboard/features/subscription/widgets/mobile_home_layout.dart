import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Keeps the cards aligned with other mobile pages while distributing only
/// vertical space. A short viewport scrolls instead of shrinking tap targets.
class MobileHomeLayout extends StatefulWidget {
  const MobileHomeLayout({
    super.key,
    this.scrollInsets = EdgeInsets.zero,
    required this.information,
    required this.connection,
    required this.nodeSelector,
    required this.informationHeight,
    required this.connectionHeight,
    required this.nodeHeight,
  });

  final EdgeInsets scrollInsets;
  final Widget information;
  final Widget connection;
  final Widget nodeSelector;
  final double informationHeight;
  final double connectionHeight;
  final double nodeHeight;

  @override
  State<MobileHomeLayout> createState() => _MobileHomeLayoutState();
}

class _MobileHomeLayoutState extends State<MobileHomeLayout> {
  final _informationKey = GlobalKey();
  final _connectionKey = GlobalKey();
  final _nodeKey = GlobalKey();

  double get informationHeight => widget.informationHeight;
  double get connectionHeight => widget.connectionHeight;
  double get nodeHeight => widget.nodeHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      // Use the body width, including split-window constraints, rather than
      // identifying a tablet or assuming a particular screen orientation.
      final availableHeight =
          constraints.maxHeight - widget.scrollInsets.vertical;
      if (constraints.maxWidth >= 720 && availableHeight >= 480) {
        final minimumHeight = math.max(
              informationHeight + nodeHeight + 24,
              connectionHeight,
            ) +
            48;
        return SingleChildScrollView(
          padding: widget.scrollInsets,
          child: SizedBox(
            height: math.max(availableHeight, minimumHeight),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Center(
                      child: SizedBox(
                          height: connectionHeight,
                          child: KeyedSubtree(
                              key: _connectionKey, child: widget.connection)),
                    ),
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                            height: informationHeight,
                            child: KeyedSubtree(
                                key: _informationKey,
                                child: widget.information)),
                        const SizedBox(height: 24),
                        SizedBox(
                            height: nodeHeight,
                            child: KeyedSubtree(
                                key: _nodeKey, child: widget.nodeSelector)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      const topInset = 12.0;
      const bottomInset = 24.0;
      const minimumGap = 24.0;
      final minimumHeight = topInset +
          informationHeight +
          minimumGap * 2 +
          connectionHeight +
          nodeHeight +
          bottomInset;
      return SingleChildScrollView(
        padding: widget.scrollInsets,
        child: SizedBox(
          height: math.max(availableHeight, minimumHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                    height: informationHeight,
                    child: KeyedSubtree(
                        key: _informationKey, child: widget.information)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: minimumGap),
                    child: Center(
                      child: SizedBox(
                          height: connectionHeight,
                          child: KeyedSubtree(
                              key: _connectionKey, child: widget.connection)),
                    ),
                  ),
                ),
                SizedBox(
                    height: nodeHeight,
                    child: KeyedSubtree(
                        key: _nodeKey, child: widget.nodeSelector)),
              ],
            ),
          ),
        ),
      );
    });
  }
}
