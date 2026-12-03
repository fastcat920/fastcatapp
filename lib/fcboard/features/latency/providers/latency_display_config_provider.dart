import 'package:fl_clash/fcboard/config/fcboard_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LatencyDisplayConfig {
  const LatencyDisplayConfig({
    required this.displayNumber,
    required this.discountPercent,
  });

  final bool displayNumber;
  final int discountPercent;
}

final latencyDisplayConfigProvider =
    StreamProvider<LatencyDisplayConfig>((ref) async* {
  LatencyDisplayConfig current() => LatencyDisplayConfig(
        displayNumber: FCboardConfig.latencyDisplayNumber,
        discountPercent: FCboardConfig.latencyDisplayDiscountPercent,
      );

  yield current();
  if (!FCboardConfig.isInitialized) return;
  await for (final _ in FCboardConfig.configChangeStream) {
    yield current();
  }
});

int? applyLatencyDisplayDiscount(int? delay, int discountPercent) {
  if (delay == null || delay <= 0) return delay;
  final discount = discountPercent.clamp(0, 90).toInt();
  if (discount == 0) return delay;
  final adjusted = delay * (100 - discount) ~/ 100;
  return adjusted < 1 ? 1 : adjusted;
}
