import 'package:fl_clash/models/config.dart';

/// Display preferences and inactive selections do not change a running tunnel.
bool appExclusionRulesChanged(AccessControl before, AccessControl after) {
  if (before.enable != after.enable) return true;
  if (!before.enable && !after.enable) return false;
  if (before.mode != after.mode) return true;
  final oldNames = before.currentList.toSet();
  final newNames = after.currentList.toSet();
  return oldNames.length != newNames.length || !oldNames.containsAll(newNames);
}
