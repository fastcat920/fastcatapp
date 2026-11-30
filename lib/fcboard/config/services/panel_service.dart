import '../models/config_entry.dart';
import '../models/panel_configuration.dart';

class PanelService {
  final PanelConfiguration _config;

  PanelService(this._config);

  List<ConfigEntry> getPanels() => _config.entries;

  String? getFirstPanelUrl() => _config.firstUrl;

  Map<String, dynamic> getPanelStats() =>
      {'totalPanels': _config.entries.length};
}
