import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/fcboard/features/diagnostics/pages/net_check_page.dart';
import 'package:fl_clash/fcboard/features/shared/widgets/connection_health_dialog.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';
import 'package:flutter/material.dart';

class DiagnosticsCenterPage extends StatelessWidget {
  const DiagnosticsCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: FastCatPageScaffold(
        backgroundColor: XbUiTokens.pageBackground(context),
        appBar: AppBar(
          title: Text(l10n.fcboardDiagnosticsCenter),
          backgroundColor: XbUiTokens.pageBackground(context),
          surfaceTintColor: Colors.transparent,
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.network_check_outlined),
                text: l10n.fcboardDiagnosticNetworkConnectivity,
              ),
              Tab(
                icon: const Icon(Icons.health_and_safety_outlined),
                text: l10n.fcboardDiagnosticServiceStatus,
              ),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: const TabBarView(
              children: [
                NetCheckPage(showVpnStatus: false),
                ConnectionHealthView(showHeader: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
