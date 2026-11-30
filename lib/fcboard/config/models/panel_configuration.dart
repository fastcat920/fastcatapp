import 'config_entry.dart';

/// Business endpoints for the single FCboard backend.
class PanelConfiguration {
  static const configKey = 'fcboard';
  final List<ConfigEntry> entries;

  const PanelConfiguration(this.entries);

  // Older signed configurations stored FCboard routes under legacy keys.
  // These aliases only identify endpoint lists. They never select an adapter.
  static List<dynamic> rawEntries(Object? json) {
    if (json is! Map) return const [];
    final entries = json[configKey] ?? json['v2board'] ?? json['xboard'];
    return entries is List ? entries : const [];
  }

  factory PanelConfiguration.fromJson(Map<String, dynamic> json) =>
      PanelConfiguration(
        rawEntries(json)
            .map((item) => ConfigEntry.fromJson(item as Map<String, dynamic>))
            .toList(),
      );

  String? get firstUrl => entries.isEmpty ? null : entries.first.url;

  Map<String, dynamic> toJson() => {
        configKey: entries.map((entry) => entry.toJson()).toList(),
      };
}
