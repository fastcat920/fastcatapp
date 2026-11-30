import 'package:fl_clash/models/common.dart';
import 'package:fl_clash/state.dart';

String? currentDiagnosticNodeName() {
  try {
    final controller = globalState.appController;
    final groups = controller.getCurrentGroups();
    final currentGroupName = controller.getCurrentGroupName()?.toString();
    final candidates = [
      ...groups.where((group) => group.name == currentGroupName),
      ...groups.where((group) => group.realNow.isNotEmpty),
    ];
    for (final group in candidates) {
      final selected = controller.getSelectedProxyName(group.name)?.toString();
      final candidate =
          selected?.isNotEmpty == true ? selected! : group.realNow;
      if (candidate.isEmpty) continue;
      final state = controller.getProxyCardState(candidate);
      return state.proxyName.isEmpty ? candidate : state.proxyName;
    }
  } catch (_) {
    // Core groups may still be synchronizing immediately after connect.
  }
  return null;
}
