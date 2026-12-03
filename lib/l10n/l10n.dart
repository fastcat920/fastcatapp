// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class AppLocalizations {
  AppLocalizations();

  static AppLocalizations? _current;

  static AppLocalizations get current {
    assert(
      _current != null,
      'No instance of AppLocalizations was loaded. Try to initialize the AppLocalizations delegate before accessing AppLocalizations.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<AppLocalizations> load(Locale locale) {
    final name =
        (locale.countryCode?.isEmpty ?? false)
            ? locale.languageCode
            : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = AppLocalizations();
      AppLocalizations._current = instance;

      return instance;
    });
  }

  static AppLocalizations of(BuildContext context) {
    final instance = AppLocalizations.maybeOf(context);
    assert(
      instance != null,
      'No instance of AppLocalizations present in the widget tree. Did you add AppLocalizations.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static AppLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  /// `TUN authorization was cancelled.`
  String get tunAuthorizationCancelled {
    return Intl.message(
      'TUN authorization was cancelled.',
      name: 'tunAuthorizationCancelled',
      desc: '',
      args: [],
    );
  }

  /// `TUN requires sudo and the libcap tools.`
  String get tunToolsMissing {
    return Intl.message(
      'TUN requires sudo and the libcap tools.',
      name: 'tunToolsMissing',
      desc: '',
      args: [],
    );
  }

  /// `The core is on a read-only filesystem. TUN permissions could not be applied.`
  String get tunReadOnly {
    return Intl.message(
      'The core is on a read-only filesystem. TUN permissions could not be applied.',
      name: 'tunReadOnly',
      desc: '',
      args: [],
    );
  }

  /// `System policy blocked TUN authorization.`
  String get tunSystemDenied {
    return Intl.message(
      'System policy blocked TUN authorization.',
      name: 'tunSystemDenied',
      desc: '',
      args: [],
    );
  }

  /// `The restarted core still lacks TUN privileges.`
  String get tunPrivilegesIneffective {
    return Intl.message(
      'The restarted core still lacks TUN privileges.',
      name: 'tunPrivilegesIneffective',
      desc: '',
      args: [],
    );
  }

  /// `Administrator approval is required the first time you enable TUN.`
  String get macTunFirstAuthorization {
    return Intl.message(
      'Administrator approval is required the first time you enable TUN.',
      name: 'macTunFirstAuthorization',
      desc: '',
      args: [],
    );
  }

  /// `TUN permission setup failed.`
  String get tunSetupFailed {
    return Intl.message(
      'TUN permission setup failed.',
      name: 'tunSetupFailed',
      desc: '',
      args: [],
    );
  }

  /// `Authorize TUN`
  String get desktopTunAuthorize {
    return Intl.message(
      'Authorize TUN',
      name: 'desktopTunAuthorize',
      desc: '',
      args: [],
    );
  }

  /// `Open the TUN switch on the home screen and select “Authorize TUN”.`
  String get desktopTunAuthorizeHint {
    return Intl.message(
      'Open the TUN switch on the home screen and select “Authorize TUN”.',
      name: 'desktopTunAuthorizeHint',
      desc: '',
      args: [],
    );
  }

  /// `TUN requires administrator authorization`
  String get windowsTunAuthorization {
    return Intl.message(
      'TUN requires administrator authorization',
      name: 'windowsTunAuthorization',
      desc: '',
      args: [],
    );
  }

  /// `The test route uses the TUN interface`
  String get desktopTunRouteSelected {
    return Intl.message(
      'The test route uses the TUN interface',
      name: 'desktopTunRouteSelected',
      desc: '',
      args: [],
    );
  }

  /// `The test route uses another interface`
  String get desktopTunRouteOther {
    return Intl.message(
      'The test route uses another interface',
      name: 'desktopTunRouteOther',
      desc: '',
      args: [],
    );
  }

  /// `TUN adapter is not up`
  String get windowsTunAdapterDown {
    return Intl.message(
      'TUN adapter is not up',
      name: 'windowsTunAdapterDown',
      desc: '',
      args: [],
    );
  }

  /// `Could not verify the test route`
  String get desktopTunRouteUnknown {
    return Intl.message(
      'Could not verify the test route',
      name: 'desktopTunRouteUnknown',
      desc: '',
      args: [],
    );
  }

  /// `This node is unavailable in the requested mode. Select another node and try again.`
  String get fcboardModeNodeUnavailable {
    return Intl.message(
      'This node is unavailable in the requested mode. Select another node and try again.',
      name: 'fcboardModeNodeUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Node selection was not applied. Please select the node again.`
  String get fcboardProxySelectionFailed {
    return Intl.message(
      'Node selection was not applied. Please select the node again.',
      name: 'fcboardProxySelectionFailed',
      desc: '',
      args: [],
    );
  }

  /// `TUN repair failed: Helper is unavailable or authorization was denied. Please check permissions and Helper service status.`
  String get fcboardProxyRepairHelperFailed {
    return Intl.message(
      'TUN repair failed: Helper is unavailable or authorization was denied. Please check permissions and Helper service status.',
      name: 'fcboardProxyRepairHelperFailed',
      desc: '',
      args: [],
    );
  }

  /// `Download speed test`
  String get fcboardNetworkDiagnosticsDownloadSpeed {
    return Intl.message(
      'Download speed test',
      name: 'fcboardNetworkDiagnosticsDownloadSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Diagnostics include a download speed test through the current node and may use up to 100 MB of data in 10 seconds.`
  String get fcboardNetworkDiagnosticsDownloadTrafficNote {
    return Intl.message(
      'Diagnostics include a download speed test through the current node and may use up to 100 MB of data in 10 seconds.',
      name: 'fcboardNetworkDiagnosticsDownloadTrafficNote',
      desc: '',
      args: [],
    );
  }

  /// `Measuring download speed…`
  String get fcboardNetworkDiagnosticsDownloadRunning {
    return Intl.message(
      'Measuring download speed…',
      name: 'fcboardNetworkDiagnosticsDownloadRunning',
      desc: '',
      args: [],
    );
  }

  /// `Stop speed test`
  String get fcboardNetworkDiagnosticsDownloadCancel {
    return Intl.message(
      'Stop speed test',
      name: 'fcboardNetworkDiagnosticsDownloadCancel',
      desc: '',
      args: [],
    );
  }

  /// `Speed test stopped`
  String get fcboardNetworkDiagnosticsDownloadCancelled {
    return Intl.message(
      'Speed test stopped',
      name: 'fcboardNetworkDiagnosticsDownloadCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Skipped · No eligible proxy node`
  String get fcboardNetworkDiagnosticsDownloadNoNode {
    return Intl.message(
      'Skipped · No eligible proxy node',
      name: 'fcboardNetworkDiagnosticsDownloadNoNode',
      desc: '',
      args: [],
    );
  }

  /// `Could not measure download speed`
  String get fcboardNetworkDiagnosticsDownloadFailed {
    return Intl.message(
      'Could not measure download speed',
      name: 'fcboardNetworkDiagnosticsDownloadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Tested via system routing. VPN may affect the result.`
  String get fcboardNetworkDiagnosticsNativeRouteNote {
    return Intl.message(
      'Tested via system routing. VPN may affect the result.',
      name: 'fcboardNetworkDiagnosticsNativeRouteNote',
      desc: '',
      args: [],
    );
  }

  /// `Average download speed`
  String get fcboardNetworkDiagnosticsDownloadAverageSpeed {
    return Intl.message(
      'Average download speed',
      name: 'fcboardNetworkDiagnosticsDownloadAverageSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Sample duration`
  String get fcboardNetworkDiagnosticsDownloadSampleTime {
    return Intl.message(
      'Sample duration',
      name: 'fcboardNetworkDiagnosticsDownloadSampleTime',
      desc: '',
      args: [],
    );
  }

  /// `Total downloaded`
  String get fcboardNetworkDiagnosticsDownloadTotalBytes {
    return Intl.message(
      'Total downloaded',
      name: 'fcboardNetworkDiagnosticsDownloadTotalBytes',
      desc: '',
      args: [],
    );
  }

  /// `s`
  String get fcboardNetworkDiagnosticsDownloadSecondsUnit {
    return Intl.message(
      's',
      name: 'fcboardNetworkDiagnosticsDownloadSecondsUnit',
      desc: '',
      args: [],
    );
  }

  /// `Short sample`
  String get fcboardNetworkDiagnosticsDownloadShort {
    return Intl.message(
      'Short sample',
      name: 'fcboardNetworkDiagnosticsDownloadShort',
      desc: '',
      args: [],
    );
  }

  /// `Actual proxy route (via local proxy port)`
  String get fcboardNetworkDiagnosticsLocalProxy {
    return Intl.message(
      'Actual proxy route (via local proxy port)',
      name: 'fcboardNetworkDiagnosticsLocalProxy',
      desc: '',
      args: [],
    );
  }

  /// `The selected node passed, but the actual local proxy route failed. Check the active proxy group selection and try again.`
  String get fcboardNetworkDiagnosticsLocalProxyFailed {
    return Intl.message(
      'The selected node passed, but the actual local proxy route failed. Check the active proxy group selection and try again.',
      name: 'fcboardNetworkDiagnosticsLocalProxyFailed',
      desc: '',
      args: [],
    );
  }

  /// `Smart Routing`
  String get rule {
    return Intl.message('Smart Routing', name: 'rule', desc: '', args: []);
  }

  /// `Global Proxy`
  String get global {
    return Intl.message('Global Proxy', name: 'global', desc: '', args: []);
  }

  /// `Direct`
  String get direct {
    return Intl.message('Direct', name: 'direct', desc: '', args: []);
  }

  /// `Dashboard`
  String get dashboard {
    return Intl.message('Dashboard', name: 'dashboard', desc: '', args: []);
  }

  /// `Proxies`
  String get proxies {
    return Intl.message('Proxies', name: 'proxies', desc: '', args: []);
  }

  /// `Node Selection`
  String get nodeSelection {
    return Intl.message(
      'Node Selection',
      name: 'nodeSelection',
      desc: '',
      args: [],
    );
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `Profiles`
  String get profiles {
    return Intl.message('Profiles', name: 'profiles', desc: '', args: []);
  }

  /// `Tools`
  String get tools {
    return Intl.message('Tools', name: 'tools', desc: '', args: []);
  }

  /// `Logs`
  String get logs {
    return Intl.message('Logs', name: 'logs', desc: '', args: []);
  }

  /// `Log capture records`
  String get logsDesc {
    return Intl.message(
      'Log capture records',
      name: 'logsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Resources`
  String get resources {
    return Intl.message('Resources', name: 'resources', desc: '', args: []);
  }

  /// `External resource related info`
  String get resourcesDesc {
    return Intl.message(
      'External resource related info',
      name: 'resourcesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Traffic usage`
  String get trafficUsage {
    return Intl.message(
      'Traffic usage',
      name: 'trafficUsage',
      desc: '',
      args: [],
    );
  }

  /// `Core info`
  String get coreInfo {
    return Intl.message('Core info', name: 'coreInfo', desc: '', args: []);
  }

  /// `Network speed`
  String get networkSpeed {
    return Intl.message(
      'Network speed',
      name: 'networkSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Outbound mode`
  String get outboundMode {
    return Intl.message(
      'Outbound mode',
      name: 'outboundMode',
      desc: '',
      args: [],
    );
  }

  /// `Network detection`
  String get networkDetection {
    return Intl.message(
      'Network detection',
      name: 'networkDetection',
      desc: '',
      args: [],
    );
  }

  /// `Upload`
  String get upload {
    return Intl.message('Upload', name: 'upload', desc: '', args: []);
  }

  /// `Download`
  String get download {
    return Intl.message('Download', name: 'download', desc: '', args: []);
  }

  /// `No proxy`
  String get noProxy {
    return Intl.message('No proxy', name: 'noProxy', desc: '', args: []);
  }

  /// `Please create a profile or add a valid profile`
  String get noProxyDesc {
    return Intl.message(
      'Please create a profile or add a valid profile',
      name: 'noProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `No profile, Please add a profile`
  String get nullProfileDesc {
    return Intl.message(
      'No profile, Please add a profile',
      name: 'nullProfileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `Default`
  String get defaultText {
    return Intl.message('Default', name: 'defaultText', desc: '', args: []);
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `Other`
  String get other {
    return Intl.message('Other', name: 'other', desc: '', args: []);
  }

  /// `About`
  String get about {
    return Intl.message('About', name: 'about', desc: '', args: []);
  }

  /// `Checking...`
  String get domainStatusChecking {
    return Intl.message(
      'Checking...',
      name: 'domainStatusChecking',
      desc: '',
      args: [],
    );
  }

  /// `Service Available`
  String get domainStatusAvailable {
    return Intl.message(
      'Service Available',
      name: 'domainStatusAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Service Unavailable`
  String get domainStatusUnavailable {
    return Intl.message(
      'Service Unavailable',
      name: 'domainStatusUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `English`
  String get en {
    return Intl.message('English', name: 'en', desc: '', args: []);
  }

  /// `Simplified Chinese`
  String get zh_CN {
    return Intl.message(
      'Simplified Chinese',
      name: 'zh_CN',
      desc: '',
      args: [],
    );
  }

  /// `Theme`
  String get theme {
    return Intl.message('Theme', name: 'theme', desc: '', args: []);
  }

  /// `Set dark mode,adjust the color`
  String get themeDesc {
    return Intl.message(
      'Set dark mode,adjust the color',
      name: 'themeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override`
  String get override {
    return Intl.message('Override', name: 'override', desc: '', args: []);
  }

  /// `Override Proxy related config`
  String get overrideDesc {
    return Intl.message(
      'Override Proxy related config',
      name: 'overrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `AllowLan`
  String get allowLan {
    return Intl.message('AllowLan', name: 'allowLan', desc: '', args: []);
  }

  /// `Allow access proxy through the LAN`
  String get allowLanDesc {
    return Intl.message(
      'Allow access proxy through the LAN',
      name: 'allowLanDesc',
      desc: '',
      args: [],
    );
  }

  /// `Virtual network adapter (TUN)`
  String get tun {
    return Intl.message(
      'Virtual network adapter (TUN)',
      name: 'tun',
      desc: '',
      args: [],
    );
  }

  /// `Admin approval required`
  String get tunDesc {
    return Intl.message(
      'Admin approval required',
      name: 'tunDesc',
      desc: '',
      args: [],
    );
  }

  /// `Minimize on exit`
  String get minimizeOnExit {
    return Intl.message(
      'Minimize on exit',
      name: 'minimizeOnExit',
      desc: '',
      args: [],
    );
  }

  /// `Modify the default system exit event`
  String get minimizeOnExitDesc {
    return Intl.message(
      'Modify the default system exit event',
      name: 'minimizeOnExitDesc',
      desc: '',
      args: [],
    );
  }

  /// `Start on Boot`
  String get autoLaunch {
    return Intl.message(
      'Start on Boot',
      name: 'autoLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Follow the system self startup`
  String get autoLaunchDesc {
    return Intl.message(
      'Follow the system self startup',
      name: 'autoLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `SilentLaunch`
  String get silentLaunch {
    return Intl.message(
      'SilentLaunch',
      name: 'silentLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Start in the background`
  String get silentLaunchDesc {
    return Intl.message(
      'Start in the background',
      name: 'silentLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `AutoRun`
  String get autoRun {
    return Intl.message('AutoRun', name: 'autoRun', desc: '', args: []);
  }

  /// `Auto run when the application is opened`
  String get autoRunDesc {
    return Intl.message(
      'Auto run when the application is opened',
      name: 'autoRunDesc',
      desc: '',
      args: [],
    );
  }

  /// `Startup`
  String get fcboardStartup {
    return Intl.message('Startup', name: 'fcboardStartup', desc: '', args: []);
  }

  /// `Launch at startup and connect to the proxy automatically`
  String get fcboardStartupDescription {
    return Intl.message(
      'Launch at startup and connect to the proxy automatically',
      name: 'fcboardStartupDescription',
      desc: '',
      args: [],
    );
  }

  /// `Connect to the proxy automatically when the app opens`
  String get fcboardAutoRunDescription {
    return Intl.message(
      'Connect to the proxy automatically when the app opens',
      name: 'fcboardAutoRunDescription',
      desc: '',
      args: [],
    );
  }

  /// `Logcat`
  String get logcat {
    return Intl.message('Logcat', name: 'logcat', desc: '', args: []);
  }

  /// `When enabled, Logs will appear in the root menu`
  String get logcatDesc {
    return Intl.message(
      'When enabled, Logs will appear in the root menu',
      name: 'logcatDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto check updates`
  String get autoCheckUpdate {
    return Intl.message(
      'Auto check updates',
      name: 'autoCheckUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Auto check for updates when the app starts`
  String get autoCheckUpdateDesc {
    return Intl.message(
      'Auto check for updates when the app starts',
      name: 'autoCheckUpdateDesc',
      desc: '',
      args: [],
    );
  }

  /// `AccessControl`
  String get accessControl {
    return Intl.message(
      'AccessControl',
      name: 'accessControl',
      desc: '',
      args: [],
    );
  }

  /// `Configure application access proxy`
  String get accessControlDesc {
    return Intl.message(
      'Configure application access proxy',
      name: 'accessControlDesc',
      desc: '',
      args: [],
    );
  }

  /// `Application`
  String get application {
    return Intl.message('Application', name: 'application', desc: '', args: []);
  }

  /// `Modify application related settings`
  String get applicationDesc {
    return Intl.message(
      'Modify application related settings',
      name: 'applicationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get edit {
    return Intl.message('Edit', name: 'edit', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Update`
  String get update {
    return Intl.message('Update', name: 'update', desc: '', args: []);
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `Years`
  String get years {
    return Intl.message('Years', name: 'years', desc: '', args: []);
  }

  /// `Months`
  String get months {
    return Intl.message('Months', name: 'months', desc: '', args: []);
  }

  /// `Hours`
  String get hours {
    return Intl.message('Hours', name: 'hours', desc: '', args: []);
  }

  /// `Days`
  String get days {
    return Intl.message('Days', name: 'days', desc: '', args: []);
  }

  /// `Minutes`
  String get minutes {
    return Intl.message('Minutes', name: 'minutes', desc: '', args: []);
  }

  /// `Seconds`
  String get seconds {
    return Intl.message('Seconds', name: 'seconds', desc: '', args: []);
  }

  /// ` Ago`
  String get ago {
    return Intl.message(' Ago', name: 'ago', desc: '', args: []);
  }

  /// `Just`
  String get just {
    return Intl.message('Just', name: 'just', desc: '', args: []);
  }

  /// `QR code`
  String get qrcode {
    return Intl.message('QR code', name: 'qrcode', desc: '', args: []);
  }

  /// `Scan QR code to obtain profile`
  String get qrcodeDesc {
    return Intl.message(
      'Scan QR code to obtain profile',
      name: 'qrcodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `URL`
  String get url {
    return Intl.message('URL', name: 'url', desc: '', args: []);
  }

  /// `Obtain profile through URL`
  String get urlDesc {
    return Intl.message(
      'Obtain profile through URL',
      name: 'urlDesc',
      desc: '',
      args: [],
    );
  }

  /// `File`
  String get file {
    return Intl.message('File', name: 'file', desc: '', args: []);
  }

  /// `Directly upload profile`
  String get fileDesc {
    return Intl.message(
      'Directly upload profile',
      name: 'fileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get name {
    return Intl.message('Name', name: 'name', desc: '', args: []);
  }

  /// `Please input the profile name`
  String get profileNameNullValidationDesc {
    return Intl.message(
      'Please input the profile name',
      name: 'profileNameNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please input the profile URL`
  String get profileUrlNullValidationDesc {
    return Intl.message(
      'Please input the profile URL',
      name: 'profileUrlNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please input a valid profile URL`
  String get profileUrlInvalidValidationDesc {
    return Intl.message(
      'Please input a valid profile URL',
      name: 'profileUrlInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto update`
  String get autoUpdate {
    return Intl.message('Auto update', name: 'autoUpdate', desc: '', args: []);
  }

  /// `Auto update interval (minutes)`
  String get autoUpdateInterval {
    return Intl.message(
      'Auto update interval (minutes)',
      name: 'autoUpdateInterval',
      desc: '',
      args: [],
    );
  }

  /// `Please enter the auto update interval time`
  String get profileAutoUpdateIntervalNullValidationDesc {
    return Intl.message(
      'Please enter the auto update interval time',
      name: 'profileAutoUpdateIntervalNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please input a valid interval time format`
  String get profileAutoUpdateIntervalInvalidValidationDesc {
    return Intl.message(
      'Please input a valid interval time format',
      name: 'profileAutoUpdateIntervalInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Theme mode`
  String get themeMode {
    return Intl.message('Theme mode', name: 'themeMode', desc: '', args: []);
  }

  /// `Theme color`
  String get themeColor {
    return Intl.message('Theme color', name: 'themeColor', desc: '', args: []);
  }

  /// `Preview`
  String get preview {
    return Intl.message('Preview', name: 'preview', desc: '', args: []);
  }

  /// `Auto`
  String get auto {
    return Intl.message('Auto', name: 'auto', desc: '', args: []);
  }

  /// `Light`
  String get light {
    return Intl.message('Light', name: 'light', desc: '', args: []);
  }

  /// `Dark`
  String get dark {
    return Intl.message('Dark', name: 'dark', desc: '', args: []);
  }

  /// `Import from URL`
  String get importFromURL {
    return Intl.message(
      'Import from URL',
      name: 'importFromURL',
      desc: '',
      args: [],
    );
  }

  /// `Submit`
  String get submit {
    return Intl.message('Submit', name: 'submit', desc: '', args: []);
  }

  /// `Do you want to pass`
  String get doYouWantToPass {
    return Intl.message(
      'Do you want to pass',
      name: 'doYouWantToPass',
      desc: '',
      args: [],
    );
  }

  /// `Create`
  String get create {
    return Intl.message('Create', name: 'create', desc: '', args: []);
  }

  /// `Sort by default`
  String get defaultSort {
    return Intl.message(
      'Sort by default',
      name: 'defaultSort',
      desc: '',
      args: [],
    );
  }

  /// `Sort by delay`
  String get delaySort {
    return Intl.message('Sort by delay', name: 'delaySort', desc: '', args: []);
  }

  /// `Sort by name`
  String get nameSort {
    return Intl.message('Sort by name', name: 'nameSort', desc: '', args: []);
  }

  /// `Please upload file`
  String get pleaseUploadFile {
    return Intl.message(
      'Please upload file',
      name: 'pleaseUploadFile',
      desc: '',
      args: [],
    );
  }

  /// `Please upload a valid QR code`
  String get pleaseUploadValidQrcode {
    return Intl.message(
      'Please upload a valid QR code',
      name: 'pleaseUploadValidQrcode',
      desc: '',
      args: [],
    );
  }

  /// `Blacklist mode`
  String get blacklistMode {
    return Intl.message(
      'Blacklist mode',
      name: 'blacklistMode',
      desc: '',
      args: [],
    );
  }

  /// `Whitelist mode`
  String get whitelistMode {
    return Intl.message(
      'Whitelist mode',
      name: 'whitelistMode',
      desc: '',
      args: [],
    );
  }

  /// `Filter system app`
  String get filterSystemApp {
    return Intl.message(
      'Filter system app',
      name: 'filterSystemApp',
      desc: '',
      args: [],
    );
  }

  /// `Cancel filter system app`
  String get cancelFilterSystemApp {
    return Intl.message(
      'Cancel filter system app',
      name: 'cancelFilterSystemApp',
      desc: '',
      args: [],
    );
  }

  /// `Select all`
  String get selectAll {
    return Intl.message('Select all', name: 'selectAll', desc: '', args: []);
  }

  /// `Cancel select all`
  String get cancelSelectAll {
    return Intl.message(
      'Cancel select all',
      name: 'cancelSelectAll',
      desc: '',
      args: [],
    );
  }

  /// `App access control`
  String get appAccessControl {
    return Intl.message(
      'App access control',
      name: 'appAccessControl',
      desc: '',
      args: [],
    );
  }

  /// `Only allow selected app to enter VPN`
  String get accessControlAllowDesc {
    return Intl.message(
      'Only allow selected app to enter VPN',
      name: 'accessControlAllowDesc',
      desc: '',
      args: [],
    );
  }

  /// `The selected application will be excluded from VPN`
  String get accessControlNotAllowDesc {
    return Intl.message(
      'The selected application will be excluded from VPN',
      name: 'accessControlNotAllowDesc',
      desc: '',
      args: [],
    );
  }

  /// `Selected`
  String get selected {
    return Intl.message('Selected', name: 'selected', desc: '', args: []);
  }

  /// `unable to update current profile`
  String get unableToUpdateCurrentProfileDesc {
    return Intl.message(
      'unable to update current profile',
      name: 'unableToUpdateCurrentProfileDesc',
      desc: '',
      args: [],
    );
  }

  /// `No more info`
  String get noMoreInfoDesc {
    return Intl.message(
      'No more info',
      name: 'noMoreInfoDesc',
      desc: '',
      args: [],
    );
  }

  /// `profile parse error`
  String get profileParseErrorDesc {
    return Intl.message(
      'profile parse error',
      name: 'profileParseErrorDesc',
      desc: '',
      args: [],
    );
  }

  /// `ProxyPort`
  String get proxyPort {
    return Intl.message('ProxyPort', name: 'proxyPort', desc: '', args: []);
  }

  /// `Set the Clash listening port`
  String get proxyPortDesc {
    return Intl.message(
      'Set the Clash listening port',
      name: 'proxyPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `Port`
  String get port {
    return Intl.message('Port', name: 'port', desc: '', args: []);
  }

  /// `LogLevel`
  String get logLevel {
    return Intl.message('LogLevel', name: 'logLevel', desc: '', args: []);
  }

  /// `Show Window`
  String get show {
    return Intl.message('Show Window', name: 'show', desc: '', args: []);
  }

  /// `Exit`
  String get exit {
    return Intl.message('Exit', name: 'exit', desc: '', args: []);
  }

  /// `System proxy`
  String get systemProxy {
    return Intl.message(
      'System proxy',
      name: 'systemProxy',
      desc: '',
      args: [],
    );
  }

  /// `Project`
  String get project {
    return Intl.message('Project', name: 'project', desc: '', args: []);
  }

  /// `Core`
  String get core {
    return Intl.message('Core', name: 'core', desc: '', args: []);
  }

  /// `A multi-platform proxy client based on ClashMeta`
  String get desc {
    return Intl.message(
      'A multi-platform proxy client based on ClashMeta',
      name: 'desc',
      desc: '',
      args: [],
    );
  }

  /// `Starting VPN...`
  String get startVpn {
    return Intl.message(
      'Starting VPN...',
      name: 'startVpn',
      desc: '',
      args: [],
    );
  }

  /// `Stopping VPN...`
  String get stopVpn {
    return Intl.message('Stopping VPN...', name: 'stopVpn', desc: '', args: []);
  }

  /// `Discovery a new version`
  String get discovery {
    return Intl.message(
      'Discovery a new version',
      name: 'discovery',
      desc: '',
      args: [],
    );
  }

  /// `Compatibility mode`
  String get compatible {
    return Intl.message(
      'Compatibility mode',
      name: 'compatible',
      desc: '',
      args: [],
    );
  }

  /// `Opening it will lose part of its application ability and gain the support of full amount of Clash.`
  String get compatibleDesc {
    return Intl.message(
      'Opening it will lose part of its application ability and gain the support of full amount of Clash.',
      name: 'compatibleDesc',
      desc: '',
      args: [],
    );
  }

  /// `The current proxy group cannot be selected.`
  String get notSelectedTip {
    return Intl.message(
      'The current proxy group cannot be selected.',
      name: 'notSelectedTip',
      desc: '',
      args: [],
    );
  }

  /// `tip`
  String get tip {
    return Intl.message('tip', name: 'tip', desc: '', args: []);
  }

  /// `Backup and Recovery`
  String get backupAndRecovery {
    return Intl.message(
      'Backup and Recovery',
      name: 'backupAndRecovery',
      desc: '',
      args: [],
    );
  }

  /// `Sync data via WebDAV or file`
  String get backupAndRecoveryDesc {
    return Intl.message(
      'Sync data via WebDAV or file',
      name: 'backupAndRecoveryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Account`
  String get account {
    return Intl.message('Account', name: 'account', desc: '', args: []);
  }

  /// `Backup`
  String get backup {
    return Intl.message('Backup', name: 'backup', desc: '', args: []);
  }

  /// `Recovery`
  String get recovery {
    return Intl.message('Recovery', name: 'recovery', desc: '', args: []);
  }

  /// `Only recovery profiles`
  String get recoveryProfiles {
    return Intl.message(
      'Only recovery profiles',
      name: 'recoveryProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Recovery all data`
  String get recoveryAll {
    return Intl.message(
      'Recovery all data',
      name: 'recoveryAll',
      desc: '',
      args: [],
    );
  }

  /// `Recovery success`
  String get recoverySuccess {
    return Intl.message(
      'Recovery success',
      name: 'recoverySuccess',
      desc: '',
      args: [],
    );
  }

  /// `Backup success`
  String get backupSuccess {
    return Intl.message(
      'Backup success',
      name: 'backupSuccess',
      desc: '',
      args: [],
    );
  }

  /// `No info`
  String get noInfo {
    return Intl.message('No info', name: 'noInfo', desc: '', args: []);
  }

  /// `Please bind WebDAV`
  String get pleaseBindWebDAV {
    return Intl.message(
      'Please bind WebDAV',
      name: 'pleaseBindWebDAV',
      desc: '',
      args: [],
    );
  }

  /// `Bind`
  String get bind {
    return Intl.message('Bind', name: 'bind', desc: '', args: []);
  }

  /// `Connectivity：`
  String get connectivity {
    return Intl.message(
      'Connectivity：',
      name: 'connectivity',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV configuration`
  String get webDAVConfiguration {
    return Intl.message(
      'WebDAV configuration',
      name: 'webDAVConfiguration',
      desc: '',
      args: [],
    );
  }

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: '', args: []);
  }

  /// `WebDAV server address`
  String get addressHelp {
    return Intl.message(
      'WebDAV server address',
      name: 'addressHelp',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid WebDAV address`
  String get addressTip {
    return Intl.message(
      'Please enter a valid WebDAV address',
      name: 'addressTip',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Check for updates`
  String get checkUpdate {
    return Intl.message(
      'Check for updates',
      name: 'checkUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Discover the new version`
  String get discoverNewVersion {
    return Intl.message(
      'Discover the new version',
      name: 'discoverNewVersion',
      desc: '',
      args: [],
    );
  }

  /// `The current application is already the latest version`
  String get checkUpdateError {
    return Intl.message(
      'The current application is already the latest version',
      name: 'checkUpdateError',
      desc: '',
      args: [],
    );
  }

  /// `Go to download`
  String get goDownload {
    return Intl.message(
      'Go to download',
      name: 'goDownload',
      desc: '',
      args: [],
    );
  }

  /// `Unknown`
  String get unknown {
    return Intl.message('Unknown', name: 'unknown', desc: '', args: []);
  }

  /// `GeoData`
  String get geoData {
    return Intl.message('GeoData', name: 'geoData', desc: '', args: []);
  }

  /// `External resources`
  String get externalResources {
    return Intl.message(
      'External resources',
      name: 'externalResources',
      desc: '',
      args: [],
    );
  }

  /// `Checking...`
  String get checking {
    return Intl.message('Checking...', name: 'checking', desc: '', args: []);
  }

  /// `Country`
  String get country {
    return Intl.message('Country', name: 'country', desc: '', args: []);
  }

  /// `Check error`
  String get checkError {
    return Intl.message('Check error', name: 'checkError', desc: '', args: []);
  }

  /// `Search`
  String get search {
    return Intl.message('Search', name: 'search', desc: '', args: []);
  }

  /// `Allow applications to bypass VPN`
  String get allowBypass {
    return Intl.message(
      'Allow applications to bypass VPN',
      name: 'allowBypass',
      desc: '',
      args: [],
    );
  }

  /// `Some apps can bypass VPN when turned on`
  String get allowBypassDesc {
    return Intl.message(
      'Some apps can bypass VPN when turned on',
      name: 'allowBypassDesc',
      desc: '',
      args: [],
    );
  }

  /// `ExternalController`
  String get externalController {
    return Intl.message(
      'ExternalController',
      name: 'externalController',
      desc: '',
      args: [],
    );
  }

  /// `Once enabled, the Clash kernel can be controlled on port 9090`
  String get externalControllerDesc {
    return Intl.message(
      'Once enabled, the Clash kernel can be controlled on port 9090',
      name: 'externalControllerDesc',
      desc: '',
      args: [],
    );
  }

  /// `When turned on it will be able to receive IPv6 traffic`
  String get ipv6Desc {
    return Intl.message(
      'When turned on it will be able to receive IPv6 traffic',
      name: 'ipv6Desc',
      desc: '',
      args: [],
    );
  }

  /// `App`
  String get app {
    return Intl.message('App', name: 'app', desc: '', args: []);
  }

  /// `General`
  String get general {
    return Intl.message('General', name: 'general', desc: '', args: []);
  }

  /// `Attach HTTP proxy to VpnService`
  String get vpnSystemProxyDesc {
    return Intl.message(
      'Attach HTTP proxy to VpnService',
      name: 'vpnSystemProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Attach HTTP proxy to VpnService`
  String get systemProxyDesc {
    return Intl.message(
      'Attach HTTP proxy to VpnService',
      name: 'systemProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Unified delay`
  String get unifiedDelay {
    return Intl.message(
      'Unified delay',
      name: 'unifiedDelay',
      desc: '',
      args: [],
    );
  }

  /// `Remove extra delays such as handshaking`
  String get unifiedDelayDesc {
    return Intl.message(
      'Remove extra delays such as handshaking',
      name: 'unifiedDelayDesc',
      desc: '',
      args: [],
    );
  }

  /// `TCP concurrent`
  String get tcpConcurrent {
    return Intl.message(
      'TCP concurrent',
      name: 'tcpConcurrent',
      desc: '',
      args: [],
    );
  }

  /// `Enabling it will allow TCP concurrency`
  String get tcpConcurrentDesc {
    return Intl.message(
      'Enabling it will allow TCP concurrency',
      name: 'tcpConcurrentDesc',
      desc: '',
      args: [],
    );
  }

  /// `Geo Low Memory Mode`
  String get geodataLoader {
    return Intl.message(
      'Geo Low Memory Mode',
      name: 'geodataLoader',
      desc: '',
      args: [],
    );
  }

  /// `Enabling will use the Geo low memory loader`
  String get geodataLoaderDesc {
    return Intl.message(
      'Enabling will use the Geo low memory loader',
      name: 'geodataLoaderDesc',
      desc: '',
      args: [],
    );
  }

  /// `Requests`
  String get requests {
    return Intl.message('Requests', name: 'requests', desc: '', args: []);
  }

  /// `View recently request records`
  String get requestsDesc {
    return Intl.message(
      'View recently request records',
      name: 'requestsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Find process`
  String get findProcessMode {
    return Intl.message(
      'Find process',
      name: 'findProcessMode',
      desc: '',
      args: [],
    );
  }

  /// `Init`
  String get init {
    return Intl.message('Init', name: 'init', desc: '', args: []);
  }

  /// `Long term effective`
  String get infiniteTime {
    return Intl.message(
      'Long term effective',
      name: 'infiniteTime',
      desc: '',
      args: [],
    );
  }

  /// `Expiration time`
  String get expirationTime {
    return Intl.message(
      'Expiration time',
      name: 'expirationTime',
      desc: '',
      args: [],
    );
  }

  /// `Connections`
  String get connections {
    return Intl.message('Connections', name: 'connections', desc: '', args: []);
  }

  /// `View current connections data`
  String get connectionsDesc {
    return Intl.message(
      'View current connections data',
      name: 'connectionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Plans`
  String get plans {
    return Intl.message('Plans', name: 'plans', desc: '', args: []);
  }

  /// `Support`
  String get onlineSupport {
    return Intl.message('Support', name: 'onlineSupport', desc: '', args: []);
  }

  /// `Intranet IP`
  String get intranetIP {
    return Intl.message('Intranet IP', name: 'intranetIP', desc: '', args: []);
  }

  /// `View`
  String get view {
    return Intl.message('View', name: 'view', desc: '', args: []);
  }

  /// `Cut`
  String get cut {
    return Intl.message('Cut', name: 'cut', desc: '', args: []);
  }

  /// `Copy`
  String get copy {
    return Intl.message('Copy', name: 'copy', desc: '', args: []);
  }

  /// `Paste`
  String get paste {
    return Intl.message('Paste', name: 'paste', desc: '', args: []);
  }

  /// `Test url`
  String get testUrl {
    return Intl.message('Test url', name: 'testUrl', desc: '', args: []);
  }

  /// `Sync`
  String get sync {
    return Intl.message('Sync', name: 'sync', desc: '', args: []);
  }

  /// `Hidden from recent tasks`
  String get exclude {
    return Intl.message(
      'Hidden from recent tasks',
      name: 'exclude',
      desc: '',
      args: [],
    );
  }

  /// `When the app is in the background, the app is hidden from the recent task`
  String get excludeDesc {
    return Intl.message(
      'When the app is in the background, the app is hidden from the recent task',
      name: 'excludeDesc',
      desc: '',
      args: [],
    );
  }

  /// `One column`
  String get oneColumn {
    return Intl.message('One column', name: 'oneColumn', desc: '', args: []);
  }

  /// `Two columns`
  String get twoColumns {
    return Intl.message('Two columns', name: 'twoColumns', desc: '', args: []);
  }

  /// `Three columns`
  String get threeColumns {
    return Intl.message(
      'Three columns',
      name: 'threeColumns',
      desc: '',
      args: [],
    );
  }

  /// `Four columns`
  String get fourColumns {
    return Intl.message(
      'Four columns',
      name: 'fourColumns',
      desc: '',
      args: [],
    );
  }

  /// `Standard`
  String get expand {
    return Intl.message('Standard', name: 'expand', desc: '', args: []);
  }

  /// `Shrink`
  String get shrink {
    return Intl.message('Shrink', name: 'shrink', desc: '', args: []);
  }

  /// `Min`
  String get min {
    return Intl.message('Min', name: 'min', desc: '', args: []);
  }

  /// `Tab`
  String get tab {
    return Intl.message('Tab', name: 'tab', desc: '', args: []);
  }

  /// `List`
  String get list {
    return Intl.message('List', name: 'list', desc: '', args: []);
  }

  /// `Delay`
  String get delay {
    return Intl.message('Delay', name: 'delay', desc: '', args: []);
  }

  /// `Style`
  String get style {
    return Intl.message('Style', name: 'style', desc: '', args: []);
  }

  /// `Size`
  String get size {
    return Intl.message('Size', name: 'size', desc: '', args: []);
  }

  /// `Sort`
  String get sort {
    return Intl.message('Sort', name: 'sort', desc: '', args: []);
  }

  /// `Columns`
  String get columns {
    return Intl.message('Columns', name: 'columns', desc: '', args: []);
  }

  /// `Proxies setting`
  String get proxiesSetting {
    return Intl.message(
      'Proxies setting',
      name: 'proxiesSetting',
      desc: '',
      args: [],
    );
  }

  /// `Proxy group`
  String get proxyGroup {
    return Intl.message('Proxy group', name: 'proxyGroup', desc: '', args: []);
  }

  /// `Go`
  String get go {
    return Intl.message('Go', name: 'go', desc: '', args: []);
  }

  /// `External link`
  String get externalLink {
    return Intl.message(
      'External link',
      name: 'externalLink',
      desc: '',
      args: [],
    );
  }

  /// `Other contributors`
  String get otherContributors {
    return Intl.message(
      'Other contributors',
      name: 'otherContributors',
      desc: '',
      args: [],
    );
  }

  /// `Auto close connections`
  String get autoCloseConnections {
    return Intl.message(
      'Auto close connections',
      name: 'autoCloseConnections',
      desc: '',
      args: [],
    );
  }

  /// `Auto close connections after change node`
  String get autoCloseConnectionsDesc {
    return Intl.message(
      'Auto close connections after change node',
      name: 'autoCloseConnectionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Only statistics proxy`
  String get onlyStatisticsProxy {
    return Intl.message(
      'Only statistics proxy',
      name: 'onlyStatisticsProxy',
      desc: '',
      args: [],
    );
  }

  /// `When turned on, only statistics proxy traffic`
  String get onlyStatisticsProxyDesc {
    return Intl.message(
      'When turned on, only statistics proxy traffic',
      name: 'onlyStatisticsProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Pure black mode`
  String get pureBlackMode {
    return Intl.message(
      'Pure black mode',
      name: 'pureBlackMode',
      desc: '',
      args: [],
    );
  }

  /// `Tcp keep alive interval`
  String get keepAliveIntervalDesc {
    return Intl.message(
      'Tcp keep alive interval',
      name: 'keepAliveIntervalDesc',
      desc: '',
      args: [],
    );
  }

  /// ` entries`
  String get entries {
    return Intl.message(' entries', name: 'entries', desc: '', args: []);
  }

  /// `Local`
  String get local {
    return Intl.message('Local', name: 'local', desc: '', args: []);
  }

  /// `Remote`
  String get remote {
    return Intl.message('Remote', name: 'remote', desc: '', args: []);
  }

  /// `Backup local data to WebDAV`
  String get remoteBackupDesc {
    return Intl.message(
      'Backup local data to WebDAV',
      name: 'remoteBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Recovery data from WebDAV`
  String get remoteRecoveryDesc {
    return Intl.message(
      'Recovery data from WebDAV',
      name: 'remoteRecoveryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Backup local data to local`
  String get localBackupDesc {
    return Intl.message(
      'Backup local data to local',
      name: 'localBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Recovery data from file`
  String get localRecoveryDesc {
    return Intl.message(
      'Recovery data from file',
      name: 'localRecoveryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Mode`
  String get mode {
    return Intl.message('Mode', name: 'mode', desc: '', args: []);
  }

  /// `Time`
  String get time {
    return Intl.message('Time', name: 'time', desc: '', args: []);
  }

  /// `Source`
  String get source {
    return Intl.message('Source', name: 'source', desc: '', args: []);
  }

  /// `All apps`
  String get allApps {
    return Intl.message('All apps', name: 'allApps', desc: '', args: []);
  }

  /// `Only third-party apps`
  String get onlyOtherApps {
    return Intl.message(
      'Only third-party apps',
      name: 'onlyOtherApps',
      desc: '',
      args: [],
    );
  }

  /// `Action`
  String get action {
    return Intl.message('Action', name: 'action', desc: '', args: []);
  }

  /// `Intelligent selection`
  String get intelligentSelected {
    return Intl.message(
      'Intelligent selection',
      name: 'intelligentSelected',
      desc: '',
      args: [],
    );
  }

  /// `Clipboard import`
  String get clipboardImport {
    return Intl.message(
      'Clipboard import',
      name: 'clipboardImport',
      desc: '',
      args: [],
    );
  }

  /// `Export clipboard`
  String get clipboardExport {
    return Intl.message(
      'Export clipboard',
      name: 'clipboardExport',
      desc: '',
      args: [],
    );
  }

  /// `Layout`
  String get layout {
    return Intl.message('Layout', name: 'layout', desc: '', args: []);
  }

  /// `Tight`
  String get tight {
    return Intl.message('Tight', name: 'tight', desc: '', args: []);
  }

  /// `Standard`
  String get standard {
    return Intl.message('Standard', name: 'standard', desc: '', args: []);
  }

  /// `Loose`
  String get loose {
    return Intl.message('Loose', name: 'loose', desc: '', args: []);
  }

  /// `Profiles sort`
  String get profilesSort {
    return Intl.message(
      'Profiles sort',
      name: 'profilesSort',
      desc: '',
      args: [],
    );
  }

  /// `Connect`
  String get start {
    return Intl.message('Connect', name: 'start', desc: '', args: []);
  }

  /// `Disconnect`
  String get stop {
    return Intl.message('Disconnect', name: 'stop', desc: '', args: []);
  }

  /// `Start connection`
  String get trayStartConnection {
    return Intl.message(
      'Start connection',
      name: 'trayStartConnection',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect connection`
  String get trayDisconnect {
    return Intl.message(
      'Disconnect connection',
      name: 'trayDisconnect',
      desc: '',
      args: [],
    );
  }

  /// `Processing app related settings`
  String get appDesc {
    return Intl.message(
      'Processing app related settings',
      name: 'appDesc',
      desc: '',
      args: [],
    );
  }

  /// `Modify VPN related settings`
  String get vpnDesc {
    return Intl.message(
      'Modify VPN related settings',
      name: 'vpnDesc',
      desc: '',
      args: [],
    );
  }

  /// `Update DNS related settings`
  String get dnsDesc {
    return Intl.message(
      'Update DNS related settings',
      name: 'dnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Key`
  String get key {
    return Intl.message('Key', name: 'key', desc: '', args: []);
  }

  /// `Value`
  String get value {
    return Intl.message('Value', name: 'value', desc: '', args: []);
  }

  /// `Add Hosts`
  String get hostsDesc {
    return Intl.message('Add Hosts', name: 'hostsDesc', desc: '', args: []);
  }

  /// `Changes take effect after restarting the VPN`
  String get vpnTip {
    return Intl.message(
      'Changes take effect after restarting the VPN',
      name: 'vpnTip',
      desc: '',
      args: [],
    );
  }

  /// `Auto routes all system traffic through VpnService`
  String get vpnEnableDesc {
    return Intl.message(
      'Auto routes all system traffic through VpnService',
      name: 'vpnEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `Options`
  String get options {
    return Intl.message('Options', name: 'options', desc: '', args: []);
  }

  /// `Loopback unlock tool`
  String get loopback {
    return Intl.message(
      'Loopback unlock tool',
      name: 'loopback',
      desc: '',
      args: [],
    );
  }

  /// `Used for UWP loopback unlocking`
  String get loopbackDesc {
    return Intl.message(
      'Used for UWP loopback unlocking',
      name: 'loopbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Providers`
  String get providers {
    return Intl.message('Providers', name: 'providers', desc: '', args: []);
  }

  /// `Proxy providers`
  String get proxyProviders {
    return Intl.message(
      'Proxy providers',
      name: 'proxyProviders',
      desc: '',
      args: [],
    );
  }

  /// `Rule providers`
  String get ruleProviders {
    return Intl.message(
      'Rule providers',
      name: 'ruleProviders',
      desc: '',
      args: [],
    );
  }

  /// `DNS override`
  String get overrideDns {
    return Intl.message(
      'DNS override',
      name: 'overrideDns',
      desc: '',
      args: [],
    );
  }

  /// `Turning it on will override the DNS options in the profile`
  String get overrideDnsDesc {
    return Intl.message(
      'Turning it on will override the DNS options in the profile',
      name: 'overrideDnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get status {
    return Intl.message('Status', name: 'status', desc: '', args: []);
  }

  /// `System DNS will be used when turned off`
  String get statusDesc {
    return Intl.message(
      'System DNS will be used when turned off',
      name: 'statusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Prioritize the use of DOH's http/3`
  String get preferH3Desc {
    return Intl.message(
      'Prioritize the use of DOH\'s http/3',
      name: 'preferH3Desc',
      desc: '',
      args: [],
    );
  }

  /// `Respect rules`
  String get respectRules {
    return Intl.message(
      'Respect rules',
      name: 'respectRules',
      desc: '',
      args: [],
    );
  }

  /// `DNS connection following rules, need to configure proxy-server-nameserver`
  String get respectRulesDesc {
    return Intl.message(
      'DNS connection following rules, need to configure proxy-server-nameserver',
      name: 'respectRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS mode`
  String get dnsMode {
    return Intl.message('DNS mode', name: 'dnsMode', desc: '', args: []);
  }

  /// `Fakeip range`
  String get fakeipRange {
    return Intl.message(
      'Fakeip range',
      name: 'fakeipRange',
      desc: '',
      args: [],
    );
  }

  /// `Fakeip filter`
  String get fakeipFilter {
    return Intl.message(
      'Fakeip filter',
      name: 'fakeipFilter',
      desc: '',
      args: [],
    );
  }

  /// `Default nameserver`
  String get defaultNameserver {
    return Intl.message(
      'Default nameserver',
      name: 'defaultNameserver',
      desc: '',
      args: [],
    );
  }

  /// `For resolving DNS server`
  String get defaultNameserverDesc {
    return Intl.message(
      'For resolving DNS server',
      name: 'defaultNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Nameserver`
  String get nameserver {
    return Intl.message('Nameserver', name: 'nameserver', desc: '', args: []);
  }

  /// `For resolving domain`
  String get nameserverDesc {
    return Intl.message(
      'For resolving domain',
      name: 'nameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Use hosts`
  String get useHosts {
    return Intl.message('Use hosts', name: 'useHosts', desc: '', args: []);
  }

  /// `Use system hosts`
  String get useSystemHosts {
    return Intl.message(
      'Use system hosts',
      name: 'useSystemHosts',
      desc: '',
      args: [],
    );
  }

  /// `Nameserver policy`
  String get nameserverPolicy {
    return Intl.message(
      'Nameserver policy',
      name: 'nameserverPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Specify the corresponding nameserver policy`
  String get nameserverPolicyDesc {
    return Intl.message(
      'Specify the corresponding nameserver policy',
      name: 'nameserverPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy nameserver`
  String get proxyNameserver {
    return Intl.message(
      'Proxy nameserver',
      name: 'proxyNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Domain for resolving proxy nodes`
  String get proxyNameserverDesc {
    return Intl.message(
      'Domain for resolving proxy nodes',
      name: 'proxyNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Fallback`
  String get fallback {
    return Intl.message('Fallback', name: 'fallback', desc: '', args: []);
  }

  /// `Generally use offshore DNS`
  String get fallbackDesc {
    return Intl.message(
      'Generally use offshore DNS',
      name: 'fallbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Fallback filter`
  String get fallbackFilter {
    return Intl.message(
      'Fallback filter',
      name: 'fallbackFilter',
      desc: '',
      args: [],
    );
  }

  /// `Geoip code`
  String get geoipCode {
    return Intl.message('Geoip code', name: 'geoipCode', desc: '', args: []);
  }

  /// `Ipcidr`
  String get ipcidr {
    return Intl.message('Ipcidr', name: 'ipcidr', desc: '', args: []);
  }

  /// `Domain`
  String get domain {
    return Intl.message('Domain', name: 'domain', desc: '', args: []);
  }

  /// `Reset`
  String get reset {
    return Intl.message('Reset', name: 'reset', desc: '', args: []);
  }

  /// `Show/Hide`
  String get action_view {
    return Intl.message('Show/Hide', name: 'action_view', desc: '', args: []);
  }

  /// `Start/Stop`
  String get action_start {
    return Intl.message('Start/Stop', name: 'action_start', desc: '', args: []);
  }

  /// `Switch mode`
  String get action_mode {
    return Intl.message('Switch mode', name: 'action_mode', desc: '', args: []);
  }

  /// `System proxy`
  String get action_proxy {
    return Intl.message(
      'System proxy',
      name: 'action_proxy',
      desc: '',
      args: [],
    );
  }

  /// `TUN`
  String get action_tun {
    return Intl.message('TUN', name: 'action_tun', desc: '', args: []);
  }

  /// `Important Notice`
  String get disclaimer {
    return Intl.message(
      'Important Notice',
      name: 'disclaimer',
      desc: '',
      args: [],
    );
  }

  /// `This software is currently in public beta. If you receive update reminders, please update promptly. Older versions may cause service instability or inability to use.`
  String get disclaimerDesc {
    return Intl.message(
      'This software is currently in public beta. If you receive update reminders, please update promptly. Older versions may cause service instability or inability to use.',
      name: 'disclaimerDesc',
      desc: '',
      args: [],
    );
  }

  /// `Agree`
  String get agree {
    return Intl.message('Agree', name: 'agree', desc: '', args: []);
  }

  /// `Hotkey Management`
  String get hotkeyManagement {
    return Intl.message(
      'Hotkey Management',
      name: 'hotkeyManagement',
      desc: '',
      args: [],
    );
  }

  /// `Use keyboard to control applications`
  String get hotkeyManagementDesc {
    return Intl.message(
      'Use keyboard to control applications',
      name: 'hotkeyManagementDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please press the keyboard.`
  String get pressKeyboard {
    return Intl.message(
      'Please press the keyboard.',
      name: 'pressKeyboard',
      desc: '',
      args: [],
    );
  }

  /// `Please enter the correct hotkey`
  String get inputCorrectHotkey {
    return Intl.message(
      'Please enter the correct hotkey',
      name: 'inputCorrectHotkey',
      desc: '',
      args: [],
    );
  }

  /// `Hotkey conflict`
  String get hotkeyConflict {
    return Intl.message(
      'Hotkey conflict',
      name: 'hotkeyConflict',
      desc: '',
      args: [],
    );
  }

  /// `Remove`
  String get remove {
    return Intl.message('Remove', name: 'remove', desc: '', args: []);
  }

  /// `No HotKey`
  String get noHotKey {
    return Intl.message('No HotKey', name: 'noHotKey', desc: '', args: []);
  }

  /// `No network`
  String get noNetwork {
    return Intl.message('No network', name: 'noNetwork', desc: '', args: []);
  }

  /// `Allow IPv6 inbound`
  String get ipv6InboundDesc {
    return Intl.message(
      'Allow IPv6 inbound',
      name: 'ipv6InboundDesc',
      desc: '',
      args: [],
    );
  }

  /// `Export logs`
  String get exportLogs {
    return Intl.message('Export logs', name: 'exportLogs', desc: '', args: []);
  }

  /// `Copy logs`
  String get copyLogs {
    return Intl.message('Copy logs', name: 'copyLogs', desc: '', args: []);
  }

  /// `Clear logs`
  String get clearLogs {
    return Intl.message('Clear logs', name: 'clearLogs', desc: '', args: []);
  }

  /// `Clear the current logs and request records? This action cannot be undone.`
  String get clearLogsConfirm {
    return Intl.message(
      'Clear the current logs and request records? This action cannot be undone.',
      name: 'clearLogsConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Logs and request records cleared`
  String get logsCleared {
    return Intl.message(
      'Logs and request records cleared',
      name: 'logsCleared',
      desc: '',
      args: [],
    );
  }

  /// `Export Success`
  String get exportSuccess {
    return Intl.message(
      'Export Success',
      name: 'exportSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Icon style`
  String get iconStyle {
    return Intl.message('Icon style', name: 'iconStyle', desc: '', args: []);
  }

  /// `Icon`
  String get onlyIcon {
    return Intl.message('Icon', name: 'onlyIcon', desc: '', args: []);
  }

  /// `None`
  String get noIcon {
    return Intl.message('None', name: 'noIcon', desc: '', args: []);
  }

  /// `Stack mode`
  String get stackMode {
    return Intl.message('Stack mode', name: 'stackMode', desc: '', args: []);
  }

  /// `Network`
  String get network {
    return Intl.message('Network', name: 'network', desc: '', args: []);
  }

  /// `Modify network-related settings`
  String get networkDesc {
    return Intl.message(
      'Modify network-related settings',
      name: 'networkDesc',
      desc: '',
      args: [],
    );
  }

  /// `Bypass domain`
  String get bypassDomain {
    return Intl.message(
      'Bypass domain',
      name: 'bypassDomain',
      desc: '',
      args: [],
    );
  }

  /// `Only takes effect when the system proxy is enabled`
  String get bypassDomainDesc {
    return Intl.message(
      'Only takes effect when the system proxy is enabled',
      name: 'bypassDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Make sure to reset`
  String get resetTip {
    return Intl.message(
      'Make sure to reset',
      name: 'resetTip',
      desc: '',
      args: [],
    );
  }

  /// `RegExp`
  String get regExp {
    return Intl.message('RegExp', name: 'regExp', desc: '', args: []);
  }

  /// `Icon`
  String get icon {
    return Intl.message('Icon', name: 'icon', desc: '', args: []);
  }

  /// `Icon configuration`
  String get iconConfiguration {
    return Intl.message(
      'Icon configuration',
      name: 'iconConfiguration',
      desc: '',
      args: [],
    );
  }

  /// `No data`
  String get noData {
    return Intl.message('No data', name: 'noData', desc: '', args: []);
  }

  /// `Admin auto launch`
  String get adminAutoLaunch {
    return Intl.message(
      'Admin auto launch',
      name: 'adminAutoLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Boot up by using admin mode`
  String get adminAutoLaunchDesc {
    return Intl.message(
      'Boot up by using admin mode',
      name: 'adminAutoLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `FontFamily`
  String get fontFamily {
    return Intl.message('FontFamily', name: 'fontFamily', desc: '', args: []);
  }

  /// `System font`
  String get systemFont {
    return Intl.message('System font', name: 'systemFont', desc: '', args: []);
  }

  /// `Toggle`
  String get toggle {
    return Intl.message('Toggle', name: 'toggle', desc: '', args: []);
  }

  /// `System`
  String get system {
    return Intl.message('System', name: 'system', desc: '', args: []);
  }

  /// `Route mode`
  String get routeMode {
    return Intl.message('Route mode', name: 'routeMode', desc: '', args: []);
  }

  /// `Bypass private route address`
  String get routeMode_bypassPrivate {
    return Intl.message(
      'Bypass private route address',
      name: 'routeMode_bypassPrivate',
      desc: '',
      args: [],
    );
  }

  /// `Use config`
  String get routeMode_config {
    return Intl.message(
      'Use config',
      name: 'routeMode_config',
      desc: '',
      args: [],
    );
  }

  /// `Route address`
  String get routeAddress {
    return Intl.message(
      'Route address',
      name: 'routeAddress',
      desc: '',
      args: [],
    );
  }

  /// `Config listen route address`
  String get routeAddressDesc {
    return Intl.message(
      'Config listen route address',
      name: 'routeAddressDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter the admin password`
  String get pleaseInputAdminPassword {
    return Intl.message(
      'Please enter the admin password',
      name: 'pleaseInputAdminPassword',
      desc: '',
      args: [],
    );
  }

  /// `Copying environment variables`
  String get copyEnvVar {
    return Intl.message(
      'Copying environment variables',
      name: 'copyEnvVar',
      desc: '',
      args: [],
    );
  }

  /// `Memory info`
  String get memoryInfo {
    return Intl.message('Memory info', name: 'memoryInfo', desc: '', args: []);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `The file has been modified. Do you want to save the changes?`
  String get fileIsUpdate {
    return Intl.message(
      'The file has been modified. Do you want to save the changes?',
      name: 'fileIsUpdate',
      desc: '',
      args: [],
    );
  }

  /// `The profile has been modified. Do you want to disable auto update?`
  String get profileHasUpdate {
    return Intl.message(
      'The profile has been modified. Do you want to disable auto update?',
      name: 'profileHasUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Do you want to cache the changes?`
  String get hasCacheChange {
    return Intl.message(
      'Do you want to cache the changes?',
      name: 'hasCacheChange',
      desc: '',
      args: [],
    );
  }

  /// `Copy success`
  String get copySuccess {
    return Intl.message(
      'Copy success',
      name: 'copySuccess',
      desc: '',
      args: [],
    );
  }

  /// `Copy link`
  String get copyLink {
    return Intl.message('Copy link', name: 'copyLink', desc: '', args: []);
  }

  /// `Export file`
  String get exportFile {
    return Intl.message('Export file', name: 'exportFile', desc: '', args: []);
  }

  /// `The cache is corrupt. Do you want to clear it?`
  String get cacheCorrupt {
    return Intl.message(
      'The cache is corrupt. Do you want to clear it?',
      name: 'cacheCorrupt',
      desc: '',
      args: [],
    );
  }

  /// `Relying on third-party api is for reference only`
  String get detectionTip {
    return Intl.message(
      'Relying on third-party api is for reference only',
      name: 'detectionTip',
      desc: '',
      args: [],
    );
  }

  /// `Listen`
  String get listen {
    return Intl.message('Listen', name: 'listen', desc: '', args: []);
  }

  /// `undo`
  String get undo {
    return Intl.message('undo', name: 'undo', desc: '', args: []);
  }

  /// `redo`
  String get redo {
    return Intl.message('redo', name: 'redo', desc: '', args: []);
  }

  /// `none`
  String get none {
    return Intl.message('none', name: 'none', desc: '', args: []);
  }

  /// `Basic configuration`
  String get basicConfig {
    return Intl.message(
      'Basic configuration',
      name: 'basicConfig',
      desc: '',
      args: [],
    );
  }

  /// `Modify the basic configuration globally`
  String get basicConfigDesc {
    return Intl.message(
      'Modify the basic configuration globally',
      name: 'basicConfigDesc',
      desc: '',
      args: [],
    );
  }

  /// `{count} items have been selected`
  String selectedCountTitle(Object count) {
    return Intl.message(
      '$count items have been selected',
      name: 'selectedCountTitle',
      desc: '',
      args: [count],
    );
  }

  /// `Add rule`
  String get addRule {
    return Intl.message('Add rule', name: 'addRule', desc: '', args: []);
  }

  /// `Rule name`
  String get ruleName {
    return Intl.message('Rule name', name: 'ruleName', desc: '', args: []);
  }

  /// `Content`
  String get content {
    return Intl.message('Content', name: 'content', desc: '', args: []);
  }

  /// `Sub rule`
  String get subRule {
    return Intl.message('Sub rule', name: 'subRule', desc: '', args: []);
  }

  /// `Rule target`
  String get ruleTarget {
    return Intl.message('Rule target', name: 'ruleTarget', desc: '', args: []);
  }

  /// `Source IP`
  String get sourceIp {
    return Intl.message('Source IP', name: 'sourceIp', desc: '', args: []);
  }

  /// `No resolve IP`
  String get noResolve {
    return Intl.message('No resolve IP', name: 'noResolve', desc: '', args: []);
  }

  /// `Get original rules`
  String get getOriginRules {
    return Intl.message(
      'Get original rules',
      name: 'getOriginRules',
      desc: '',
      args: [],
    );
  }

  /// `Override the original rule`
  String get overrideOriginRules {
    return Intl.message(
      'Override the original rule',
      name: 'overrideOriginRules',
      desc: '',
      args: [],
    );
  }

  /// `Attach on the original rules`
  String get addedOriginRules {
    return Intl.message(
      'Attach on the original rules',
      name: 'addedOriginRules',
      desc: '',
      args: [],
    );
  }

  /// `Enable override`
  String get enableOverride {
    return Intl.message(
      'Enable override',
      name: 'enableOverride',
      desc: '',
      args: [],
    );
  }

  /// `Do you want to save the changes?`
  String get saveChanges {
    return Intl.message(
      'Do you want to save the changes?',
      name: 'saveChanges',
      desc: '',
      args: [],
    );
  }

  /// `Modify general settings`
  String get generalDesc {
    return Intl.message(
      'Modify general settings',
      name: 'generalDesc',
      desc: '',
      args: [],
    );
  }

  /// `There is a certain performance loss after opening`
  String get findProcessModeDesc {
    return Intl.message(
      'There is a certain performance loss after opening',
      name: 'findProcessModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to save?`
  String get saveTip {
    return Intl.message(
      'Are you sure you want to save?',
      name: 'saveTip',
      desc: '',
      args: [],
    );
  }

  /// `Color schemes`
  String get colorSchemes {
    return Intl.message(
      'Color schemes',
      name: 'colorSchemes',
      desc: '',
      args: [],
    );
  }

  /// `Palette`
  String get palette {
    return Intl.message('Palette', name: 'palette', desc: '', args: []);
  }

  /// `TonalSpot`
  String get tonalSpotScheme {
    return Intl.message(
      'TonalSpot',
      name: 'tonalSpotScheme',
      desc: '',
      args: [],
    );
  }

  /// `Fidelity`
  String get fidelityScheme {
    return Intl.message('Fidelity', name: 'fidelityScheme', desc: '', args: []);
  }

  /// `Monochrome`
  String get monochromeScheme {
    return Intl.message(
      'Monochrome',
      name: 'monochromeScheme',
      desc: '',
      args: [],
    );
  }

  /// `Neutral`
  String get neutralScheme {
    return Intl.message('Neutral', name: 'neutralScheme', desc: '', args: []);
  }

  /// `Vibrant`
  String get vibrantScheme {
    return Intl.message('Vibrant', name: 'vibrantScheme', desc: '', args: []);
  }

  /// `Expressive`
  String get expressiveScheme {
    return Intl.message(
      'Expressive',
      name: 'expressiveScheme',
      desc: '',
      args: [],
    );
  }

  /// `Content`
  String get contentScheme {
    return Intl.message('Content', name: 'contentScheme', desc: '', args: []);
  }

  /// `Rainbow`
  String get rainbowScheme {
    return Intl.message('Rainbow', name: 'rainbowScheme', desc: '', args: []);
  }

  /// `FruitSalad`
  String get fruitSaladScheme {
    return Intl.message(
      'FruitSalad',
      name: 'fruitSaladScheme',
      desc: '',
      args: [],
    );
  }

  /// `Developer mode`
  String get developerMode {
    return Intl.message(
      'Developer mode',
      name: 'developerMode',
      desc: '',
      args: [],
    );
  }

  /// `Developer mode is enabled.`
  String get developerModeEnableTip {
    return Intl.message(
      'Developer mode is enabled.',
      name: 'developerModeEnableTip',
      desc: '',
      args: [],
    );
  }

  /// `Message test`
  String get messageTest {
    return Intl.message(
      'Message test',
      name: 'messageTest',
      desc: '',
      args: [],
    );
  }

  /// `This is a message.`
  String get messageTestTip {
    return Intl.message(
      'This is a message.',
      name: 'messageTestTip',
      desc: '',
      args: [],
    );
  }

  /// `Crash test`
  String get crashTest {
    return Intl.message('Crash test', name: 'crashTest', desc: '', args: []);
  }

  /// `Clear Data`
  String get clearData {
    return Intl.message('Clear Data', name: 'clearData', desc: '', args: []);
  }

  /// `Zoom`
  String get zoom {
    return Intl.message('Zoom', name: 'zoom', desc: '', args: []);
  }

  /// `Text Scaling`
  String get textScale {
    return Intl.message('Text Scaling', name: 'textScale', desc: '', args: []);
  }

  /// `Internet`
  String get internet {
    return Intl.message('Internet', name: 'internet', desc: '', args: []);
  }

  /// `System APP`
  String get systemApp {
    return Intl.message('System APP', name: 'systemApp', desc: '', args: []);
  }

  /// `No network APP`
  String get noNetworkApp {
    return Intl.message(
      'No network APP',
      name: 'noNetworkApp',
      desc: '',
      args: [],
    );
  }

  /// `Contact me`
  String get contactMe {
    return Intl.message('Contact me', name: 'contactMe', desc: '', args: []);
  }

  /// `Recovery strategy`
  String get recoveryStrategy {
    return Intl.message(
      'Recovery strategy',
      name: 'recoveryStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Override`
  String get recoveryStrategy_override {
    return Intl.message(
      'Override',
      name: 'recoveryStrategy_override',
      desc: '',
      args: [],
    );
  }

  /// `Compatible`
  String get recoveryStrategy_compatible {
    return Intl.message(
      'Compatible',
      name: 'recoveryStrategy_compatible',
      desc: '',
      args: [],
    );
  }

  /// `Logs test`
  String get logsTest {
    return Intl.message('Logs test', name: 'logsTest', desc: '', args: []);
  }

  /// `{label} cannot be empty`
  String emptyTip(Object label) {
    return Intl.message(
      '$label cannot be empty',
      name: 'emptyTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be a url`
  String urlTip(Object label) {
    return Intl.message(
      '$label must be a url',
      name: 'urlTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be a number`
  String numberTip(Object label) {
    return Intl.message(
      '$label must be a number',
      name: 'numberTip',
      desc: '',
      args: [label],
    );
  }

  /// `Interval`
  String get interval {
    return Intl.message('Interval', name: 'interval', desc: '', args: []);
  }

  /// `Current {label} already exists`
  String existsTip(Object label) {
    return Intl.message(
      'Current $label already exists',
      name: 'existsTip',
      desc: '',
      args: [label],
    );
  }

  /// `Are you sure you want to delete the current {label}?`
  String deleteTip(Object label) {
    return Intl.message(
      'Are you sure you want to delete the current $label?',
      name: 'deleteTip',
      desc: '',
      args: [label],
    );
  }

  /// `Are you sure you want to delete the selected {label}?`
  String deleteMultipTip(Object label) {
    return Intl.message(
      'Are you sure you want to delete the selected $label?',
      name: 'deleteMultipTip',
      desc: '',
      args: [label],
    );
  }

  /// `No {label} at the moment`
  String nullTip(Object label) {
    return Intl.message(
      'No $label at the moment',
      name: 'nullTip',
      desc: '',
      args: [label],
    );
  }

  /// `Script`
  String get script {
    return Intl.message('Script', name: 'script', desc: '', args: []);
  }

  /// `Color`
  String get color {
    return Intl.message('Color', name: 'color', desc: '', args: []);
  }

  /// `Rename`
  String get rename {
    return Intl.message('Rename', name: 'rename', desc: '', args: []);
  }

  /// `Unnamed`
  String get unnamed {
    return Intl.message('Unnamed', name: 'unnamed', desc: '', args: []);
  }

  /// `Please enter a script name`
  String get pleaseEnterScriptName {
    return Intl.message(
      'Please enter a script name',
      name: 'pleaseEnterScriptName',
      desc: '',
      args: [],
    );
  }

  /// `Does not take effect in script mode`
  String get overrideInvalidTip {
    return Intl.message(
      'Does not take effect in script mode',
      name: 'overrideInvalidTip',
      desc: '',
      args: [],
    );
  }

  /// `Mixed Port`
  String get mixedPort {
    return Intl.message('Mixed Port', name: 'mixedPort', desc: '', args: []);
  }

  /// `Socks Port`
  String get socksPort {
    return Intl.message('Socks Port', name: 'socksPort', desc: '', args: []);
  }

  /// `Redir Port`
  String get redirPort {
    return Intl.message('Redir Port', name: 'redirPort', desc: '', args: []);
  }

  /// `Tproxy Port`
  String get tproxyPort {
    return Intl.message('Tproxy Port', name: 'tproxyPort', desc: '', args: []);
  }

  /// `{label} must be between 1024 and 49151`
  String portTip(Object label) {
    return Intl.message(
      '$label must be between 1024 and 49151',
      name: 'portTip',
      desc: '',
      args: [label],
    );
  }

  /// `Please enter a different port`
  String get portConflictTip {
    return Intl.message(
      'Please enter a different port',
      name: 'portConflictTip',
      desc: '',
      args: [],
    );
  }

  /// `Import`
  String get import {
    return Intl.message('Import', name: 'import', desc: '', args: []);
  }

  /// `Import from file`
  String get importFile {
    return Intl.message(
      'Import from file',
      name: 'importFile',
      desc: '',
      args: [],
    );
  }

  /// `Import from URL`
  String get importUrl {
    return Intl.message(
      'Import from URL',
      name: 'importUrl',
      desc: '',
      args: [],
    );
  }

  /// `Auto set system DNS`
  String get autoSetSystemDns {
    return Intl.message(
      'Auto set system DNS',
      name: 'autoSetSystemDns',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get fcboardLogin {
    return Intl.message('Login', name: 'fcboardLogin', desc: '', args: []);
  }

  /// `Register`
  String get fcboardRegister {
    return Intl.message(
      'Register',
      name: 'fcboardRegister',
      desc: '',
      args: [],
    );
  }

  /// `Sign out`
  String get fcboardLogout {
    return Intl.message('Sign out', name: 'fcboardLogout', desc: '', args: []);
  }

  /// `Email`
  String get fcboardEmail {
    return Intl.message('Email', name: 'fcboardEmail', desc: '', args: []);
  }

  /// `Password`
  String get fcboardPassword {
    return Intl.message(
      'Password',
      name: 'fcboardPassword',
      desc: '',
      args: [],
    );
  }

  /// `Confirm Password`
  String get fcboardConfirmPassword {
    return Intl.message(
      'Confirm Password',
      name: 'fcboardConfirmPassword',
      desc: '',
      args: [],
    );
  }

  /// `Invite Code`
  String get fcboardInviteCode {
    return Intl.message(
      'Invite Code',
      name: 'fcboardInviteCode',
      desc: '',
      args: [],
    );
  }

  /// `Remember Password`
  String get fcboardRememberPassword {
    return Intl.message(
      'Remember Password',
      name: 'fcboardRememberPassword',
      desc: '',
      args: [],
    );
  }

  /// `Forgot Password`
  String get fcboardForgotPassword {
    return Intl.message(
      'Forgot Password',
      name: 'fcboardForgotPassword',
      desc: '',
      args: [],
    );
  }

  /// `Login successful`
  String get fcboardLoginSuccess {
    return Intl.message(
      'Login successful',
      name: 'fcboardLoginSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Login failed`
  String get fcboardLoginFailed {
    return Intl.message(
      'Login failed',
      name: 'fcboardLoginFailed',
      desc: '',
      args: [],
    );
  }

  /// `Registration successful! Redirecting to login page...`
  String get fcboardRegisterSuccess {
    return Intl.message(
      'Registration successful! Redirecting to login page...',
      name: 'fcboardRegisterSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Registration failed`
  String get fcboardRegisterFailed {
    return Intl.message(
      'Registration failed',
      name: 'fcboardRegisterFailed',
      desc: '',
      args: [],
    );
  }

  /// `Confirm sign out`
  String get fcboardLogoutConfirmTitle {
    return Intl.message(
      'Confirm sign out',
      name: 'fcboardLogoutConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to sign out? You will need to sign in again.`
  String get fcboardLogoutConfirmContent {
    return Intl.message(
      'Are you sure you want to sign out? You will need to sign in again.',
      name: 'fcboardLogoutConfirmContent',
      desc: '',
      args: [],
    );
  }

  /// `Sign-in protection is active`
  String get fcboardLogoutProtectedTitle {
    return Intl.message(
      'Sign-in protection is active',
      name: 'fcboardLogoutProtectedTitle',
      desc: '',
      args: [],
    );
  }

  /// `The service connection is currently unstable. Signing out may prevent you from signing in again for a while. Keep this session until the service recovers.`
  String get fcboardLogoutProtectedContent {
    return Intl.message(
      'The service connection is currently unstable. Signing out may prevent you from signing in again for a while. Keep this session until the service recovers.',
      name: 'fcboardLogoutProtectedContent',
      desc: '',
      args: [],
    );
  }

  /// `Sign out anyway`
  String get fcboardLogoutForceAction {
    return Intl.message(
      'Sign out anyway',
      name: 'fcboardLogoutForceAction',
      desc: '',
      args: [],
    );
  }

  /// `Confirm forced sign-out`
  String get fcboardLogoutForceConfirmTitle {
    return Intl.message(
      'Confirm forced sign-out',
      name: 'fcboardLogoutForceConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `Forced sign-out clears the local session and node cache. You may be unable to sign in again until the service recovers. Continue?`
  String get fcboardLogoutForceConfirmContent {
    return Intl.message(
      'Forced sign-out clears the local session and node cache. You may be unable to sign in again until the service recovers. Continue?',
      name: 'fcboardLogoutForceConfirmContent',
      desc: '',
      args: [],
    );
  }

  /// `Signed out`
  String get fcboardLogoutSuccess {
    return Intl.message(
      'Signed out',
      name: 'fcboardLogoutSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Sign out failed`
  String get fcboardLogoutFailed {
    return Intl.message(
      'Sign out failed',
      name: 'fcboardLogoutFailed',
      desc: '',
      args: [],
    );
  }

  /// `Login Expired`
  String get fcboardTokenExpiredTitle {
    return Intl.message(
      'Login Expired',
      name: 'fcboardTokenExpiredTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your login session has expired. Please login again to continue.`
  String get fcboardTokenExpiredContent {
    return Intl.message(
      'Your login session has expired. Please login again to continue.',
      name: 'fcboardTokenExpiredContent',
      desc: '',
      args: [],
    );
  }

  /// `Device Signed Out`
  String get fcboardDeviceKickedTitle {
    return Intl.message(
      'Device Signed Out',
      name: 'fcboardDeviceKickedTitle',
      desc: '',
      args: [],
    );
  }

  /// `This account signed in on another device, so this device has been disconnected. Sign in again or manage your devices to continue.`
  String get fcboardDeviceKickedContent {
    return Intl.message(
      'This account signed in on another device, so this device has been disconnected. Sign in again or manage your devices to continue.',
      name: 'fcboardDeviceKickedContent',
      desc: '',
      args: [],
    );
  }

  /// `Device Removed`
  String get fcboardDeviceSessionRevokedTitle {
    return Intl.message(
      'Device Removed',
      name: 'fcboardDeviceSessionRevokedTitle',
      desc: '',
      args: [],
    );
  }

  /// `This device's login access was removed and its connection was stopped. Sign in again to continue.`
  String get fcboardDeviceSessionRevokedContent {
    return Intl.message(
      'This device\'s login access was removed and its connection was stopped. Sign in again to continue.',
      name: 'fcboardDeviceSessionRevokedContent',
      desc: '',
      args: [],
    );
  }

  /// `Login Again`
  String get fcboardRelogin {
    return Intl.message(
      'Login Again',
      name: 'fcboardRelogin',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get fcboardCancel {
    return Intl.message('Cancel', name: 'fcboardCancel', desc: '', args: []);
  }

  /// `Confirm`
  String get fcboardConfirm {
    return Intl.message('Confirm', name: 'fcboardConfirm', desc: '', args: []);
  }

  /// `Store`
  String get fcboardPlans {
    return Intl.message('Store', name: 'fcboardPlans', desc: '', args: []);
  }

  /// `Subscription`
  String get fcboardSubscription {
    return Intl.message(
      'Subscription',
      name: 'fcboardSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Current node`
  String get fcboardCurrentNode {
    return Intl.message(
      'Current node',
      name: 'fcboardCurrentNode',
      desc: '',
      args: [],
    );
  }

  /// `Node Name`
  String get fcboardNodeName {
    return Intl.message(
      'Node Name',
      name: 'fcboardNodeName',
      desc: '',
      args: [],
    );
  }

  /// `Group`
  String get fcboardGroup {
    return Intl.message('Group', name: 'fcboardGroup', desc: '', args: []);
  }

  /// `Profile`
  String get fcboardProfile {
    return Intl.message('Profile', name: 'fcboardProfile', desc: '', args: []);
  }

  /// `Local IP`
  String get fcboardLocalIP {
    return Intl.message('Local IP', name: 'fcboardLocalIP', desc: '', args: []);
  }

  /// `Getting...`
  String get fcboardGettingIP {
    return Intl.message(
      'Getting...',
      name: 'fcboardGettingIP',
      desc: '',
      args: [],
    );
  }

  /// `Unknown User`
  String get fcboardUnknownUser {
    return Intl.message(
      'Unknown User',
      name: 'fcboardUnknownUser',
      desc: '',
      args: [],
    );
  }

  /// `Logged In`
  String get fcboardLoggedIn {
    return Intl.message(
      'Logged In',
      name: 'fcboardLoggedIn',
      desc: '',
      args: [],
    );
  }

  /// `Not Logged In`
  String get fcboardNotLoggedIn {
    return Intl.message(
      'Not Logged In',
      name: 'fcboardNotLoggedIn',
      desc: '',
      args: [],
    );
  }

  /// `Unselected`
  String get fcboardUnselected {
    return Intl.message(
      'Unselected',
      name: 'fcboardUnselected',
      desc: '',
      args: [],
    );
  }

  /// `None`
  String get fcboardNone {
    return Intl.message('None', name: 'fcboardNone', desc: '', args: []);
  }

  /// `Plans`
  String get fcboardPlanInfo {
    return Intl.message('Plans', name: 'fcboardPlanInfo', desc: '', args: []);
  }

  /// `Subscription purchase`
  String get fcboardSubscriptionPurchase {
    return Intl.message(
      'Subscription purchase',
      name: 'fcboardSubscriptionPurchase',
      desc: '',
      args: [],
    );
  }

  /// `Buy Now`
  String get fcboardBuyNow {
    return Intl.message('Buy Now', name: 'fcboardBuyNow', desc: '', args: []);
  }

  /// `Retry`
  String get fcboardRetry {
    return Intl.message('Retry', name: 'fcboardRetry', desc: '', args: []);
  }

  /// `Refresh`
  String get fcboardRefresh {
    return Intl.message('Refresh', name: 'fcboardRefresh', desc: '', args: []);
  }

  /// `Copy Link`
  String get fcboardCopyLink {
    return Intl.message(
      'Copy Link',
      name: 'fcboardCopyLink',
      desc: '',
      args: [],
    );
  }

  /// `Subscription link copied to clipboard`
  String get fcboardSubscriptionCopied {
    return Intl.message(
      'Subscription link copied to clipboard',
      name: 'fcboardSubscriptionCopied',
      desc: '',
      args: [],
    );
  }

  /// `Reload`
  String get fcboardReload {
    return Intl.message('Reload', name: 'fcboardReload', desc: '', args: []);
  }

  /// `Processing...`
  String get fcboardProcessing {
    return Intl.message(
      'Processing...',
      name: 'fcboardProcessing',
      desc: '',
      args: [],
    );
  }

  /// `Please select purchase period`
  String get fcboardSelectPeriod {
    return Intl.message(
      'Please select purchase period',
      name: 'fcboardSelectPeriod',
      desc: '',
      args: [],
    );
  }

  /// `Operation failed`
  String get fcboardOperationFailed {
    return Intl.message(
      'Operation failed',
      name: 'fcboardOperationFailed',
      desc: '',
      args: [],
    );
  }

  /// `Failed to open payment page`
  String get fcboardOpenPaymentFailed {
    return Intl.message(
      'Failed to open payment page',
      name: 'fcboardOpenPaymentFailed',
      desc: '',
      args: [],
    );
  }

  /// `1. Payment page has been opened automatically`
  String get fcboardPaymentInstructions1 {
    return Intl.message(
      '1. Payment page has been opened automatically',
      name: 'fcboardPaymentInstructions1',
      desc: '',
      args: [],
    );
  }

  /// `2. Please complete payment in your browser`
  String get fcboardPaymentInstructions2 {
    return Intl.message(
      '2. Please complete payment in your browser',
      name: 'fcboardPaymentInstructions2',
      desc: '',
      args: [],
    );
  }

  /// `3. Return to app after payment, system will detect automatically`
  String get fcboardPaymentInstructions3 {
    return Intl.message(
      '3. Return to app after payment, system will detect automatically',
      name: 'fcboardPaymentInstructions3',
      desc: '',
      args: [],
    );
  }

  /// `Order number`
  String get fcboardOrderNumber {
    return Intl.message(
      'Order number',
      name: 'fcboardOrderNumber',
      desc: '',
      args: [],
    );
  }

  /// `Reopen Payment`
  String get fcboardReopenPayment {
    return Intl.message(
      'Reopen Payment',
      name: 'fcboardReopenPayment',
      desc: '',
      args: [],
    );
  }

  /// `Copy Link`
  String get fcboardCopyPaymentLink {
    return Intl.message(
      'Copy Link',
      name: 'fcboardCopyPaymentLink',
      desc: '',
      args: [],
    );
  }

  /// `Payment Complete`
  String get fcboardPaymentComplete {
    return Intl.message(
      'Payment Complete',
      name: 'fcboardPaymentComplete',
      desc: '',
      args: [],
    );
  }

  /// `Cancel payment`
  String get fcboardCancelPayment {
    return Intl.message(
      'Cancel payment',
      name: 'fcboardCancelPayment',
      desc: '',
      args: [],
    );
  }

  /// `Payment successful`
  String get fcboardPaymentSuccess {
    return Intl.message(
      'Payment successful',
      name: 'fcboardPaymentSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Payment cancelled`
  String get fcboardPaymentCancelled {
    return Intl.message(
      'Payment cancelled',
      name: 'fcboardPaymentCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Order not found`
  String get fcboardOrderNotFound {
    return Intl.message(
      'Order not found',
      name: 'fcboardOrderNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Failed to check payment status`
  String get fcboardCheckPaymentFailed {
    return Intl.message(
      'Failed to check payment status',
      name: 'fcboardCheckPaymentFailed',
      desc: '',
      args: [],
    );
  }

  /// `Payment completed!`
  String get fcboardPaymentCompleted {
    return Intl.message(
      'Payment completed!',
      name: 'fcboardPaymentCompleted',
      desc: '',
      args: [],
    );
  }

  /// `No plans available`
  String get fcboardNoPlansAvailable {
    return Intl.message(
      'No plans available',
      name: 'fcboardNoPlansAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Back`
  String get fcboardBack {
    return Intl.message('Back', name: 'fcboardBack', desc: '', args: []);
  }

  /// `Copy failed`
  String get fcboardCopyFailed {
    return Intl.message(
      'Copy failed',
      name: 'fcboardCopyFailed',
      desc: '',
      args: [],
    );
  }

  /// `Payment link copied to clipboard`
  String get fcboardPaymentLinkCopied {
    return Intl.message(
      'Payment link copied to clipboard',
      name: 'fcboardPaymentLinkCopied',
      desc: '',
      args: [],
    );
  }

  /// `Failed to open payment link`
  String get fcboardOpenPaymentLinkFailed {
    return Intl.message(
      'Failed to open payment link',
      name: 'fcboardOpenPaymentLinkFailed',
      desc: '',
      args: [],
    );
  }

  /// `Send Verification Code`
  String get fcboardSendVerificationCode {
    return Intl.message(
      'Send Verification Code',
      name: 'fcboardSendVerificationCode',
      desc: '',
      args: [],
    );
  }

  /// `Enable TUN`
  String get fcboardEnableTun {
    return Intl.message(
      'Enable TUN',
      name: 'fcboardEnableTun',
      desc: '',
      args: [],
    );
  }

  /// `Previous`
  String get fcboardPrevious {
    return Intl.message(
      'Previous',
      name: 'fcboardPrevious',
      desc: '',
      args: [],
    );
  }

  /// `Next`
  String get fcboardNext {
    return Intl.message('Next', name: 'fcboardNext', desc: '', args: []);
  }

  /// `Later`
  String get fcboardLater {
    return Intl.message('Later', name: 'fcboardLater', desc: '', args: []);
  }

  /// `Clear error`
  String get fcboardClearError {
    return Intl.message(
      'Clear error',
      name: 'fcboardClearError',
      desc: '',
      args: [],
    );
  }

  /// `Update Later`
  String get fcboardUpdateLater {
    return Intl.message(
      'Update Later',
      name: 'fcboardUpdateLater',
      desc: '',
      args: [],
    );
  }

  /// `Force update`
  String get fcboardForceUpdate {
    return Intl.message(
      'Force update',
      name: 'fcboardForceUpdate',
      desc: '',
      args: [],
    );
  }

  /// `New version found`
  String get fcboardNewVersionFound {
    return Intl.message(
      'New version found',
      name: 'fcboardNewVersionFound',
      desc: '',
      args: [],
    );
  }

  /// `Current version`
  String get fcboardCurrentVersion {
    return Intl.message(
      'Current version',
      name: 'fcboardCurrentVersion',
      desc: '',
      args: [],
    );
  }

  /// `Update content:`
  String get fcboardUpdateContent {
    return Intl.message(
      'Update content:',
      name: 'fcboardUpdateContent',
      desc: '',
      args: [],
    );
  }

  /// `Must update`
  String get fcboardMustUpdate {
    return Intl.message(
      'Must update',
      name: 'fcboardMustUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Update Now`
  String get fcboardUpdateNow {
    return Intl.message(
      'Update Now',
      name: 'fcboardUpdateNow',
      desc: '',
      args: [],
    );
  }

  /// `No subscription information`
  String get fcboardNoSubscriptionInfo {
    return Intl.message(
      'No subscription information',
      name: 'fcboardNoSubscriptionInfo',
      desc: '',
      args: [],
    );
  }

  /// `Please login to view subscription usage`
  String get fcboardLoginToViewSubscription {
    return Intl.message(
      'Please login to view subscription usage',
      name: 'fcboardLoginToViewSubscription',
      desc: '',
      args: [],
    );
  }

  /// `No available subscription`
  String get fcboardNoAvailableSubscription {
    return Intl.message(
      'No available subscription',
      name: 'fcboardNoAvailableSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Please purchase a subscription to use`
  String get fcboardPurchaseSubscriptionToUse {
    return Intl.message(
      'Please purchase a subscription to use',
      name: 'fcboardPurchaseSubscriptionToUse',
      desc: '',
      args: [],
    );
  }

  /// `Subscription expired`
  String get fcboardSubscriptionExpired {
    return Intl.message(
      'Subscription expired',
      name: 'fcboardSubscriptionExpired',
      desc: '',
      args: [],
    );
  }

  /// `Please renew to continue using`
  String get fcboardRenewToContinue {
    return Intl.message(
      'Please renew to continue using',
      name: 'fcboardRenewToContinue',
      desc: '',
      args: [],
    );
  }

  /// `Traffic exhausted`
  String get fcboardTrafficExhausted {
    return Intl.message(
      'Traffic exhausted',
      name: 'fcboardTrafficExhausted',
      desc: '',
      args: [],
    );
  }

  /// `Please buy more traffic or upgrade plan`
  String get fcboardBuyMoreTrafficOrUpgrade {
    return Intl.message(
      'Please buy more traffic or upgrade plan',
      name: 'fcboardBuyMoreTrafficOrUpgrade',
      desc: '',
      args: [],
    );
  }

  /// `Expiry time`
  String get fcboardExpiryTime {
    return Intl.message(
      'Expiry time',
      name: 'fcboardExpiryTime',
      desc: '',
      args: [],
    );
  }

  /// `Used`
  String get fcboardUsed {
    return Intl.message('Used', name: 'fcboardUsed', desc: '', args: []);
  }

  /// `Used`
  String get fcboardUsedTraffic {
    return Intl.message('Used', name: 'fcboardUsedTraffic', desc: '', args: []);
  }

  /// `Total`
  String get fcboardTotalTraffic {
    return Intl.message(
      'Total',
      name: 'fcboardTotalTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Expires`
  String get fcboardValidityPeriod {
    return Intl.message(
      'Expires',
      name: 'fcboardValidityPeriod',
      desc: '',
      args: [],
    );
  }

  /// `days`
  String get fcboardDays {
    return Intl.message('days', name: 'fcboardDays', desc: '', args: []);
  }

  /// `Monthly`
  String get fcboardMonthlyPayment {
    return Intl.message(
      'Monthly',
      name: 'fcboardMonthlyPayment',
      desc: '',
      args: [],
    );
  }

  /// `Monthly renewal`
  String get fcboardMonthlyRenewal {
    return Intl.message(
      'Monthly renewal',
      name: 'fcboardMonthlyRenewal',
      desc: '',
      args: [],
    );
  }

  /// `Quarterly`
  String get fcboardQuarterlyPayment {
    return Intl.message(
      'Quarterly',
      name: 'fcboardQuarterlyPayment',
      desc: '',
      args: [],
    );
  }

  /// `3-month cycle`
  String get fcboardThreeMonthCycle {
    return Intl.message(
      '3-month cycle',
      name: 'fcboardThreeMonthCycle',
      desc: '',
      args: [],
    );
  }

  /// `Half-yearly`
  String get fcboardHalfYearlyPayment {
    return Intl.message(
      'Half-yearly',
      name: 'fcboardHalfYearlyPayment',
      desc: '',
      args: [],
    );
  }

  /// `6-month cycle`
  String get fcboardSixMonthCycle {
    return Intl.message(
      '6-month cycle',
      name: 'fcboardSixMonthCycle',
      desc: '',
      args: [],
    );
  }

  /// `Yearly`
  String get fcboardYearlyPayment {
    return Intl.message(
      'Yearly',
      name: 'fcboardYearlyPayment',
      desc: '',
      args: [],
    );
  }

  /// `12-month cycle`
  String get fcboardTwelveMonthCycle {
    return Intl.message(
      '12-month cycle',
      name: 'fcboardTwelveMonthCycle',
      desc: '',
      args: [],
    );
  }

  /// `Two-year`
  String get fcboardTwoYearPayment {
    return Intl.message(
      'Two-year',
      name: 'fcboardTwoYearPayment',
      desc: '',
      args: [],
    );
  }

  /// `24-month cycle`
  String get fcboardTwentyFourMonthCycle {
    return Intl.message(
      '24-month cycle',
      name: 'fcboardTwentyFourMonthCycle',
      desc: '',
      args: [],
    );
  }

  /// `Three-year`
  String get fcboardThreeYearPayment {
    return Intl.message(
      'Three-year',
      name: 'fcboardThreeYearPayment',
      desc: '',
      args: [],
    );
  }

  /// `36-month cycle`
  String get fcboardThirtySixMonthCycle {
    return Intl.message(
      '36-month cycle',
      name: 'fcboardThirtySixMonthCycle',
      desc: '',
      args: [],
    );
  }

  /// `One-time`
  String get fcboardOneTimePayment {
    return Intl.message(
      'One-time',
      name: 'fcboardOneTimePayment',
      desc: '',
      args: [],
    );
  }

  /// `Buyout plan`
  String get fcboardBuyoutPlan {
    return Intl.message(
      'Buyout plan',
      name: 'fcboardBuyoutPlan',
      desc: '',
      args: [],
    );
  }

  /// `Please select payment period`
  String get fcboardPleaseSelectPaymentPeriod {
    return Intl.message(
      'Please select payment period',
      name: 'fcboardPleaseSelectPaymentPeriod',
      desc: '',
      args: [],
    );
  }

  /// `Order creation failed`
  String get fcboardOrderCreationFailed {
    return Intl.message(
      'Order creation failed',
      name: 'fcboardOrderCreationFailed',
      desc: '',
      args: [],
    );
  }

  /// `Failed to open payment page`
  String get fcboardFailedToOpenPaymentPage {
    return Intl.message(
      'Failed to open payment page',
      name: 'fcboardFailedToOpenPaymentPage',
      desc: '',
      args: [],
    );
  }

  /// `Select payment period`
  String get fcboardSelectPaymentPeriod {
    return Intl.message(
      'Select payment period',
      name: 'fcboardSelectPaymentPeriod',
      desc: '',
      args: [],
    );
  }

  /// `Select payment method`
  String get fcboardSelectPaymentMethod {
    return Intl.message(
      'Select payment method',
      name: 'fcboardSelectPaymentMethod',
      desc: '',
      args: [],
    );
  }

  /// `Processing fee`
  String get fcboardHandlingFee {
    return Intl.message(
      'Processing fee',
      name: 'fcboardHandlingFee',
      desc: '',
      args: [],
    );
  }

  /// `Coupon not yet active`
  String get fcboardCouponNotYetActive {
    return Intl.message(
      'Coupon not yet active',
      name: 'fcboardCouponNotYetActive',
      desc: '',
      args: [],
    );
  }

  /// `Coupon expired`
  String get fcboardCouponExpired {
    return Intl.message(
      'Coupon expired',
      name: 'fcboardCouponExpired',
      desc: '',
      args: [],
    );
  }

  /// `Unsupported coupon type`
  String get fcboardUnsupportedCouponType {
    return Intl.message(
      'Unsupported coupon type',
      name: 'fcboardUnsupportedCouponType',
      desc: '',
      args: [],
    );
  }

  /// `Invalid or expired coupon code`
  String get fcboardInvalidOrExpiredCoupon {
    return Intl.message(
      'Invalid or expired coupon code',
      name: 'fcboardInvalidOrExpiredCoupon',
      desc: '',
      args: [],
    );
  }

  /// `Validation failed`
  String get fcboardValidationFailed {
    return Intl.message(
      'Validation failed',
      name: 'fcboardValidationFailed',
      desc: '',
      args: [],
    );
  }

  /// `Balance`
  String get fcboardAccountBalance {
    return Intl.message(
      'Balance',
      name: 'fcboardAccountBalance',
      desc: '',
      args: [],
    );
  }

  /// `Deductible during payment`
  String get fcboardDeductibleDuringPayment {
    return Intl.message(
      'Deductible during payment',
      name: 'fcboardDeductibleDuringPayment',
      desc: '',
      args: [],
    );
  }

  /// `Coupon (optional)`
  String get fcboardCouponOptional {
    return Intl.message(
      'Coupon (optional)',
      name: 'fcboardCouponOptional',
      desc: '',
      args: [],
    );
  }

  /// `Discounted`
  String get fcboardDiscounted {
    return Intl.message(
      'Discounted',
      name: 'fcboardDiscounted',
      desc: '',
      args: [],
    );
  }

  /// `Enter coupon code`
  String get fcboardEnterCouponCode {
    return Intl.message(
      'Enter coupon code',
      name: 'fcboardEnterCouponCode',
      desc: '',
      args: [],
    );
  }

  /// `Verify`
  String get fcboardVerify {
    return Intl.message('Verify', name: 'fcboardVerify', desc: '', args: []);
  }

  /// `Purchase subscription`
  String get fcboardPurchaseSubscription {
    return Intl.message(
      'Purchase subscription',
      name: 'fcboardPurchaseSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Traffic`
  String get fcboardTraffic {
    return Intl.message('Traffic', name: 'fcboardTraffic', desc: '', args: []);
  }

  /// `Speed`
  String get fcboardSpeedLimit {
    return Intl.message('Speed', name: 'fcboardSpeedLimit', desc: '', args: []);
  }

  /// `Unlimited`
  String get fcboardUnlimited {
    return Intl.message(
      'Unlimited',
      name: 'fcboardUnlimited',
      desc: '',
      args: [],
    );
  }

  /// `Confirm purchase`
  String get fcboardConfirmPurchase {
    return Intl.message(
      'Confirm purchase',
      name: 'fcboardConfirmPurchase',
      desc: '',
      args: [],
    );
  }

  /// `Auto-opening payment page, please return to app after payment`
  String get fcboardAutoOpeningPaymentPage {
    return Intl.message(
      'Auto-opening payment page, please return to app after payment',
      name: 'fcboardAutoOpeningPaymentPage',
      desc: '',
      args: [],
    );
  }

  /// `Payment page opened in browser, please return to app after payment`
  String get fcboardPaymentPageOpenedInBrowser {
    return Intl.message(
      'Payment page opened in browser, please return to app after payment',
      name: 'fcboardPaymentPageOpenedInBrowser',
      desc: '',
      args: [],
    );
  }

  /// `Failed to open payment link`
  String get fcboardFailedToOpenPaymentLink {
    return Intl.message(
      'Failed to open payment link',
      name: 'fcboardFailedToOpenPaymentLink',
      desc: '',
      args: [],
    );
  }

  /// `🎉 Payment successful!`
  String get fcboardPaymentSuccessful {
    return Intl.message(
      '🎉 Payment successful!',
      name: 'fcboardPaymentSuccessful',
      desc: '',
      args: [],
    );
  }

  /// `Waiting for payment`
  String get fcboardWaitingForPayment {
    return Intl.message(
      'Waiting for payment',
      name: 'fcboardWaitingForPayment',
      desc: '',
      args: [],
    );
  }

  /// `Pending payment`
  String get fcboardOrderStatusPending {
    return Intl.message(
      'Pending payment',
      name: 'fcboardOrderStatusPending',
      desc: '',
      args: [],
    );
  }

  /// `Failed to check payment status`
  String get fcboardFailedToCheckPaymentStatus {
    return Intl.message(
      'Failed to check payment status',
      name: 'fcboardFailedToCheckPaymentStatus',
      desc: '',
      args: [],
    );
  }

  /// `Payment gateway`
  String get fcboardPaymentGateway {
    return Intl.message(
      'Payment gateway',
      name: 'fcboardPaymentGateway',
      desc: '',
      args: [],
    );
  }

  /// `Return`
  String get fcboardReturn {
    return Intl.message('Return', name: 'fcboardReturn', desc: '', args: []);
  }

  /// `Payment information`
  String get fcboardPaymentInfo {
    return Intl.message(
      'Payment information',
      name: 'fcboardPaymentInfo',
      desc: '',
      args: [],
    );
  }

  /// `Payment link`
  String get fcboardPaymentLink {
    return Intl.message(
      'Payment link',
      name: 'fcboardPaymentLink',
      desc: '',
      args: [],
    );
  }

  /// `Click to copy`
  String get fcboardClickToCopy {
    return Intl.message(
      'Click to copy',
      name: 'fcboardClickToCopy',
      desc: '',
      args: [],
    );
  }

  /// `Auto-detect payment status`
  String get fcboardAutoDetectPaymentStatus {
    return Intl.message(
      'Auto-detect payment status',
      name: 'fcboardAutoDetectPaymentStatus',
      desc: '',
      args: [],
    );
  }

  /// `System checks every 5 seconds, will redirect automatically after payment`
  String get fcboardAutoCheckEvery5Seconds {
    return Intl.message(
      'System checks every 5 seconds, will redirect automatically after payment',
      name: 'fcboardAutoCheckEvery5Seconds',
      desc: '',
      args: [],
    );
  }

  /// `Stop`
  String get fcboardStop {
    return Intl.message('Stop', name: 'fcboardStop', desc: '', args: []);
  }

  /// `Operation tips`
  String get fcboardOperationTips {
    return Intl.message(
      'Operation tips',
      name: 'fcboardOperationTips',
      desc: '',
      args: [],
    );
  }

  /// `1. Payment page has been opened automatically`
  String get fcboardPaymentPageAutoOpened {
    return Intl.message(
      '1. Payment page has been opened automatically',
      name: 'fcboardPaymentPageAutoOpened',
      desc: '',
      args: [],
    );
  }

  /// `2. Please complete payment in your browser`
  String get fcboardCompletePaymentInBrowser {
    return Intl.message(
      '2. Please complete payment in your browser',
      name: 'fcboardCompletePaymentInBrowser',
      desc: '',
      args: [],
    );
  }

  /// `3. Return to app after payment, system will detect automatically`
  String get fcboardReturnAfterPaymentAutoDetect {
    return Intl.message(
      '3. Return to app after payment, system will detect automatically',
      name: 'fcboardReturnAfterPaymentAutoDetect',
      desc: '',
      args: [],
    );
  }

  /// `To reopen, click the \"Reopen\" button below`
  String get fcboardReopenPaymentPageTip {
    return Intl.message(
      'To reopen, click the \\"Reopen\\" button below',
      name: 'fcboardReopenPaymentPageTip',
      desc: '',
      args: [],
    );
  }

  /// `If browser doesn't open automatically, click \"Reopen\" or copy link manually`
  String get fcboardBrowserNotOpenedTip {
    return Intl.message(
      'If browser doesn\'t open automatically, click \\"Reopen\\" or copy link manually',
      name: 'fcboardBrowserNotOpenedTip',
      desc: '',
      args: [],
    );
  }

  /// `Reopen`
  String get fcboardReopen {
    return Intl.message('Reopen', name: 'fcboardReopen', desc: '', args: []);
  }

  /// `Checking`
  String get fcboardChecking {
    return Intl.message(
      'Checking',
      name: 'fcboardChecking',
      desc: '',
      args: [],
    );
  }

  /// `Check status`
  String get fcboardCheckStatus {
    return Intl.message(
      'Check status',
      name: 'fcboardCheckStatus',
      desc: '',
      args: [],
    );
  }

  /// `Creating order`
  String get fcboardCreatingOrder {
    return Intl.message(
      'Creating order',
      name: 'fcboardCreatingOrder',
      desc: '',
      args: [],
    );
  }

  /// `Loading payment page`
  String get fcboardLoadingPaymentPage {
    return Intl.message(
      'Loading payment page',
      name: 'fcboardLoadingPaymentPage',
      desc: '',
      args: [],
    );
  }

  /// `Payment method verified`
  String get fcboardPaymentMethodVerified {
    return Intl.message(
      'Payment method verified',
      name: 'fcboardPaymentMethodVerified',
      desc: '',
      args: [],
    );
  }

  /// `Waiting for payment completion`
  String get fcboardWaitingPaymentCompletion {
    return Intl.message(
      'Waiting for payment completion',
      name: 'fcboardWaitingPaymentCompletion',
      desc: '',
      args: [],
    );
  }

  /// `We are creating a new order for you, please wait`
  String get fcboardCreatingOrderPleaseWait {
    return Intl.message(
      'We are creating a new order for you, please wait',
      name: 'fcboardCreatingOrderPleaseWait',
      desc: '',
      args: [],
    );
  }

  /// `Preparing payment page, redirecting soon`
  String get fcboardPreparingPaymentPage {
    return Intl.message(
      'Preparing payment page, redirecting soon',
      name: 'fcboardPreparingPaymentPage',
      desc: '',
      args: [],
    );
  }

  /// `Payment method verified, preparing to redirect to payment page`
  String get fcboardPaymentMethodVerifiedPreparing {
    return Intl.message(
      'Payment method verified, preparing to redirect to payment page',
      name: 'fcboardPaymentMethodVerifiedPreparing',
      desc: '',
      args: [],
    );
  }

  /// `Payment page opened, please complete payment and return to app`
  String get fcboardPaymentPageOpenedCompleteAndReturn {
    return Intl.message(
      'Payment page opened, please complete payment and return to app',
      name: 'fcboardPaymentPageOpenedCompleteAndReturn',
      desc: '',
      args: [],
    );
  }

  /// `Congratulations! Your subscription has been successfully purchased and activated`
  String get fcboardCongratulationsSubscriptionActivated {
    return Intl.message(
      'Congratulations! Your subscription has been successfully purchased and activated',
      name: 'fcboardCongratulationsSubscriptionActivated',
      desc: '',
      args: [],
    );
  }

  /// `Handle later`
  String get fcboardHandleLater {
    return Intl.message(
      'Handle later',
      name: 'fcboardHandleLater',
      desc: '',
      args: [],
    );
  }

  /// `Subscription link copied to clipboard`
  String get fcboardSubscriptionLinkCopied {
    return Intl.message(
      'Subscription link copied to clipboard',
      name: 'fcboardSubscriptionLinkCopied',
      desc: '',
      args: [],
    );
  }

  /// `Subscription information`
  String get fcboardSubscriptionInfo {
    return Intl.message(
      'Subscription information',
      name: 'fcboardSubscriptionInfo',
      desc: '',
      args: [],
    );
  }

  /// `Failed to get subscription information`
  String get fcboardFailedToGetSubscriptionInfo {
    return Intl.message(
      'Failed to get subscription information',
      name: 'fcboardFailedToGetSubscriptionInfo',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get fcboardRetryGet {
    return Intl.message('Retry', name: 'fcboardRetryGet', desc: '', args: []);
  }

  /// `Subscription link`
  String get fcboardSubscriptionLink {
    return Intl.message(
      'Subscription link',
      name: 'fcboardSubscriptionLink',
      desc: '',
      args: [],
    );
  }

  /// `Usage instructions`
  String get fcboardUsageInstructions {
    return Intl.message(
      'Usage instructions',
      name: 'fcboardUsageInstructions',
      desc: '',
      args: [],
    );
  }

  /// `Copy the subscription link above`
  String get fcboardCopySubscriptionLinkAbove {
    return Intl.message(
      'Copy the subscription link above',
      name: 'fcboardCopySubscriptionLinkAbove',
      desc: '',
      args: [],
    );
  }

  /// `Add this subscription link to your configuration`
  String get fcboardAddLinkToConfig {
    return Intl.message(
      'Add this subscription link to your configuration',
      name: 'fcboardAddLinkToConfig',
      desc: '',
      args: [],
    );
  }

  /// `Update subscription regularly to get latest nodes`
  String get fcboardUpdateSubscriptionRegularly {
    return Intl.message(
      'Update subscription regularly to get latest nodes',
      name: 'fcboardUpdateSubscriptionRegularly',
      desc: '',
      args: [],
    );
  }

  /// `Please keep your subscription link safe and don't share with others`
  String get fcboardKeepSubscriptionLinkSafe {
    return Intl.message(
      'Please keep your subscription link safe and don\'t share with others',
      name: 'fcboardKeepSubscriptionLinkSafe',
      desc: '',
      args: [],
    );
  }

  /// `Loading failed`
  String get fcboardLoadingFailed {
    return Intl.message(
      'Loading failed',
      name: 'fcboardLoadingFailed',
      desc: '',
      args: [],
    );
  }

  /// `No subscription plans`
  String get fcboardNoSubscriptionPlans {
    return Intl.message(
      'No subscription plans',
      name: 'fcboardNoSubscriptionPlans',
      desc: '',
      args: [],
    );
  }

  /// `Connection timeout, please check network connection`
  String get fcboardConnectionTimeout {
    return Intl.message(
      'Connection timeout, please check network connection',
      name: 'fcboardConnectionTimeout',
      desc: '',
      args: [],
    );
  }

  /// `No internet connection, please check network settings`
  String get fcboardNoInternetConnection {
    return Intl.message(
      'No internet connection, please check network settings',
      name: 'fcboardNoInternetConnection',
      desc: '',
      args: [],
    );
  }

  /// `Server error`
  String get fcboardServerError {
    return Intl.message(
      'Server error',
      name: 'fcboardServerError',
      desc: '',
      args: [],
    );
  }

  /// `Invalid username or password`
  String get fcboardInvalidCredentials {
    return Intl.message(
      'Invalid username or password',
      name: 'fcboardInvalidCredentials',
      desc: '',
      args: [],
    );
  }

  /// `Login expired, please login again`
  String get fcboardLoginExpired {
    return Intl.message(
      'Login expired, please login again',
      name: 'fcboardLoginExpired',
      desc: '',
      args: [],
    );
  }

  /// `Unauthorized access, please login first`
  String get fcboardUnauthorizedAccess {
    return Intl.message(
      'Unauthorized access, please login first',
      name: 'fcboardUnauthorizedAccess',
      desc: '',
      args: [],
    );
  }

  /// `Plan not found`
  String get fcboardPlanNotFound {
    return Intl.message(
      'Plan not found',
      name: 'fcboardPlanNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Payment failed`
  String get fcboardPaymentFailed {
    return Intl.message(
      'Payment failed',
      name: 'fcboardPaymentFailed',
      desc: '',
      args: [],
    );
  }

  /// `Insufficient balance`
  String get fcboardInsufficientBalance {
    return Intl.message(
      'Insufficient balance',
      name: 'fcboardInsufficientBalance',
      desc: '',
      args: [],
    );
  }

  /// `Invalid response format from server`
  String get fcboardInvalidResponseFormat {
    return Intl.message(
      'Invalid response format from server',
      name: 'fcboardInvalidResponseFormat',
      desc: '',
      args: [],
    );
  }

  /// `Missing required field`
  String get fcboardMissingRequiredField {
    return Intl.message(
      'Missing required field',
      name: 'fcboardMissingRequiredField',
      desc: '',
      args: [],
    );
  }

  /// `API URL not configured`
  String get fcboardApiUrlNotConfigured {
    return Intl.message(
      'API URL not configured',
      name: 'fcboardApiUrlNotConfigured',
      desc: '',
      args: [],
    );
  }

  /// `Configuration error`
  String get fcboardConfigurationError {
    return Intl.message(
      'Configuration error',
      name: 'fcboardConfigurationError',
      desc: '',
      args: [],
    );
  }

  /// `Testing`
  String get fcboardTesting {
    return Intl.message('Testing', name: 'fcboardTesting', desc: '', args: []);
  }

  /// `Auto testing`
  String get fcboardAutoTesting {
    return Intl.message(
      'Auto testing',
      name: 'fcboardAutoTesting',
      desc: '',
      args: [],
    );
  }

  /// `Timeout`
  String get fcboardTimeout {
    return Intl.message('Timeout', name: 'fcboardTimeout', desc: '', args: []);
  }

  /// `Excellent`
  String get fcboardExcellent {
    return Intl.message(
      'Excellent',
      name: 'fcboardExcellent',
      desc: '',
      args: [],
    );
  }

  /// `Good`
  String get fcboardGood {
    return Intl.message('Good', name: 'fcboardGood', desc: '', args: []);
  }

  /// `Fair`
  String get fcboardFair {
    return Intl.message('Fair', name: 'fcboardFair', desc: '', args: []);
  }

  /// `Poor`
  String get fcboardPoor {
    return Intl.message('Poor', name: 'fcboardPoor', desc: '', args: []);
  }

  /// `Very poor`
  String get fcboardVeryPoor {
    return Intl.message(
      'Very poor',
      name: 'fcboardVeryPoor',
      desc: '',
      args: [],
    );
  }

  /// `Preparing import`
  String get fcboardPreparingImport {
    return Intl.message(
      'Preparing import',
      name: 'fcboardPreparingImport',
      desc: '',
      args: [],
    );
  }

  /// `Cleaning old configuration`
  String get fcboardCleaningOldConfig {
    return Intl.message(
      'Cleaning old configuration',
      name: 'fcboardCleaningOldConfig',
      desc: '',
      args: [],
    );
  }

  /// `Downloading configuration file`
  String get fcboardDownloadingConfig {
    return Intl.message(
      'Downloading configuration file',
      name: 'fcboardDownloadingConfig',
      desc: '',
      args: [],
    );
  }

  /// `Validating configuration format`
  String get fcboardValidatingConfigFormat {
    return Intl.message(
      'Validating configuration format',
      name: 'fcboardValidatingConfigFormat',
      desc: '',
      args: [],
    );
  }

  /// `Adding to configuration list`
  String get fcboardAddingToConfigList {
    return Intl.message(
      'Adding to configuration list',
      name: 'fcboardAddingToConfigList',
      desc: '',
      args: [],
    );
  }

  /// `Import successful`
  String get fcboardImportSuccess {
    return Intl.message(
      'Import successful',
      name: 'fcboardImportSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Import failed`
  String get fcboardImportFailed {
    return Intl.message(
      'Import failed',
      name: 'fcboardImportFailed',
      desc: '',
      args: [],
    );
  }

  /// `Network connection failed, please check network settings`
  String get fcboardNetworkConnectionFailed {
    return Intl.message(
      'Network connection failed, please check network settings',
      name: 'fcboardNetworkConnectionFailed',
      desc: '',
      args: [],
    );
  }

  /// `Configuration file download failed. Please check that your plan is active and valid.`
  String get fcboardConfigDownloadFailed {
    return Intl.message(
      'Configuration file download failed. Please check that your plan is active and valid.',
      name: 'fcboardConfigDownloadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Configuration format error, please contact service provider`
  String get fcboardConfigFormatError {
    return Intl.message(
      'Configuration format error, please contact service provider',
      name: 'fcboardConfigFormatError',
      desc: '',
      args: [],
    );
  }

  /// `Configuration save failed, please check storage space`
  String get fcboardConfigSaveFailed {
    return Intl.message(
      'Configuration save failed, please check storage space',
      name: 'fcboardConfigSaveFailed',
      desc: '',
      args: [],
    );
  }

  /// `Unknown error, please retry`
  String get fcboardUnknownErrorRetry {
    return Intl.message(
      'Unknown error, please retry',
      name: 'fcboardUnknownErrorRetry',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Mode`
  String get fcboardProxyMode {
    return Intl.message(
      'Proxy Mode',
      name: 'fcboardProxyMode',
      desc: '',
      args: [],
    );
  }

  /// `Intelligently route traffic by destination region for acceleration (recommended)`
  String get fcboardProxyModeRuleDescription {
    return Intl.message(
      'Intelligently route traffic by destination region for acceleration (recommended)',
      name: 'fcboardProxyModeRuleDescription',
      desc: '',
      args: [],
    );
  }

  /// `Route all network traffic through the proxy (recommended when specific sites are inaccessible)`
  String get fcboardProxyModeGlobalDescription {
    return Intl.message(
      'Route all network traffic through the proxy (recommended when specific sites are inaccessible)',
      name: 'fcboardProxyModeGlobalDescription',
      desc: '',
      args: [],
    );
  }

  /// `All traffic connects directly without proxy`
  String get fcboardProxyModeDirectDescription {
    return Intl.message(
      'All traffic connects directly without proxy',
      name: 'fcboardProxyModeDirectDescription',
      desc: '',
      args: [],
    );
  }

  /// `TUN enabled`
  String get fcboardTunEnabled {
    return Intl.message(
      'TUN enabled',
      name: 'fcboardTunEnabled',
      desc: '',
      args: [],
    );
  }

  /// `No available nodes`
  String get fcboardNoAvailableNodes {
    return Intl.message(
      'No available nodes',
      name: 'fcboardNoAvailableNodes',
      desc: '',
      args: [],
    );
  }

  /// `Click to setup nodes`
  String get fcboardClickToSetupNodes {
    return Intl.message(
      'Click to setup nodes',
      name: 'fcboardClickToSetupNodes',
      desc: '',
      args: [],
    );
  }

  /// `Proxy`
  String get fcboardProxy {
    return Intl.message('Proxy', name: 'fcboardProxy', desc: '', args: []);
  }

  /// `Switch`
  String get fcboardSwitch {
    return Intl.message('Switch', name: 'fcboardSwitch', desc: '', args: []);
  }

  /// `Setup`
  String get fcboardSetup {
    return Intl.message('Setup', name: 'fcboardSetup', desc: '', args: []);
  }

  /// `No available plan`
  String get fcboardNoAvailablePlan {
    return Intl.message(
      'No available plan',
      name: 'fcboardNoAvailablePlan',
      desc: '',
      args: [],
    );
  }

  /// `Subscription has expired`
  String get fcboardSubscriptionHasExpired {
    return Intl.message(
      'Subscription has expired',
      name: 'fcboardSubscriptionHasExpired',
      desc: '',
      args: [],
    );
  }

  /// `Traffic used up`
  String get fcboardTrafficUsedUp {
    return Intl.message(
      'Traffic used up',
      name: 'fcboardTrafficUsedUp',
      desc: '',
      args: [],
    );
  }

  /// `Subscription status`
  String get fcboardSubscriptionStatus {
    return Intl.message(
      'Subscription status',
      name: 'fcboardSubscriptionStatus',
      desc: '',
      args: [],
    );
  }

  /// `Refresh status`
  String get fcboardRefreshStatus {
    return Intl.message(
      'Refresh status',
      name: 'fcboardRefreshStatus',
      desc: '',
      args: [],
    );
  }

  /// `Purchase plan`
  String get fcboardPurchasePlan {
    return Intl.message(
      'Purchase plan',
      name: 'fcboardPurchasePlan',
      desc: '',
      args: [],
    );
  }

  /// `Renew plan`
  String get fcboardRenewPlan {
    return Intl.message(
      'Renew plan',
      name: 'fcboardRenewPlan',
      desc: '',
      args: [],
    );
  }

  /// `Purchase traffic`
  String get fcboardPurchaseTraffic {
    return Intl.message(
      'Purchase traffic',
      name: 'fcboardPurchaseTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Confirm`
  String get fcboardConfirmAction {
    return Intl.message(
      'Confirm',
      name: 'fcboardConfirmAction',
      desc: '',
      args: [],
    );
  }

  /// `After purchasing a plan, you will enjoy:`
  String get fcboardAfterPurchasingPlan {
    return Intl.message(
      'After purchasing a plan, you will enjoy:',
      name: 'fcboardAfterPurchasingPlan',
      desc: '',
      args: [],
    );
  }

  /// `High-speed network`
  String get fcboardHighSpeedNetwork {
    return Intl.message(
      'High-speed network',
      name: 'fcboardHighSpeedNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Enjoy fast network experience`
  String get fcboardEnjoyFastNetworkExperience {
    return Intl.message(
      'Enjoy fast network experience',
      name: 'fcboardEnjoyFastNetworkExperience',
      desc: '',
      args: [],
    );
  }

  /// `Secure encryption`
  String get fcboardSecureEncryption {
    return Intl.message(
      'Secure encryption',
      name: 'fcboardSecureEncryption',
      desc: '',
      args: [],
    );
  }

  /// `Protect your network privacy`
  String get fcboardProtectNetworkPrivacy {
    return Intl.message(
      'Protect your network privacy',
      name: 'fcboardProtectNetworkPrivacy',
      desc: '',
      args: [],
    );
  }

  /// `Global nodes`
  String get fcboardGlobalNodes {
    return Intl.message(
      'Global nodes',
      name: 'fcboardGlobalNodes',
      desc: '',
      args: [],
    );
  }

  /// `Connect to global quality nodes`
  String get fcboardConnectGlobalQualityNodes {
    return Intl.message(
      'Connect to global quality nodes',
      name: 'fcboardConnectGlobalQualityNodes',
      desc: '',
      args: [],
    );
  }

  /// `Professional support`
  String get fcboardProfessionalSupport {
    return Intl.message(
      'Professional support',
      name: 'fcboardProfessionalSupport',
      desc: '',
      args: [],
    );
  }

  /// `24-hour customer service support`
  String get fcboard24HourCustomerService {
    return Intl.message(
      '24-hour customer service support',
      name: 'fcboard24HourCustomerService',
      desc: '',
      args: [],
    );
  }

  /// `Start Proxy`
  String get fcboardStartProxy {
    return Intl.message(
      'Start Proxy',
      name: 'fcboardStartProxy',
      desc: '',
      args: [],
    );
  }

  /// `Stop Proxy`
  String get fcboardStopProxy {
    return Intl.message(
      'Stop Proxy',
      name: 'fcboardStopProxy',
      desc: '',
      args: [],
    );
  }

  /// `Running time: {time}`
  String fcboardRunningTime(String time) {
    return Intl.message(
      'Running time: $time',
      name: 'fcboardRunningTime',
      desc: '',
      args: [time],
    );
  }

  /// `Not logged in`
  String get subscriptionNotLoggedIn {
    return Intl.message(
      'Not logged in',
      name: 'subscriptionNotLoggedIn',
      desc: '',
      args: [],
    );
  }

  /// `Please login first`
  String get subscriptionNotLoggedInDetail {
    return Intl.message(
      'Please login first',
      name: 'subscriptionNotLoggedInDetail',
      desc: '',
      args: [],
    );
  }

  /// `No subscription`
  String get subscriptionNoSubscription {
    return Intl.message(
      'No subscription',
      name: 'subscriptionNoSubscription',
      desc: '',
      args: [],
    );
  }

  /// `No available subscription plan found, please purchase a plan to use`
  String get subscriptionNoSubscriptionDetail {
    return Intl.message(
      'No available subscription plan found, please purchase a plan to use',
      name: 'subscriptionNoSubscriptionDetail',
      desc: '',
      args: [],
    );
  }

  /// `Subscription expired`
  String get subscriptionExpired {
    return Intl.message(
      'Subscription expired',
      name: 'subscriptionExpired',
      desc: '',
      args: [],
    );
  }

  /// `Plan expired on {date}, please renew to continue using`
  String subscriptionExpiredDetail(String date) {
    return Intl.message(
      'Plan expired on $date, please renew to continue using',
      name: 'subscriptionExpiredDetail',
      desc: '',
      args: [date],
    );
  }

  /// `Subscription expires today`
  String get subscriptionExpiresToday {
    return Intl.message(
      'Subscription expires today',
      name: 'subscriptionExpiresToday',
      desc: '',
      args: [],
    );
  }

  /// `Plan will expire today, please renew immediately to avoid service interruption`
  String get subscriptionExpiresTodayDetail {
    return Intl.message(
      'Plan will expire today, please renew immediately to avoid service interruption',
      name: 'subscriptionExpiresTodayDetail',
      desc: '',
      args: [],
    );
  }

  /// `Subscription expiring soon`
  String get subscriptionExpiringInDays {
    return Intl.message(
      'Subscription expiring soon',
      name: 'subscriptionExpiringInDays',
      desc: '',
      args: [],
    );
  }

  /// `Plan will expire in {days} days, please renew in time`
  String subscriptionExpiringInDaysDetail(int days) {
    return Intl.message(
      'Plan will expire in $days days, please renew in time',
      name: 'subscriptionExpiringInDaysDetail',
      desc: '',
      args: [days],
    );
  }

  /// `Traffic exhausted`
  String get subscriptionTrafficExhausted {
    return Intl.message(
      'Traffic exhausted',
      name: 'subscriptionTrafficExhausted',
      desc: '',
      args: [],
    );
  }

  /// `Plan traffic has been used up, please reset traffic or change plan`
  String get subscriptionTrafficExhaustedDetail {
    return Intl.message(
      'Plan traffic has been used up, please reset traffic or change plan',
      name: 'subscriptionTrafficExhaustedDetail',
      desc: '',
      args: [],
    );
  }

  /// `Subscription valid`
  String get subscriptionValid {
    return Intl.message(
      'Subscription valid',
      name: 'subscriptionValid',
      desc: '',
      args: [],
    );
  }

  /// `Subscription will expire in {days} days`
  String subscriptionValidDetail(int days) {
    return Intl.message(
      'Subscription will expire in $days days',
      name: 'subscriptionValidDetail',
      desc: '',
      args: [days],
    );
  }

  /// `Forgot Password`
  String get forgotPassword {
    return Intl.message(
      'Forgot Password',
      name: 'forgotPassword',
      desc: '',
      args: [],
    );
  }

  /// `Reset Password`
  String get resetPassword {
    return Intl.message(
      'Reset Password',
      name: 'resetPassword',
      desc: '',
      args: [],
    );
  }

  /// `Set New Password`
  String get setNewPassword {
    return Intl.message(
      'Set New Password',
      name: 'setNewPassword',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your email address and we will send a verification code to your email`
  String get enterEmailForReset {
    return Intl.message(
      'Please enter your email address and we will send a verification code to your email',
      name: 'enterEmailForReset',
      desc: '',
      args: [],
    );
  }

  /// `Verification code has been sent to your email, please check`
  String get verificationCodeSent {
    return Intl.message(
      'Verification code has been sent to your email, please check',
      name: 'verificationCodeSent',
      desc: '',
      args: [],
    );
  }

  /// `Failed to send verification code`
  String get sendCodeFailed {
    return Intl.message(
      'Failed to send verification code',
      name: 'sendCodeFailed',
      desc: '',
      args: [],
    );
  }

  /// `Verification code has been sent to {email}, please check and enter the verification code and new password`
  String verificationCodeSentTo(String email) {
    return Intl.message(
      'Verification code has been sent to $email, please check and enter the verification code and new password',
      name: 'verificationCodeSentTo',
      desc: '',
      args: [email],
    );
  }

  /// `Email Address`
  String get emailAddress {
    return Intl.message(
      'Email Address',
      name: 'emailAddress',
      desc: '',
      args: [],
    );
  }

  /// `Please enter email address`
  String get pleaseEnterEmail {
    return Intl.message(
      'Please enter email address',
      name: 'pleaseEnterEmail',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid email address`
  String get pleaseEnterValidEmail {
    return Intl.message(
      'Please enter a valid email address',
      name: 'pleaseEnterValidEmail',
      desc: '',
      args: [],
    );
  }

  /// `Send code`
  String get sendVerificationCode {
    return Intl.message(
      'Send code',
      name: 'sendVerificationCode',
      desc: '',
      args: [],
    );
  }

  /// `Verification Code`
  String get verificationCode {
    return Intl.message(
      'Verification Code',
      name: 'verificationCode',
      desc: '',
      args: [],
    );
  }

  /// `Please enter email verification code`
  String get pleaseEnterVerificationCode {
    return Intl.message(
      'Please enter email verification code',
      name: 'pleaseEnterVerificationCode',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid verification code`
  String get pleaseEnterValidVerificationCode {
    return Intl.message(
      'Please enter a valid verification code',
      name: 'pleaseEnterValidVerificationCode',
      desc: '',
      args: [],
    );
  }

  /// `New Password`
  String get newPassword {
    return Intl.message(
      'New Password',
      name: 'newPassword',
      desc: '',
      args: [],
    );
  }

  /// `Please enter new password`
  String get pleaseEnterNewPassword {
    return Intl.message(
      'Please enter new password',
      name: 'pleaseEnterNewPassword',
      desc: '',
      args: [],
    );
  }

  /// `Confirm password`
  String get confirmNewPassword {
    return Intl.message(
      'Confirm password',
      name: 'confirmNewPassword',
      desc: '',
      args: [],
    );
  }

  /// `Please re-enter new password`
  String get pleaseConfirmNewPassword {
    return Intl.message(
      'Please re-enter new password',
      name: 'pleaseConfirmNewPassword',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match`
  String get passwordMismatch {
    return Intl.message(
      'Passwords do not match',
      name: 'passwordMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Password reset successful! Please login with your new password`
  String get passwordResetSuccessful {
    return Intl.message(
      'Password reset successful! Please login with your new password',
      name: 'passwordResetSuccessful',
      desc: '',
      args: [],
    );
  }

  /// `Password reset failed`
  String get passwordResetFailed {
    return Intl.message(
      'Password reset failed',
      name: 'passwordResetFailed',
      desc: '',
      args: [],
    );
  }

  /// `Resend Verification Code`
  String get resendVerificationCode {
    return Intl.message(
      'Resend Verification Code',
      name: 'resendVerificationCode',
      desc: '',
      args: [],
    );
  }

  /// `Remember your password?`
  String get rememberPassword {
    return Intl.message(
      'Remember your password?',
      name: 'rememberPassword',
      desc: '',
      args: [],
    );
  }

  /// `Back to Login`
  String get backToLogin {
    return Intl.message(
      'Back to Login',
      name: 'backToLogin',
      desc: '',
      args: [],
    );
  }

  /// `Password must be at least 6 characters`
  String get passwordMinLength {
    return Intl.message(
      'Password must be at least 6 characters',
      name: 'passwordMinLength',
      desc: '',
      args: [],
    );
  }

  /// `Registration successful - Saving credentials:`
  String get registerSuccessSaveCredentials {
    return Intl.message(
      'Registration successful - Saving credentials:',
      name: 'registerSuccessSaveCredentials',
      desc: '',
      args: [],
    );
  }

  /// `Credentials saved`
  String get credentialsSaved {
    return Intl.message(
      'Credentials saved',
      name: 'credentialsSaved',
      desc: '',
      args: [],
    );
  }

  /// `Registration failed: {e}`
  String registrationFailed(String e) {
    return Intl.message(
      'Registration failed: $e',
      name: 'registrationFailed',
      desc: '',
      args: [e],
    );
  }

  /// `Please enter email address`
  String get pleaseEnterEmailAddress {
    return Intl.message(
      'Please enter email address',
      name: 'pleaseEnterEmailAddress',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid email address`
  String get pleaseEnterValidEmailAddress {
    return Intl.message(
      'Please enter a valid email address',
      name: 'pleaseEnterValidEmailAddress',
      desc: '',
      args: [],
    );
  }

  /// `Verification code sent, please check your email`
  String get verificationCodeSentCheckEmail {
    return Intl.message(
      'Verification code sent, please check your email',
      name: 'verificationCodeSentCheckEmail',
      desc: '',
      args: [],
    );
  }

  /// `Failed to send verification code: {e}`
  String sendVerificationCodeFailed(String e) {
    return Intl.message(
      'Failed to send verification code: $e',
      name: 'sendVerificationCodeFailed',
      desc: '',
      args: [e],
    );
  }

  /// `Invite Code Required`
  String get inviteCodeRequired {
    return Intl.message(
      'Invite Code Required',
      name: 'inviteCodeRequired',
      desc: '',
      args: [],
    );
  }

  /// `Registration requires an invite code. Please contact a registered user to get an invite code before registering.`
  String get inviteCodeRequiredMessage {
    return Intl.message(
      'Registration requires an invite code. Please contact a registered user to get an invite code before registering.',
      name: 'inviteCodeRequiredMessage',
      desc: '',
      args: [],
    );
  }

  /// `I Understand`
  String get iUnderstand {
    return Intl.message(
      'I Understand',
      name: 'iUnderstand',
      desc: '',
      args: [],
    );
  }

  /// `Create Account`
  String get createAccount {
    return Intl.message(
      'Create Account',
      name: 'createAccount',
      desc: '',
      args: [],
    );
  }

  /// `Please fill in the following information to complete registration`
  String get fillInfoToRegister {
    return Intl.message(
      'Please fill in the following information to complete registration',
      name: 'fillInfoToRegister',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your email address`
  String get pleaseEnterYourEmailAddress {
    return Intl.message(
      'Please enter your email address',
      name: 'pleaseEnterYourEmailAddress',
      desc: '',
      args: [],
    );
  }

  /// `At least 8 characters`
  String get pleaseEnterAtLeast8CharsPassword {
    return Intl.message(
      'At least 8 characters',
      name: 'pleaseEnterAtLeast8CharsPassword',
      desc: '',
      args: [],
    );
  }

  /// `Please enter password`
  String get pleaseEnterPassword {
    return Intl.message(
      'Please enter password',
      name: 'pleaseEnterPassword',
      desc: '',
      args: [],
    );
  }

  /// `Password must be at least 8 characters`
  String get passwordMin8Chars {
    return Intl.message(
      'Password must be at least 8 characters',
      name: 'passwordMin8Chars',
      desc: '',
      args: [],
    );
  }

  /// `Please confirm password`
  String get pleaseConfirmPassword {
    return Intl.message(
      'Please confirm password',
      name: 'pleaseConfirmPassword',
      desc: '',
      args: [],
    );
  }

  /// `Please re-enter password`
  String get pleaseReEnterPassword {
    return Intl.message(
      'Please re-enter password',
      name: 'pleaseReEnterPassword',
      desc: '',
      args: [],
    );
  }

  /// `Passwords do not match`
  String get passwordsDoNotMatch {
    return Intl.message(
      'Passwords do not match',
      name: 'passwordsDoNotMatch',
      desc: '',
      args: [],
    );
  }

  /// `Email code`
  String get emailVerificationCode {
    return Intl.message(
      'Email code',
      name: 'emailVerificationCode',
      desc: '',
      args: [],
    );
  }

  /// `Please enter email verification code`
  String get pleaseEnterEmailVerificationCode {
    return Intl.message(
      'Please enter email verification code',
      name: 'pleaseEnterEmailVerificationCode',
      desc: '',
      args: [],
    );
  }

  /// `Verification code should be 6 digits`
  String get verificationCode6Digits {
    return Intl.message(
      'Verification code should be 6 digits',
      name: 'verificationCode6Digits',
      desc: '',
      args: [],
    );
  }

  /// `Invite Code`
  String get inviteCode {
    return Intl.message('Invite Code', name: 'inviteCode', desc: '', args: []);
  }

  /// `Please enter invite code`
  String get pleaseEnterInviteCode {
    return Intl.message(
      'Please enter invite code',
      name: 'pleaseEnterInviteCode',
      desc: '',
      args: [],
    );
  }

  /// `Invite Code (optional)`
  String get inviteCodeOptional {
    return Intl.message(
      'Invite Code (optional)',
      name: 'inviteCodeOptional',
      desc: '',
      args: [],
    );
  }

  /// `Loading...`
  String get loading {
    return Intl.message('Loading...', name: 'loading', desc: '', args: []);
  }

  /// `Register Account`
  String get registerAccount {
    return Intl.message(
      'Register Account',
      name: 'registerAccount',
      desc: '',
      args: [],
    );
  }

  /// `Already have an account?`
  String get alreadyHaveAccount {
    return Intl.message(
      'Already have an account?',
      name: 'alreadyHaveAccount',
      desc: '',
      args: [],
    );
  }

  /// `Login Now`
  String get loginNow {
    return Intl.message('Login Now', name: 'loginNow', desc: '', args: []);
  }

  /// `Invite`
  String get invite {
    return Intl.message('Invite', name: 'invite', desc: '', args: []);
  }

  /// `Home`
  String get fcboard {
    return Intl.message('Home', name: 'fcboard', desc: '', args: []);
  }

  /// `Home`
  String get fcboardHome {
    return Intl.message('Home', name: 'fcboardHome', desc: '', args: []);
  }

  /// `User Center`
  String get userCenter {
    return Intl.message('User Center', name: 'userCenter', desc: '', args: []);
  }

  /// `Invite Rules`
  String get inviteRules {
    return Intl.message(
      'Invite Rules',
      name: 'inviteRules',
      desc: '',
      args: [],
    );
  }

  /// `Invite friends to register and subscribe to earn commission`
  String get inviteRegisterReward {
    return Intl.message(
      'Invite friends to register and subscribe to earn commission',
      name: 'inviteRegisterReward',
      desc: '',
      args: [],
    );
  }

  /// `Earn commission when your invited friends spend`
  String get friendInviteReward {
    return Intl.message(
      'Earn commission when your invited friends spend',
      name: 'friendInviteReward',
      desc: '',
      args: [],
    );
  }

  /// `Current commission rate: {rate}%`
  String currentCommissionRate(String rate) {
    return Intl.message(
      'Current commission rate: $rate%',
      name: 'currentCommissionRate',
      desc: '',
      args: [rate],
    );
  }

  /// `Commission settled after friend subscription`
  String get commissionSettled {
    return Intl.message(
      'Commission settled after friend subscription',
      name: 'commissionSettled',
      desc: '',
      args: [],
    );
  }

  /// `Available commission can be withdrawn`
  String get withdrawalAvailable {
    return Intl.message(
      'Available commission can be withdrawn',
      name: 'withdrawalAvailable',
      desc: '',
      args: [],
    );
  }

  /// `My Invite QR`
  String get myInviteQr {
    return Intl.message('My Invite QR', name: 'myInviteQr', desc: '', args: []);
  }

  /// `Save QR`
  String get saveQr {
    return Intl.message('Save QR', name: 'saveQr', desc: '', args: []);
  }

  /// `Copy Link`
  String get copyInviteLink {
    return Intl.message(
      'Copy Link',
      name: 'copyInviteLink',
      desc: '',
      args: [],
    );
  }

  /// `Generating invite code...`
  String get generatingInviteCode {
    return Intl.message(
      'Generating invite code...',
      name: 'generatingInviteCode',
      desc: '',
      args: [],
    );
  }

  /// `Invite code generation failed`
  String get inviteCodeGenFailed {
    return Intl.message(
      'Invite code generation failed',
      name: 'inviteCodeGenFailed',
      desc: '',
      args: [],
    );
  }

  /// `Please check network and retry`
  String get checkNetwork {
    return Intl.message(
      'Please check network and retry',
      name: 'checkNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Invite Stats`
  String get inviteStats {
    return Intl.message(
      'Invite Stats',
      name: 'inviteStats',
      desc: '',
      args: [],
    );
  }

  /// `Invites`
  String get totalInvites {
    return Intl.message('Invites', name: 'totalInvites', desc: '', args: []);
  }

  /// `Rate`
  String get commissionRate {
    return Intl.message('Rate', name: 'commissionRate', desc: '', args: []);
  }

  /// `Earnings`
  String get totalCommission {
    return Intl.message(
      'Earnings',
      name: 'totalCommission',
      desc: '',
      args: [],
    );
  }

  /// `Wallet Details`
  String get walletDetails {
    return Intl.message(
      'Wallet Details',
      name: 'walletDetails',
      desc: '',
      args: [],
    );
  }

  /// `Transfer`
  String get transfer {
    return Intl.message('Transfer', name: 'transfer', desc: '', args: []);
  }

  /// `Commission balance`
  String get availableCommission {
    return Intl.message(
      'Commission balance',
      name: 'availableCommission',
      desc: '',
      args: [],
    );
  }

  /// `Pending`
  String get pendingCommission {
    return Intl.message(
      'Pending',
      name: 'pendingCommission',
      desc: '',
      args: [],
    );
  }

  /// `Commissions are automatically confirmed three days after your friend places an order and added to the wallet balance.`
  String get pendingCommissionTooltipWalletBalance {
    return Intl.message(
      'Commissions are automatically confirmed three days after your friend places an order and added to the wallet balance.',
      name: 'pendingCommissionTooltipWalletBalance',
      desc: '',
      args: [],
    );
  }

  /// `Commissions are automatically confirmed three days after your friend places an order and added to the commission balance.`
  String get pendingCommissionTooltipCommissionBalance {
    return Intl.message(
      'Commissions are automatically confirmed three days after your friend places an order and added to the commission balance.',
      name: 'pendingCommissionTooltipCommissionBalance',
      desc: '',
      args: [],
    );
  }

  /// `Balance`
  String get walletBalance {
    return Intl.message('Balance', name: 'walletBalance', desc: '', args: []);
  }

  /// `Commission History`
  String get commissionHistory {
    return Intl.message(
      'Commission History',
      name: 'commissionHistory',
      desc: '',
      args: [],
    );
  }

  /// `Withdraw`
  String get withdraw {
    return Intl.message('Withdraw', name: 'withdraw', desc: '', args: []);
  }

  /// `Ticket`
  String get ticketRecords {
    return Intl.message('Ticket', name: 'ticketRecords', desc: '', args: []);
  }

  /// `No commission records`
  String get noCommissionRecord {
    return Intl.message(
      'No commission records',
      name: 'noCommissionRecord',
      desc: '',
      args: [],
    );
  }

  /// `View History`
  String get viewHistory {
    return Intl.message(
      'View History',
      name: 'viewHistory',
      desc: '',
      args: [],
    );
  }

  /// `Load More`
  String get loadMore {
    return Intl.message('Load More', name: 'loadMore', desc: '', args: []);
  }

  /// `Copied to clipboard`
  String get copiedToClipboard {
    return Intl.message(
      'Copied to clipboard',
      name: 'copiedToClipboard',
      desc: '',
      args: [],
    );
  }

  /// `Save QR feature coming soon`
  String get saveQrCodeFeature {
    return Intl.message(
      'Save QR feature coming soon',
      name: 'saveQrCodeFeature',
      desc: '',
      args: [],
    );
  }

  /// `Invite link copied, share with friends`
  String get inviteLinkCopied {
    return Intl.message(
      'Invite link copied, share with friends',
      name: 'inviteLinkCopied',
      desc: '',
      args: [],
    );
  }

  /// `Withdraw Commission`
  String get withdrawCommission {
    return Intl.message(
      'Withdraw Commission',
      name: 'withdrawCommission',
      desc: '',
      args: [],
    );
  }

  /// `Withdrawable amount: {amount}`
  String withdrawableAmount(String amount) {
    return Intl.message(
      'Withdrawable amount: $amount',
      name: 'withdrawableAmount',
      desc: '',
      args: [amount],
    );
  }

  /// `Please visit web version to withdraw`
  String get visitWebVersion {
    return Intl.message(
      'Please visit web version to withdraw',
      name: 'visitWebVersion',
      desc: '',
      args: [],
    );
  }

  /// `Web version provides complete withdrawal features`
  String get completeWithdrawal {
    return Intl.message(
      'Web version provides complete withdrawal features',
      name: 'completeWithdrawal',
      desc: '',
      args: [],
    );
  }

  /// `Go to Web`
  String get goToWeb {
    return Intl.message('Go to Web', name: 'goToWeb', desc: '', args: []);
  }

  /// `Cannot open browser, please visit web manually`
  String get cannotOpenBrowser {
    return Intl.message(
      'Cannot open browser, please visit web manually',
      name: 'cannotOpenBrowser',
      desc: '',
      args: [],
    );
  }

  /// `Failed to open web, please visit manually`
  String get openWebFailed {
    return Intl.message(
      'Failed to open web, please visit manually',
      name: 'openWebFailed',
      desc: '',
      args: [],
    );
  }

  /// `Cannot get web URL, please contact support`
  String get cannotGetWebUrl {
    return Intl.message(
      'Cannot get web URL, please contact support',
      name: 'cannotGetWebUrl',
      desc: '',
      args: [],
    );
  }

  /// `Transfer to Wallet`
  String get transferToWallet {
    return Intl.message(
      'Transfer to Wallet',
      name: 'transferToWallet',
      desc: '',
      args: [],
    );
  }

  /// `Transfer Success!`
  String get transferSuccess {
    return Intl.message(
      'Transfer Success!',
      name: 'transferSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Transferring...`
  String get transferring {
    return Intl.message(
      'Transferring...',
      name: 'transferring',
      desc: '',
      args: [],
    );
  }

  /// `Transfer Amount`
  String get transferAmount {
    return Intl.message(
      'Transfer Amount',
      name: 'transferAmount',
      desc: '',
      args: [],
    );
  }

  /// `Enter transfer amount`
  String get enterTransferAmount {
    return Intl.message(
      'Enter transfer amount',
      name: 'enterTransferAmount',
      desc: '',
      args: [],
    );
  }

  /// `Available to transfer: {amount}`
  String maxTransferable(String amount) {
    return Intl.message(
      'Available to transfer: $amount',
      name: 'maxTransferable',
      desc: '',
      args: [amount],
    );
  }

  /// `Transferred balance can be used for in-app purchases`
  String get transferNote {
    return Intl.message(
      'Transferred balance can be used for in-app purchases',
      name: 'transferNote',
      desc: '',
      args: [],
    );
  }

  /// `Confirm Transfer`
  String get confirmTransfer {
    return Intl.message(
      'Confirm Transfer',
      name: 'confirmTransfer',
      desc: '',
      args: [],
    );
  }

  /// `Please enter transfer amount`
  String get enterTransferAmountError {
    return Intl.message(
      'Please enter transfer amount',
      name: 'enterTransferAmountError',
      desc: '',
      args: [],
    );
  }

  /// `Please enter valid transfer amount`
  String get invalidTransferAmount {
    return Intl.message(
      'Please enter valid transfer amount',
      name: 'invalidTransferAmount',
      desc: '',
      args: [],
    );
  }

  /// `Transfer amount cannot exceed {amount}`
  String transferAmountExceeded(String amount) {
    return Intl.message(
      'Transfer amount cannot exceed $amount',
      name: 'transferAmountExceeded',
      desc: '',
      args: [amount],
    );
  }

  /// `Transfer success! Transferred {amount} to wallet`
  String transferSuccessMsg(String amount) {
    return Intl.message(
      'Transfer success! Transferred $amount to wallet',
      name: 'transferSuccessMsg',
      desc: '',
      args: [amount],
    );
  }

  /// `Transfer failed: {error}`
  String transferFailed(String error) {
    return Intl.message(
      'Transfer failed: $error',
      name: 'transferFailed',
      desc: '',
      args: [error],
    );
  }

  /// `Total {count} records`
  String totalRecords(int count) {
    return Intl.message(
      'Total $count records',
      name: 'totalRecords',
      desc: '',
      args: [count],
    );
  }

  /// `Page {page}`
  String pageNumber(int page) {
    return Intl.message(
      'Page $page',
      name: 'pageNumber',
      desc: '',
      args: [page],
    );
  }

  /// `Order: {orderNo}`
  String orderNumber(String orderNo) {
    return Intl.message(
      'Order: $orderNo',
      name: 'orderNumber',
      desc: '',
      args: [orderNo],
    );
  }

  /// `Order amount: {amount}`
  String orderAmount(String amount) {
    return Intl.message(
      'Order amount: $amount',
      name: 'orderAmount',
      desc: '',
      args: [amount],
    );
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Refresh`
  String get refresh {
    return Intl.message('Refresh', name: 'refresh', desc: '', args: []);
  }

  /// `Switch Theme`
  String get switchTheme {
    return Intl.message(
      'Switch Theme',
      name: 'switchTheme',
      desc: '',
      args: [],
    );
  }

  /// `Sign out`
  String get logout {
    return Intl.message('Sign out', name: 'logout', desc: '', args: []);
  }

  /// `Select Theme`
  String get selectTheme {
    return Intl.message(
      'Select Theme',
      name: 'selectTheme',
      desc: '',
      args: [],
    );
  }

  /// `Confirm sign out`
  String get confirmLogout {
    return Intl.message(
      'Confirm sign out',
      name: 'confirmLogout',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to sign out? You need to sign in again.`
  String get logoutConfirmMsg {
    return Intl.message(
      'Are you sure you want to sign out? You need to sign in again.',
      name: 'logoutConfirmMsg',
      desc: '',
      args: [],
    );
  }

  /// `Signed out`
  String get loggedOutSuccess {
    return Intl.message(
      'Signed out',
      name: 'loggedOutSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Sign out failed: {error}`
  String logoutFailed(String error) {
    return Intl.message(
      'Sign out failed: $error',
      name: 'logoutFailed',
      desc: '',
      args: [error],
    );
  }

  /// `Complete`
  String get complete {
    return Intl.message('Complete', name: 'complete', desc: '', args: []);
  }

  /// `No invitation data`
  String get noInvitationData {
    return Intl.message(
      'No invitation data',
      name: 'noInvitationData',
      desc: '',
      args: [],
    );
  }

  /// `Force update: {version}`
  String updateCheckForceUpdate(String version) {
    return Intl.message(
      'Force update: $version',
      name: 'updateCheckForceUpdate',
      desc: '',
      args: [version],
    );
  }

  /// `New version found: {version}`
  String updateCheckNewVersionFound(String version) {
    return Intl.message(
      'New version found: $version',
      name: 'updateCheckNewVersionFound',
      desc: '',
      args: [version],
    );
  }

  /// `Current version: {version}`
  String updateCheckCurrentVersion(String version) {
    return Intl.message(
      'Current version: $version',
      name: 'updateCheckCurrentVersion',
      desc: '',
      args: [version],
    );
  }

  /// `Release Notes:`
  String get updateCheckReleaseNotes {
    return Intl.message(
      'Release Notes:',
      name: 'updateCheckReleaseNotes',
      desc: '',
      args: [],
    );
  }

  /// `Update Later`
  String get updateCheckUpdateLater {
    return Intl.message(
      'Update Later',
      name: 'updateCheckUpdateLater',
      desc: '',
      args: [],
    );
  }

  /// `Must Update`
  String get updateCheckMustUpdate {
    return Intl.message(
      'Must Update',
      name: 'updateCheckMustUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Update Now`
  String get updateCheckUpdateNow {
    return Intl.message(
      'Update Now',
      name: 'updateCheckUpdateNow',
      desc: '',
      args: [],
    );
  }

  /// `Update server URL not configured, please check configuration`
  String get updateCheckServerUrlNotConfigured {
    return Intl.message(
      'Update server URL not configured, please check configuration',
      name: 'updateCheckServerUrlNotConfigured',
      desc: '',
      args: [],
    );
  }

  /// `No update server URLs configured, please check configuration`
  String get updateCheckNoServerUrlsConfigured {
    return Intl.message(
      'No update server URLs configured, please check configuration',
      name: 'updateCheckNoServerUrlsConfigured',
      desc: '',
      args: [],
    );
  }

  /// `All configured update servers are unavailable`
  String get updateCheckAllServersUnavailable {
    return Intl.message(
      'All configured update servers are unavailable',
      name: 'updateCheckAllServersUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Server returned error status code {statusCode}`
  String updateCheckServerError(int statusCode) {
    return Intl.message(
      'Server returned error status code $statusCode',
      name: 'updateCheckServerError',
      desc: '',
      args: [statusCode],
    );
  }

  /// `Server temporarily unavailable, please try again later`
  String get updateCheckServerTemporarilyUnavailable {
    return Intl.message(
      'Server temporarily unavailable, please try again later',
      name: 'updateCheckServerTemporarilyUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Online Support`
  String get onlineSupportTitle {
    return Intl.message(
      'Online Support',
      name: 'onlineSupportTitle',
      desc: '',
      args: [],
    );
  }

  /// `Successfully connected to support system`
  String get onlineSupportConnected {
    return Intl.message(
      'Successfully connected to support system',
      name: 'onlineSupportConnected',
      desc: '',
      args: [],
    );
  }

  /// `Connecting...`
  String get onlineSupportConnecting {
    return Intl.message(
      'Connecting...',
      name: 'onlineSupportConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Disconnected`
  String get onlineSupportDisconnected {
    return Intl.message(
      'Disconnected',
      name: 'onlineSupportDisconnected',
      desc: '',
      args: [],
    );
  }

  /// `Connection error`
  String get onlineSupportConnectionError {
    return Intl.message(
      'Connection error',
      name: 'onlineSupportConnectionError',
      desc: '',
      args: [],
    );
  }

  /// `No messages yet, send a message to start consultation`
  String get onlineSupportNoMessages {
    return Intl.message(
      'No messages yet, send a message to start consultation',
      name: 'onlineSupportNoMessages',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your question...`
  String get onlineSupportInputHint {
    return Intl.message(
      'Please enter your question...',
      name: 'onlineSupportInputHint',
      desc: '',
      args: [],
    );
  }

  /// `Send image`
  String get onlineSupportSendImage {
    return Intl.message(
      'Send image',
      name: 'onlineSupportSendImage',
      desc: '',
      args: [],
    );
  }

  /// `Clear history`
  String get onlineSupportClearHistory {
    return Intl.message(
      'Clear history',
      name: 'onlineSupportClearHistory',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to clear all chat history? This action cannot be undone.`
  String get onlineSupportClearHistoryConfirm {
    return Intl.message(
      'Are you sure you want to clear all chat history? This action cannot be undone.',
      name: 'onlineSupportClearHistoryConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get onlineSupportCancel {
    return Intl.message(
      'Cancel',
      name: 'onlineSupportCancel',
      desc: '',
      args: [],
    );
  }

  /// `Confirm`
  String get onlineSupportConfirm {
    return Intl.message(
      'Confirm',
      name: 'onlineSupportConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Select Images`
  String get onlineSupportSelectImages {
    return Intl.message(
      'Select Images',
      name: 'onlineSupportSelectImages',
      desc: '',
      args: [],
    );
  }

  /// `Click to select images`
  String get onlineSupportClickToSelect {
    return Intl.message(
      'Click to select images',
      name: 'onlineSupportClickToSelect',
      desc: '',
      args: [],
    );
  }

  /// `Supports JPG, PNG, GIF, WebP, BMP\nMax 10MB`
  String get onlineSupportSupportedFormats {
    return Intl.message(
      'Supports JPG, PNG, GIF, WebP, BMP\nMax 10MB',
      name: 'onlineSupportSupportedFormats',
      desc: '',
      args: [],
    );
  }

  /// `Add More`
  String get onlineSupportAddMore {
    return Intl.message(
      'Add More',
      name: 'onlineSupportAddMore',
      desc: '',
      args: [],
    );
  }

  /// `Send`
  String get onlineSupportSend {
    return Intl.message('Send', name: 'onlineSupportSend', desc: '', args: []);
  }

  /// `Failed to select images: {error}`
  String onlineSupportSelectImagesFailed(String error) {
    return Intl.message(
      'Failed to select images: $error',
      name: 'onlineSupportSelectImagesFailed',
      desc: '',
      args: [error],
    );
  }

  /// `Upload failed: {error}`
  String onlineSupportUploadFailed(String error) {
    return Intl.message(
      'Upload failed: $error',
      name: 'onlineSupportUploadFailed',
      desc: '',
      args: [error],
    );
  }

  /// `Online support API configuration not found, please check configuration`
  String get onlineSupportApiConfigNotFound {
    return Intl.message(
      'Online support API configuration not found, please check configuration',
      name: 'onlineSupportApiConfigNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Unsupported HTTP method: {method}`
  String onlineSupportUnsupportedHttpMethod(String method) {
    return Intl.message(
      'Unsupported HTTP method: $method',
      name: 'onlineSupportUnsupportedHttpMethod',
      desc: '',
      args: [method],
    );
  }

  /// `Failed to send message: Unable to get authentication token`
  String get onlineSupportSendMessageFailed {
    return Intl.message(
      'Failed to send message: Unable to get authentication token',
      name: 'onlineSupportSendMessageFailed',
      desc: '',
      args: [],
    );
  }

  /// `Authentication token not found`
  String get onlineSupportTokenNotFound {
    return Intl.message(
      'Authentication token not found',
      name: 'onlineSupportTokenNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Failed to get messages: {statusCode}`
  String onlineSupportGetMessagesFailed(int statusCode) {
    return Intl.message(
      'Failed to get messages: $statusCode',
      name: 'onlineSupportGetMessagesFailed',
      desc: '',
      args: [statusCode],
    );
  }

  /// `Support`
  String get contactSupport {
    return Intl.message('Support', name: 'contactSupport', desc: '', args: []);
  }

  /// `Application configuration error, please contact support`
  String get configurationError {
    return Intl.message(
      'Application configuration error, please contact support',
      name: 'configurationError',
      desc: '',
      args: [],
    );
  }

  /// `Online support WebSocket configuration not found, please check configuration`
  String get onlineSupportWebSocketConfigNotFound {
    return Intl.message(
      'Online support WebSocket configuration not found, please check configuration',
      name: 'onlineSupportWebSocketConfigNotFound',
      desc: '',
      args: [],
    );
  }

  /// `New message from support`
  String get newMessageFromSupport {
    return Intl.message(
      'New message from support',
      name: 'newMessageFromSupport',
      desc: '',
      args: [],
    );
  }

  /// `Website`
  String get officialWebsite {
    return Intl.message('Website', name: 'officialWebsite', desc: '', args: []);
  }

  /// `Not connected`
  String get notConnected {
    return Intl.message(
      'Not connected',
      name: 'notConnected',
      desc: '',
      args: [],
    );
  }

  /// `Tap to connect`
  String get tapToConnect {
    return Intl.message(
      'Tap to connect',
      name: 'tapToConnect',
      desc: '',
      args: [],
    );
  }

  /// `Connected`
  String get connected {
    return Intl.message('Connected', name: 'connected', desc: '', args: []);
  }

  /// `Issuing`
  String get fcboardCommissionIssuing {
    return Intl.message(
      'Issuing',
      name: 'fcboardCommissionIssuing',
      desc: '',
      args: [],
    );
  }

  /// `Confirmed`
  String get fcboardCommissionConfirmed {
    return Intl.message(
      'Confirmed',
      name: 'fcboardCommissionConfirmed',
      desc: '',
      args: [],
    );
  }

  /// `New code`
  String get generateInviteCode {
    return Intl.message(
      'New code',
      name: 'generateInviteCode',
      desc: '',
      args: [],
    );
  }

  /// `No invite code`
  String get noInviteCode {
    return Intl.message(
      'No invite code',
      name: 'noInviteCode',
      desc: '',
      args: [],
    );
  }

  /// `Account banned`
  String get fcboardAccountBanned {
    return Intl.message(
      'Account banned',
      name: 'fcboardAccountBanned',
      desc: '',
      args: [],
    );
  }

  /// `This account has been banned. Please contact support.`
  String get fcboardAccountBannedDetail {
    return Intl.message(
      'This account has been banned. Please contact support.',
      name: 'fcboardAccountBannedDetail',
      desc: '',
      args: [],
    );
  }

  /// `My Account`
  String get fcboardAccountInfo {
    return Intl.message(
      'My Account',
      name: 'fcboardAccountInfo',
      desc: '',
      args: [],
    );
  }

  /// `Account management`
  String get fcboardAccountManagement {
    return Intl.message(
      'Account management',
      name: 'fcboardAccountManagement',
      desc: '',
      args: [],
    );
  }

  /// `Auto-renew`
  String get fcboardAutoRenewal {
    return Intl.message(
      'Auto-renew',
      name: 'fcboardAutoRenewal',
      desc: '',
      args: [],
    );
  }

  /// `Your balance will be used to renew the plan before it expires. Keep enough balance available.`
  String get fcboardAutoRenewalDescription {
    return Intl.message(
      'Your balance will be used to renew the plan before it expires. Keep enough balance available.',
      name: 'fcboardAutoRenewalDescription',
      desc: '',
      args: [],
    );
  }

  /// `Purchase a plan to enable auto renewal.`
  String get fcboardAutoRenewalNoPlan {
    return Intl.message(
      'Purchase a plan to enable auto renewal.',
      name: 'fcboardAutoRenewalNoPlan',
      desc: '',
      args: [],
    );
  }

  /// `Auto renewal enabled`
  String get fcboardAutoRenewalEnabled {
    return Intl.message(
      'Auto renewal enabled',
      name: 'fcboardAutoRenewalEnabled',
      desc: '',
      args: [],
    );
  }

  /// `Auto renewal disabled`
  String get fcboardAutoRenewalDisabled {
    return Intl.message(
      'Auto renewal disabled',
      name: 'fcboardAutoRenewalDisabled',
      desc: '',
      args: [],
    );
  }

  /// `Could not update auto renewal. Try again later.`
  String get fcboardAutoRenewalUpdateFailed {
    return Intl.message(
      'Could not update auto renewal. Try again later.',
      name: 'fcboardAutoRenewalUpdateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Pay with balance`
  String get fcboardBalancePay {
    return Intl.message(
      'Pay with balance',
      name: 'fcboardBalancePay',
      desc: '',
      args: [],
    );
  }

  /// `Cancel order`
  String get fcboardCancelOrder {
    return Intl.message(
      'Cancel order',
      name: 'fcboardCancelOrder',
      desc: '',
      args: [],
    );
  }

  /// `Canceling...`
  String get fcboardCanceling {
    return Intl.message(
      'Canceling...',
      name: 'fcboardCanceling',
      desc: '',
      args: [],
    );
  }

  /// `Change password`
  String get fcboardChangePassword {
    return Intl.message(
      'Change password',
      name: 'fcboardChangePassword',
      desc: '',
      args: [],
    );
  }

  /// `Check payment status`
  String get fcboardCheckPaymentStatus {
    return Intl.message(
      'Check payment status',
      name: 'fcboardCheckPaymentStatus',
      desc: '',
      args: [],
    );
  }

  /// `Confirm change`
  String get fcboardConfirmChange {
    return Intl.message(
      'Confirm change',
      name: 'fcboardConfirmChange',
      desc: '',
      args: [],
    );
  }

  /// `Confirm renewal`
  String get fcboardConfirmRenewPlan {
    return Intl.message(
      'Confirm renewal',
      name: 'fcboardConfirmRenewPlan',
      desc: '',
      args: [],
    );
  }

  /// `Confirm traffic reset`
  String get fcboardConfirmResetTraffic {
    return Intl.message(
      'Confirm traffic reset',
      name: 'fcboardConfirmResetTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Start the next traffic period?`
  String get fcboardConfirmNewPeriod {
    return Intl.message(
      'Start the next traffic period?',
      name: 'fcboardConfirmNewPeriod',
      desc: '',
      args: [],
    );
  }

  /// `Create ticket`
  String get fcboardCreateTicket {
    return Intl.message(
      'Create ticket',
      name: 'fcboardCreateTicket',
      desc: '',
      args: [],
    );
  }

  /// `Create a ticket to contact support.`
  String get fcboardCreateTicketHint {
    return Intl.message(
      'Create a ticket to contact support.',
      name: 'fcboardCreateTicketHint',
      desc: '',
      args: [],
    );
  }

  /// `Created at`
  String get fcboardCreatedAt {
    return Intl.message(
      'Created at',
      name: 'fcboardCreatedAt',
      desc: '',
      args: [],
    );
  }

  /// `Current balance`
  String get fcboardCurrentBalance {
    return Intl.message(
      'Current balance',
      name: 'fcboardCurrentBalance',
      desc: '',
      args: [],
    );
  }

  /// `Current password`
  String get fcboardCurrentPassword {
    return Intl.message(
      'Current password',
      name: 'fcboardCurrentPassword',
      desc: '',
      args: [],
    );
  }

  /// `Based on current plan`
  String get fcboardCurrentPlanBased {
    return Intl.message(
      'Based on current plan',
      name: 'fcboardCurrentPlanBased',
      desc: '',
      args: [],
    );
  }

  /// `Custom recharge amount`
  String get fcboardCustomRechargeAmount {
    return Intl.message(
      'Custom recharge amount',
      name: 'fcboardCustomRechargeAmount',
      desc: '',
      args: [],
    );
  }

  /// `Discount amount`
  String get fcboardDiscountAmount {
    return Intl.message(
      'Discount amount',
      name: 'fcboardDiscountAmount',
      desc: '',
      args: [],
    );
  }

  /// `Refund to wallet`
  String get fcboardRefundAmount {
    return Intl.message(
      'Refund to wallet',
      name: 'fcboardRefundAmount',
      desc: '',
      args: [],
    );
  }

  /// `Wallet balance`
  String get fcboardWalletBalance {
    return Intl.message(
      'Wallet balance',
      name: 'fcboardWalletBalance',
      desc: '',
      args: [],
    );
  }

  /// `Surplus amount`
  String get fcboardSurplusAmount {
    return Intl.message(
      'Surplus amount',
      name: 'fcboardSurplusAmount',
      desc: '',
      args: [],
    );
  }

  /// `Commission deduction`
  String get fcboardCommissionOffsetAmount {
    return Intl.message(
      'Commission deduction',
      name: 'fcboardCommissionOffsetAmount',
      desc: '',
      args: [],
    );
  }

  /// `User guide`
  String get fcboardDocsCenter {
    return Intl.message(
      'User guide',
      name: 'fcboardDocsCenter',
      desc: '',
      args: [],
    );
  }

  /// `No documents`
  String get fcboardNoDocuments {
    return Intl.message(
      'No documents',
      name: 'fcboardNoDocuments',
      desc: '',
      args: [],
    );
  }

  /// `Email unavailable`
  String get fcboardEmailUnavailable {
    return Intl.message(
      'Email unavailable',
      name: 'fcboardEmailUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Enter amount`
  String get fcboardEnterAmount {
    return Intl.message(
      'Enter amount',
      name: 'fcboardEnterAmount',
      desc: '',
      args: [],
    );
  }

  /// `Enter gift card code`
  String get fcboardEnterGiftCardCode {
    return Intl.message(
      'Enter gift card code',
      name: 'fcboardEnterGiftCardCode',
      desc: '',
      args: [],
    );
  }

  /// `Gift card code`
  String get fcboardGiftCardCode {
    return Intl.message(
      'Gift card code',
      name: 'fcboardGiftCardCode',
      desc: '',
      args: [],
    );
  }

  /// `Redeem gift card`
  String get fcboardGiftCardRedeem {
    return Intl.message(
      'Redeem gift card',
      name: 'fcboardGiftCardRedeem',
      desc: '',
      args: [],
    );
  }

  /// `Global proxy`
  String get fcboardGlobalProxy {
    return Intl.message(
      'Global proxy',
      name: 'fcboardGlobalProxy',
      desc: '',
      args: [],
    );
  }

  /// `High`
  String get fcboardHigh {
    return Intl.message('High', name: 'fcboardHigh', desc: '', args: []);
  }

  /// `Importing subscription`
  String get fcboardImportingSubscription {
    return Intl.message(
      'Importing subscription',
      name: 'fcboardImportingSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Low`
  String get fcboardLow {
    return Intl.message('Low', name: 'fcboardLow', desc: '', args: []);
  }

  /// `Medium`
  String get fcboardMedium {
    return Intl.message('Medium', name: 'fcboardMedium', desc: '', args: []);
  }

  /// `My tickets`
  String get fcboardMyTickets {
    return Intl.message(
      'My tickets',
      name: 'fcboardMyTickets',
      desc: '',
      args: [],
    );
  }

  /// `My wallet`
  String get fcboardMyWallet {
    return Intl.message(
      'My wallet',
      name: 'fcboardMyWallet',
      desc: '',
      args: [],
    );
  }

  /// `No order records`
  String get fcboardNoOrderRecords {
    return Intl.message(
      'No order records',
      name: 'fcboardNoOrderRecords',
      desc: '',
      args: [],
    );
  }

  /// `No payment methods`
  String get fcboardNoPaymentMethods {
    return Intl.message(
      'No payment methods',
      name: 'fcboardNoPaymentMethods',
      desc: '',
      args: [],
    );
  }

  /// `No ticket records`
  String get fcboardNoTicketRecords {
    return Intl.message(
      'No ticket records',
      name: 'fcboardNoTicketRecords',
      desc: '',
      args: [],
    );
  }

  /// `No traffic records`
  String get fcboardNoTrafficRecords {
    return Intl.message(
      'No traffic records',
      name: 'fcboardNoTrafficRecords',
      desc: '',
      args: [],
    );
  }

  /// `Node selection`
  String get fcboardNodeSelection {
    return Intl.message(
      'Node selection',
      name: 'fcboardNodeSelection',
      desc: '',
      args: [],
    );
  }

  /// `Normal`
  String get fcboardNormal {
    return Intl.message('Normal', name: 'fcboardNormal', desc: '', args: []);
  }

  /// `Order info`
  String get fcboardOrderInfo {
    return Intl.message(
      'Order info',
      name: 'fcboardOrderInfo',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load order`
  String get fcboardOrderLoadingFailed {
    return Intl.message(
      'Failed to load order',
      name: 'fcboardOrderLoadingFailed',
      desc: '',
      args: [],
    );
  }

  /// `Order records`
  String get fcboardOrderRecords {
    return Intl.message(
      'Order records',
      name: 'fcboardOrderRecords',
      desc: '',
      args: [],
    );
  }

  /// `Order status`
  String get fcboardOrderStatus {
    return Intl.message(
      'Order status',
      name: 'fcboardOrderStatus',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get fcboardOrderStatusCancelled {
    return Intl.message(
      'Cancelled',
      name: 'fcboardOrderStatusCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Completed`
  String get fcboardOrderStatusCompleted {
    return Intl.message(
      'Completed',
      name: 'fcboardOrderStatusCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Offset`
  String get fcboardOrderStatusOffset {
    return Intl.message(
      'Offset',
      name: 'fcboardOrderStatusOffset',
      desc: '',
      args: [],
    );
  }

  /// `Activating`
  String get fcboardOrderStatusOpening {
    return Intl.message(
      'Activating',
      name: 'fcboardOrderStatusOpening',
      desc: '',
      args: [],
    );
  }

  /// `Package amount`
  String get fcboardPackageAmount {
    return Intl.message(
      'Package amount',
      name: 'fcboardPackageAmount',
      desc: '',
      args: [],
    );
  }

  /// `Recharge amount`
  String get fcboardRechargeAmount {
    return Intl.message(
      'Recharge amount',
      name: 'fcboardRechargeAmount',
      desc: '',
      args: [],
    );
  }

  /// `Recharge bonus`
  String get fcboardRechargeBonus {
    return Intl.message(
      'Recharge bonus',
      name: 'fcboardRechargeBonus',
      desc: '',
      args: [],
    );
  }

  /// `Amount credited`
  String get fcboardCreditedAmount {
    return Intl.message(
      'Amount credited',
      name: 'fcboardCreditedAmount',
      desc: '',
      args: [],
    );
  }

  /// `Original price`
  String get fcboardOriginalPrice {
    return Intl.message(
      'Original price',
      name: 'fcboardOriginalPrice',
      desc: '',
      args: [],
    );
  }

  /// `Discounted price`
  String get fcboardDiscountedPrice {
    return Intl.message(
      'Discounted price',
      name: 'fcboardDiscountedPrice',
      desc: '',
      args: [],
    );
  }

  /// `Pay now`
  String get fcboardPayNow {
    return Intl.message('Pay now', name: 'fcboardPayNow', desc: '', args: []);
  }

  /// `Payable amount`
  String get fcboardPayableAmount {
    return Intl.message(
      'Payable amount',
      name: 'fcboardPayableAmount',
      desc: '',
      args: [],
    );
  }

  /// `Order amount`
  String get fcboardOrderAmount {
    return Intl.message(
      'Order amount',
      name: 'fcboardOrderAmount',
      desc: '',
      args: [],
    );
  }

  /// `Payable amount`
  String get fcboardActualPaidAmount {
    return Intl.message(
      'Payable amount',
      name: 'fcboardActualPaidAmount',
      desc: '',
      args: [],
    );
  }

  /// `Deducted balance`
  String get fcboardDeductedBalance {
    return Intl.message(
      'Deducted balance',
      name: 'fcboardDeductedBalance',
      desc: '',
      args: [],
    );
  }

  /// `Available balance`
  String get fcboardDeductibleBalance {
    return Intl.message(
      'Available balance',
      name: 'fcboardDeductibleBalance',
      desc: '',
      args: [],
    );
  }

  /// `Remaining`
  String get fcboardRemainingBalance {
    return Intl.message(
      'Remaining',
      name: 'fcboardRemainingBalance',
      desc: '',
      args: [],
    );
  }

  /// `Payment methods`
  String get fcboardPaymentMethods {
    return Intl.message(
      'Payment methods',
      name: 'fcboardPaymentMethods',
      desc: '',
      args: [],
    );
  }

  /// `Period`
  String get fcboardPeriod {
    return Intl.message('Period', name: 'fcboardPeriod', desc: '', args: []);
  }

  /// `Based on plan`
  String get fcboardPlanBased {
    return Intl.message(
      'Based on plan',
      name: 'fcboardPlanBased',
      desc: '',
      args: [],
    );
  }

  /// `Plan expiry email reminder`
  String get fcboardPlanExpiryReminder {
    return Intl.message(
      'Plan expiry email reminder',
      name: 'fcboardPlanExpiryReminder',
      desc: '',
      args: [],
    );
  }

  /// `Plan name`
  String get fcboardPlanName {
    return Intl.message(
      'Plan name',
      name: 'fcboardPlanName',
      desc: '',
      args: [],
    );
  }

  /// `Please wait`
  String get fcboardPleaseWait {
    return Intl.message(
      'Please wait',
      name: 'fcboardPleaseWait',
      desc: '',
      args: [],
    );
  }

  /// `Priority`
  String get fcboardPriority {
    return Intl.message(
      'Priority',
      name: 'fcboardPriority',
      desc: '',
      args: [],
    );
  }

  /// `Product info`
  String get fcboardProductInfo {
    return Intl.message(
      'Product info',
      name: 'fcboardProductInfo',
      desc: '',
      args: [],
    );
  }

  /// `Recharge`
  String get fcboardRecharge {
    return Intl.message(
      'Recharge',
      name: 'fcboardRecharge',
      desc: '',
      args: [],
    );
  }

  /// `Recharge balance`
  String get fcboardRechargeBalance {
    return Intl.message(
      'Recharge balance',
      name: 'fcboardRechargeBalance',
      desc: '',
      args: [],
    );
  }

  /// `The recharge amount will be added to your account balance.`
  String get fcboardRechargeBalanceTip {
    return Intl.message(
      'The recharge amount will be added to your account balance.',
      name: 'fcboardRechargeBalanceTip',
      desc: '',
      args: [],
    );
  }

  /// `Recharge now`
  String get fcboardRechargeNow {
    return Intl.message(
      'Recharge now',
      name: 'fcboardRechargeNow',
      desc: '',
      args: [],
    );
  }

  /// `Redeem now`
  String get fcboardRedeemNow {
    return Intl.message(
      'Redeem now',
      name: 'fcboardRedeemNow',
      desc: '',
      args: [],
    );
  }

  /// `Reset current plan traffic`
  String get fcboardResetCurrentPlanTraffic {
    return Intl.message(
      'Reset current plan traffic',
      name: 'fcboardResetCurrentPlanTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Reset traffic`
  String get fcboardResetTraffic {
    return Intl.message(
      'Reset traffic',
      name: 'fcboardResetTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Reset traffic by plan cycle`
  String get fcboardResetTrafficByPlanCycle {
    return Intl.message(
      'Reset traffic by plan cycle',
      name: 'fcboardResetTrafficByPlanCycle',
      desc: '',
      args: [],
    );
  }

  /// `This will reset the used traffic, but will not extend the plan duration. Continue?`
  String get fcboardResetTrafficConfirmContent {
    return Intl.message(
      'This will reset the used traffic, but will not extend the plan duration. Continue?',
      name: 'fcboardResetTrafficConfirmContent',
      desc: '',
      args: [],
    );
  }

  /// `Start next traffic period`
  String get fcboardStartNewPeriod {
    return Intl.message(
      'Start next traffic period',
      name: 'fcboardStartNewPeriod',
      desc: '',
      args: [],
    );
  }

  /// `This resets used traffic and deducts the remaining duration of the current traffic period from your plan. This action cannot be undone. Continue?`
  String get fcboardNewPeriodConfirmContent {
    return Intl.message(
      'This resets used traffic and deducts the remaining duration of the current traffic period from your plan. This action cannot be undone. Continue?',
      name: 'fcboardNewPeriodConfirmContent',
      desc: '',
      args: [],
    );
  }

  /// `Starting the new traffic period`
  String get fcboardNewPeriodStarting {
    return Intl.message(
      'Starting the new traffic period',
      name: 'fcboardNewPeriodStarting',
      desc: '',
      args: [],
    );
  }

  /// `Checking the operation result`
  String get fcboardNewPeriodCheckingResult {
    return Intl.message(
      'Checking the operation result',
      name: 'fcboardNewPeriodCheckingResult',
      desc: '',
      args: [],
    );
  }

  /// `Unable to confirm the result`
  String get fcboardNewPeriodResultUncertainTitle {
    return Intl.message(
      'Unable to confirm the result',
      name: 'fcboardNewPeriodResultUncertainTitle',
      desc: '',
      args: [],
    );
  }

  /// `The network response was interrupted, so the new traffic period cannot be confirmed yet. Check the result instead of submitting again.`
  String get fcboardNewPeriodResultUncertainContent {
    return Intl.message(
      'The network response was interrupted, so the new traffic period cannot be confirmed yet. Check the result instead of submitting again.',
      name: 'fcboardNewPeriodResultUncertainContent',
      desc: '',
      args: [],
    );
  }

  /// `The new traffic period has started`
  String get fcboardNewPeriodSuccess {
    return Intl.message(
      'The new traffic period has started',
      name: 'fcboardNewPeriodSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Could not start a new traffic period. Try again later.`
  String get fcboardNewPeriodFailed {
    return Intl.message(
      'Could not start a new traffic period. Try again later.',
      name: 'fcboardNewPeriodFailed',
      desc: '',
      args: [],
    );
  }

  /// `Your plan does not have enough remaining time to start a new traffic period.`
  String get fcboardNewPeriodInsufficientDuration {
    return Intl.message(
      'Your plan does not have enough remaining time to start a new traffic period.',
      name: 'fcboardNewPeriodInsufficientDuration',
      desc: '',
      args: [],
    );
  }

  /// `This plan does not allow starting a new traffic period.`
  String get fcboardNewPeriodNotAllowed {
    return Intl.message(
      'This plan does not allow starting a new traffic period.',
      name: 'fcboardNewPeriodNotAllowed',
      desc: '',
      args: [],
    );
  }

  /// `Your data is used up. Select “Start next period” to check eligibility.`
  String get fcboardNewPeriodTrafficExhaustedDetail {
    return Intl.message(
      'Your data is used up. Select “Start next period” to check eligibility.',
      name: 'fcboardNewPeriodTrafficExhaustedDetail',
      desc: '',
      args: [],
    );
  }

  /// `Select recharge amount`
  String get fcboardSelectRechargeAmount {
    return Intl.message(
      'Select recharge amount',
      name: 'fcboardSelectRechargeAmount',
      desc: '',
      args: [],
    );
  }

  /// `Smart routing`
  String get fcboardSmartRouting {
    return Intl.message(
      'Smart routing',
      name: 'fcboardSmartRouting',
      desc: '',
      args: [],
    );
  }

  /// `Submit ticket`
  String get fcboardSubmitTicket {
    return Intl.message(
      'Submit ticket',
      name: 'fcboardSubmitTicket',
      desc: '',
      args: [],
    );
  }

  /// `Submit order`
  String get fcboardSubmitOrder {
    return Intl.message(
      'Submit order',
      name: 'fcboardSubmitOrder',
      desc: '',
      args: [],
    );
  }

  /// `Submitting...`
  String get fcboardSubmitting {
    return Intl.message(
      'Submitting...',
      name: 'fcboardSubmitting',
      desc: '',
      args: [],
    );
  }

  /// `Test latency`
  String get fcboardTestLatency {
    return Intl.message(
      'Test latency',
      name: 'fcboardTestLatency',
      desc: '',
      args: [],
    );
  }

  /// `Latency test failed`
  String get fcboardLatencyTestFailed {
    return Intl.message(
      'Latency test failed',
      name: 'fcboardLatencyTestFailed',
      desc: '',
      args: [],
    );
  }

  /// `Closed`
  String get fcboardTicketClosed {
    return Intl.message(
      'Closed',
      name: 'fcboardTicketClosed',
      desc: '',
      args: [],
    );
  }

  /// `Description`
  String get fcboardTicketDescription {
    return Intl.message(
      'Description',
      name: 'fcboardTicketDescription',
      desc: '',
      args: [],
    );
  }

  /// `Describe your issue in detail`
  String get fcboardTicketDescriptionHint {
    return Intl.message(
      'Describe your issue in detail',
      name: 'fcboardTicketDescriptionHint',
      desc: '',
      args: [],
    );
  }

  /// `Pending support`
  String get fcboardTicketPendingProcessing {
    return Intl.message(
      'Pending support',
      name: 'fcboardTicketPendingProcessing',
      desc: '',
      args: [],
    );
  }

  /// `Pending reply`
  String get fcboardTicketPendingReply {
    return Intl.message(
      'Pending reply',
      name: 'fcboardTicketPendingReply',
      desc: '',
      args: [],
    );
  }

  /// `Replied`
  String get fcboardTicketReplied {
    return Intl.message(
      'Replied',
      name: 'fcboardTicketReplied',
      desc: '',
      args: [],
    );
  }

  /// `Ticket title`
  String get fcboardTicketTitle {
    return Intl.message(
      'Ticket title',
      name: 'fcboardTicketTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enter ticket title`
  String get fcboardTicketTitleHint {
    return Intl.message(
      'Enter ticket title',
      name: 'fcboardTicketTitleHint',
      desc: '',
      args: [],
    );
  }

  /// `Total`
  String get fcboardTotal {
    return Intl.message('Total', name: 'fcboardTotal', desc: '', args: []);
  }

  /// `Traffic details`
  String get fcboardTrafficDetails {
    return Intl.message(
      'Traffic details',
      name: 'fcboardTrafficDetails',
      desc: '',
      args: [],
    );
  }

  /// `Only showing traffic data from the last 30 days`
  String get fcboardTrafficLogHint {
    return Intl.message(
      'Only showing traffic data from the last 30 days',
      name: 'fcboardTrafficLogHint',
      desc: '',
      args: [],
    );
  }

  /// `Renewing the plan will not reset traffic immediately. To use service right away, reset traffic or switch plans. Continue?`
  String get fcboardTrafficExhaustedRenewConfirmContent {
    return Intl.message(
      'Renewing the plan will not reset traffic immediately. To use service right away, reset traffic or switch plans. Continue?',
      name: 'fcboardTrafficExhaustedRenewConfirmContent',
      desc: '',
      args: [],
    );
  }

  /// `Traffic usage email reminder`
  String get fcboardTrafficReminder {
    return Intl.message(
      'Traffic usage email reminder',
      name: 'fcboardTrafficReminder',
      desc: '',
      args: [],
    );
  }

  /// `Unknown period`
  String get fcboardUnknownPeriod {
    return Intl.message(
      'Unknown period',
      name: 'fcboardUnknownPeriod',
      desc: '',
      args: [],
    );
  }

  /// `Unknown plan`
  String get fcboardUnknownPlan {
    return Intl.message(
      'Unknown plan',
      name: 'fcboardUnknownPlan',
      desc: '',
      args: [],
    );
  }

  /// `Unlimited speed`
  String get fcboardUnlimitedSpeed {
    return Intl.message(
      'Unlimited speed',
      name: 'fcboardUnlimitedSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Update nodes`
  String get fcboardUpdateNodes {
    return Intl.message(
      'Update nodes',
      name: 'fcboardUpdateNodes',
      desc: '',
      args: [],
    );
  }

  /// `Upload image`
  String get fcboardUploadImage {
    return Intl.message(
      'Upload image',
      name: 'fcboardUploadImage',
      desc: '',
      args: [],
    );
  }

  /// `Use balance`
  String get fcboardUseBalance {
    return Intl.message(
      'Use balance',
      name: 'fcboardUseBalance',
      desc: '',
      args: [],
    );
  }

  /// `Expired on {date}`
  String fcboardExpiredOnDate(String date) {
    return Intl.message(
      'Expired on $date',
      name: 'fcboardExpiredOnDate',
      desc: '',
      args: [date],
    );
  }

  /// `Expires on {date}, {days} days remaining`
  String fcboardExpiresOnWithDays(String date, int days) {
    return Intl.message(
      'Expires on $date, $days days remaining',
      name: 'fcboardExpiresOnWithDays',
      desc: '',
      args: [date, days],
    );
  }

  /// `Used traffic will reset in {days} days`
  String fcboardResetTrafficInDays(int days) {
    return Intl.message(
      'Used traffic will reset in $days days',
      name: 'fcboardResetTrafficInDays',
      desc: '',
      args: [days],
    );
  }

  /// `Used traffic has been reset today`
  String get fcboardResetTrafficToday {
    return Intl.message(
      'Used traffic has been reset today',
      name: 'fcboardResetTrafficToday',
      desc: 'Shown when traffic reset day is 0 (today)',
      args: [],
    );
  }

  /// `My services`
  String get fcboardMyServices {
    return Intl.message(
      'My services',
      name: 'fcboardMyServices',
      desc: '',
      args: [],
    );
  }

  /// `Software settings`
  String get fcboardSoftwareSettings {
    return Intl.message(
      'Software settings',
      name: 'fcboardSoftwareSettings',
      desc: '',
      args: [],
    );
  }

  /// `Mine`
  String get fcboardMine {
    return Intl.message('Mine', name: 'fcboardMine', desc: '', args: []);
  }

  /// `Valid until {date}`
  String fcboardExpiresOnDate(String date) {
    return Intl.message(
      'Valid until $date',
      name: 'fcboardExpiresOnDate',
      desc: '',
      args: [date],
    );
  }

  /// `Method`
  String get withdrawMethod {
    return Intl.message('Method', name: 'withdrawMethod', desc: '', args: []);
  }

  /// `Select method`
  String get pleaseSelectWithdrawMethod {
    return Intl.message(
      'Select method',
      name: 'pleaseSelectWithdrawMethod',
      desc: '',
      args: [],
    );
  }

  /// `Account`
  String get withdrawAccount {
    return Intl.message('Account', name: 'withdrawAccount', desc: '', args: []);
  }

  /// `Enter account`
  String get pleaseEnterWithdrawAccount {
    return Intl.message(
      'Enter account',
      name: 'pleaseEnterWithdrawAccount',
      desc: '',
      args: [],
    );
  }

  /// `The withdrawal request will be submitted through the ticket system. Please wait for admin review.`
  String get withdrawSubmissionNote {
    return Intl.message(
      'The withdrawal request will be submitted through the ticket system. Please wait for admin review.',
      name: 'withdrawSubmissionNote',
      desc: '',
      args: [],
    );
  }

  /// `Alipay`
  String get withdrawAlipay {
    return Intl.message('Alipay', name: 'withdrawAlipay', desc: '', args: []);
  }

  /// `WeChat Pay`
  String get withdrawWechat {
    return Intl.message(
      'WeChat Pay',
      name: 'withdrawWechat',
      desc: '',
      args: [],
    );
  }

  /// `Amount`
  String get fcboardWithdrawAmount {
    return Intl.message(
      'Amount',
      name: 'fcboardWithdrawAmount',
      desc: '',
      args: [],
    );
  }

  /// `Amount`
  String get fcboardEnterWithdrawAmount {
    return Intl.message(
      'Amount',
      name: 'fcboardEnterWithdrawAmount',
      desc: '',
      args: [],
    );
  }

  /// `Enter an amount greater than 0 with up to two decimal places`
  String get fcboardInvalidWithdrawAmount {
    return Intl.message(
      'Enter an amount greater than 0 with up to two decimal places',
      name: 'fcboardInvalidWithdrawAmount',
      desc: '',
      args: [],
    );
  }

  /// `Withdrawal amount cannot exceed {amount}`
  String fcboardWithdrawAmountExceeded(String amount) {
    return Intl.message(
      'Withdrawal amount cannot exceed $amount',
      name: 'fcboardWithdrawAmountExceeded',
      desc: '',
      args: [amount],
    );
  }

  /// `Withdrawal request submitted`
  String get withdrawRequestSubmitted {
    return Intl.message(
      'Withdrawal request submitted',
      name: 'withdrawRequestSubmitted',
      desc: '',
      args: [],
    );
  }

  /// `Withdrawal request submitted, please wait for review`
  String get withdrawRequestSubmittedWaitReview {
    return Intl.message(
      'Withdrawal request submitted, please wait for review',
      name: 'withdrawRequestSubmittedWaitReview',
      desc: '',
      args: [],
    );
  }

  /// `Submission failed`
  String get withdrawSubmissionFailed {
    return Intl.message(
      'Submission failed',
      name: 'withdrawSubmissionFailed',
      desc: '',
      args: [],
    );
  }

  /// `Submission failed: {error}`
  String withdrawSubmissionFailedWithError(String error) {
    return Intl.message(
      'Submission failed: $error',
      name: 'withdrawSubmissionFailedWithError',
      desc: '',
      args: [error],
    );
  }

  /// `Incorrect email or password`
  String get backendErrorIncorrectEmailOrPassword {
    return Intl.message(
      'Incorrect email or password',
      name: 'backendErrorIncorrectEmailOrPassword',
      desc: '',
      args: [],
    );
  }

  /// `This account has been suspended`
  String get backendErrorAccountSuspended {
    return Intl.message(
      'This account has been suspended',
      name: 'backendErrorAccountSuspended',
      desc: '',
      args: [],
    );
  }

  /// `Email cannot be empty`
  String get backendErrorEmailEmpty {
    return Intl.message(
      'Email cannot be empty',
      name: 'backendErrorEmailEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Email format is incorrect`
  String get backendErrorEmailFormatInvalid {
    return Intl.message(
      'Email format is incorrect',
      name: 'backendErrorEmailFormatInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Password cannot be empty`
  String get backendErrorPasswordEmpty {
    return Intl.message(
      'Password cannot be empty',
      name: 'backendErrorPasswordEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Password must be longer than 8 characters`
  String get backendErrorPasswordTooShort {
    return Intl.message(
      'Password must be longer than 8 characters',
      name: 'backendErrorPasswordTooShort',
      desc: '',
      args: [],
    );
  }

  /// `Verification code is incorrect`
  String get backendErrorVerificationCodeInvalid {
    return Intl.message(
      'Verification code is incorrect',
      name: 'backendErrorVerificationCodeInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Invite code is invalid`
  String get backendErrorInviteCodeInvalid {
    return Intl.message(
      'Invite code is invalid',
      name: 'backendErrorInviteCodeInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Invite code does not exist`
  String get backendErrorInviteCodeNotFound {
    return Intl.message(
      'Invite code does not exist',
      name: 'backendErrorInviteCodeNotFound',
      desc: '',
      args: [],
    );
  }

  /// `This email is already registered`
  String get backendErrorEmailExists {
    return Intl.message(
      'This email is already registered',
      name: 'backendErrorEmailExists',
      desc: '',
      args: [],
    );
  }

  /// `Gift card cannot be empty`
  String get backendErrorGiftCardEmpty {
    return Intl.message(
      'Gift card cannot be empty',
      name: 'backendErrorGiftCardEmpty',
      desc: '',
      args: [],
    );
  }

  /// `User does not exist`
  String get backendErrorUserNotFound {
    return Intl.message(
      'User does not exist',
      name: 'backendErrorUserNotFound',
      desc: '',
      args: [],
    );
  }

  /// `This gift card does not exist`
  String get backendErrorGiftCardNotFound {
    return Intl.message(
      'This gift card does not exist',
      name: 'backendErrorGiftCardNotFound',
      desc: '',
      args: [],
    );
  }

  /// `This gift card is not yet valid`
  String get backendErrorGiftCardNotYetValid {
    return Intl.message(
      'This gift card is not yet valid',
      name: 'backendErrorGiftCardNotYetValid',
      desc: '',
      args: [],
    );
  }

  /// `This gift card has expired`
  String get backendErrorGiftCardExpired {
    return Intl.message(
      'This gift card has expired',
      name: 'backendErrorGiftCardExpired',
      desc: '',
      args: [],
    );
  }

  /// `This gift card has reached its usage limit`
  String get backendErrorGiftCardLimitReached {
    return Intl.message(
      'This gift card has reached its usage limit',
      name: 'backendErrorGiftCardLimitReached',
      desc: '',
      args: [],
    );
  }

  /// `This gift card has already been used by this user`
  String get backendErrorGiftCardAlreadyUsedByUser {
    return Intl.message(
      'This gift card has already been used by this user',
      name: 'backendErrorGiftCardAlreadyUsedByUser',
      desc: '',
      args: [],
    );
  }

  /// `This gift card type is not applicable`
  String get backendErrorGiftCardTypeNotSuitable {
    return Intl.message(
      'This gift card type is not applicable',
      name: 'backendErrorGiftCardTypeNotSuitable',
      desc: '',
      args: [],
    );
  }

  /// `Unknown gift card type`
  String get backendErrorGiftCardTypeUnknown {
    return Intl.message(
      'Unknown gift card type',
      name: 'backendErrorGiftCardTypeUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Save failed, please try again later`
  String get backendErrorSaveFailed {
    return Intl.message(
      'Save failed, please try again later',
      name: 'backendErrorSaveFailed',
      desc: '',
      args: [],
    );
  }

  /// `Withdrawal method cannot be empty`
  String get backendErrorWithdrawalMethodEmpty {
    return Intl.message(
      'Withdrawal method cannot be empty',
      name: 'backendErrorWithdrawalMethodEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Withdrawal account cannot be empty`
  String get backendErrorWithdrawalAccountEmpty {
    return Intl.message(
      'Withdrawal account cannot be empty',
      name: 'backendErrorWithdrawalAccountEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Withdrawal is currently not supported`
  String get backendErrorWithdrawNotSupported {
    return Intl.message(
      'Withdrawal is currently not supported',
      name: 'backendErrorWithdrawNotSupported',
      desc: '',
      args: [],
    );
  }

  /// `Unsupported withdrawal method`
  String get backendErrorWithdrawalMethodUnsupported {
    return Intl.message(
      'Unsupported withdrawal method',
      name: 'backendErrorWithdrawalMethodUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `Failed to create withdrawal ticket`
  String get backendErrorFailedToOpenTicket {
    return Intl.message(
      'Failed to create withdrawal ticket',
      name: 'backendErrorFailedToOpenTicket',
      desc: '',
      args: [],
    );
  }

  /// `Insufficient commission balance`
  String get backendErrorInsufficientCommissionBalance {
    return Intl.message(
      'Insufficient commission balance',
      name: 'backendErrorInsufficientCommissionBalance',
      desc: '',
      args: [],
    );
  }

  /// `Transfer failed`
  String get backendErrorTransferFailed {
    return Intl.message(
      'Transfer failed',
      name: 'backendErrorTransferFailed',
      desc: '',
      args: [],
    );
  }

  /// `Transfer amount cannot be empty`
  String get backendErrorTransferAmountEmpty {
    return Intl.message(
      'Transfer amount cannot be empty',
      name: 'backendErrorTransferAmountEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Transfer amount parameter is invalid`
  String get backendErrorTransferAmountInvalid {
    return Intl.message(
      'Transfer amount parameter is invalid',
      name: 'backendErrorTransferAmountInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Coupon cannot be empty`
  String get backendErrorCouponEmpty {
    return Intl.message(
      'Coupon cannot be empty',
      name: 'backendErrorCouponEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Coupon is invalid`
  String get backendErrorCouponInvalid {
    return Intl.message(
      'Coupon is invalid',
      name: 'backendErrorCouponInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Coupon does not exist`
  String get backendErrorCouponNotFound {
    return Intl.message(
      'Coupon does not exist',
      name: 'backendErrorCouponNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Coupon has expired`
  String get backendErrorCouponExpired {
    return Intl.message(
      'Coupon has expired',
      name: 'backendErrorCouponExpired',
      desc: '',
      args: [],
    );
  }

  /// `Coupon usage limit has been reached`
  String get backendErrorCouponLimitExceeded {
    return Intl.message(
      'Coupon usage limit has been reached',
      name: 'backendErrorCouponLimitExceeded',
      desc: '',
      args: [],
    );
  }

  /// `Order does not exist`
  String get backendErrorOrderNotFound {
    return Intl.message(
      'Order does not exist',
      name: 'backendErrorOrderNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Plan does not exist`
  String get backendErrorPlanNotFound {
    return Intl.message(
      'Plan does not exist',
      name: 'backendErrorPlanNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Ticket does not exist`
  String get backendErrorTicketNotFound {
    return Intl.message(
      'Ticket does not exist',
      name: 'backendErrorTicketNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Ticket is closed`
  String get backendErrorTicketClosed {
    return Intl.message(
      'Ticket is closed',
      name: 'backendErrorTicketClosed',
      desc: '',
      args: [],
    );
  }

  /// `Old password is incorrect`
  String get backendErrorOldPasswordWrong {
    return Intl.message(
      'Old password is incorrect',
      name: 'backendErrorOldPasswordWrong',
      desc: '',
      args: [],
    );
  }

  /// `New password cannot be empty`
  String get backendErrorNewPasswordEmpty {
    return Intl.message(
      'New password cannot be empty',
      name: 'backendErrorNewPasswordEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Reset failed, please try again later`
  String get backendErrorResetFailed {
    return Intl.message(
      'Reset failed, please try again later',
      name: 'backendErrorResetFailed',
      desc: '',
      args: [],
    );
  }

  /// `Too many password errors, please try again later`
  String get backendErrorTooManyPasswordErrorsGeneric {
    return Intl.message(
      'Too many password errors, please try again later',
      name: 'backendErrorTooManyPasswordErrorsGeneric',
      desc: '',
      args: [],
    );
  }

  /// `Too many password errors, please try again after {minute} minutes`
  String backendErrorTooManyPasswordErrors(String minute) {
    return Intl.message(
      'Too many password errors, please try again after $minute minutes',
      name: 'backendErrorTooManyPasswordErrors',
      desc: '',
      args: [minute],
    );
  }

  /// `Too many requests, please try again later`
  String get backendErrorTooManyRequests {
    return Intl.message(
      'Too many requests, please try again later',
      name: 'backendErrorTooManyRequests',
      desc: '',
      args: [],
    );
  }

  /// `The minimum withdrawal commission has not been reached`
  String get backendErrorMinimumWithdrawalCommissionGeneric {
    return Intl.message(
      'The minimum withdrawal commission has not been reached',
      name: 'backendErrorMinimumWithdrawalCommissionGeneric',
      desc: '',
      args: [],
    );
  }

  /// `The minimum withdrawal commission is {limit}`
  String backendErrorMinimumWithdrawalCommission(String limit) {
    return Intl.message(
      'The minimum withdrawal commission is $limit',
      name: 'backendErrorMinimumWithdrawalCommission',
      desc: '',
      args: [limit],
    );
  }

  /// `Login failed`
  String get backendFallbackLoginFailed {
    return Intl.message(
      'Login failed',
      name: 'backendFallbackLoginFailed',
      desc: '',
      args: [],
    );
  }

  /// `Register failed`
  String get backendFallbackRegisterFailed {
    return Intl.message(
      'Register failed',
      name: 'backendFallbackRegisterFailed',
      desc: '',
      args: [],
    );
  }

  /// `Failed to send verification code`
  String get backendFallbackEmailVerifyFailed {
    return Intl.message(
      'Failed to send verification code',
      name: 'backendFallbackEmailVerifyFailed',
      desc: '',
      args: [],
    );
  }

  /// `Transfer failed`
  String get backendFallbackTransferFailed {
    return Intl.message(
      'Transfer failed',
      name: 'backendFallbackTransferFailed',
      desc: '',
      args: [],
    );
  }

  /// `Password operation failed`
  String get backendFallbackPasswordFailed {
    return Intl.message(
      'Password operation failed',
      name: 'backendFallbackPasswordFailed',
      desc: '',
      args: [],
    );
  }

  /// `Coupon check failed`
  String get backendFallbackCouponFailed {
    return Intl.message(
      'Coupon check failed',
      name: 'backendFallbackCouponFailed',
      desc: '',
      args: [],
    );
  }

  /// `Order operation failed`
  String get backendFallbackOrderFailed {
    return Intl.message(
      'Order operation failed',
      name: 'backendFallbackOrderFailed',
      desc: '',
      args: [],
    );
  }

  /// `Ticket operation failed`
  String get backendFallbackTicketFailed {
    return Intl.message(
      'Ticket operation failed',
      name: 'backendFallbackTicketFailed',
      desc: '',
      args: [],
    );
  }

  /// `Operation failed`
  String get backendFallbackOperationFailed {
    return Intl.message(
      'Operation failed',
      name: 'backendFallbackOperationFailed',
      desc: '',
      args: [],
    );
  }

  /// `Device Management`
  String get fcboardDeviceManagement {
    return Intl.message(
      'Device Management',
      name: 'fcboardDeviceManagement',
      desc: '',
      args: [],
    );
  }

  /// `Join Group`
  String get fcboardJoinGroup {
    return Intl.message(
      'Join Group',
      name: 'fcboardJoinGroup',
      desc: '',
      args: [],
    );
  }

  /// `Tools & settings`
  String get fcboardToolsSettings {
    return Intl.message(
      'Tools & settings',
      name: 'fcboardToolsSettings',
      desc: '',
      args: [],
    );
  }

  /// `Contact Customer Service`
  String get fcboardContactCustomerService {
    return Intl.message(
      'Contact Customer Service',
      name: 'fcboardContactCustomerService',
      desc: '',
      args: [],
    );
  }

  /// `¥{amount}`
  String fcboardBalanceWithAmount(Object amount) {
    return Intl.message(
      '¥$amount',
      name: 'fcboardBalanceWithAmount',
      desc: '',
      args: [amount],
    );
  }

  /// `Group link not configured`
  String get fcboardGroupLinkNotConfigured {
    return Intl.message(
      'Group link not configured',
      name: 'fcboardGroupLinkNotConfigured',
      desc: '',
      args: [],
    );
  }

  /// `Failed to get group link`
  String get fcboardGetGroupLinkFailed {
    return Intl.message(
      'Failed to get group link',
      name: 'fcboardGetGroupLinkFailed',
      desc: '',
      args: [],
    );
  }

  /// `Gift Card Code`
  String get fcboardGiftCardCodeLabel {
    return Intl.message(
      'Gift Card Code',
      name: 'fcboardGiftCardCodeLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter gift card redemption code`
  String get fcboardEnterGiftCardCodeHint {
    return Intl.message(
      'Enter gift card redemption code',
      name: 'fcboardEnterGiftCardCodeHint',
      desc: '',
      args: [],
    );
  }

  /// `Please enter gift card code`
  String get fcboardPleaseEnterGiftCardCode {
    return Intl.message(
      'Please enter gift card code',
      name: 'fcboardPleaseEnterGiftCardCode',
      desc: '',
      args: [],
    );
  }

  /// `Redeem successful`
  String get fcboardRedeemSuccess {
    return Intl.message(
      'Redeem successful',
      name: 'fcboardRedeemSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Redeem failed`
  String get fcboardRedeemFailed {
    return Intl.message(
      'Redeem failed',
      name: 'fcboardRedeemFailed',
      desc: '',
      args: [],
    );
  }

  /// `Redeem failed: {error}`
  String fcboardRedeemFailedWithError(Object error) {
    return Intl.message(
      'Redeem failed: $error',
      name: 'fcboardRedeemFailedWithError',
      desc: '',
      args: [error],
    );
  }

  /// `Redeem failed: this gift card has already been used by this user`
  String get fcboardGiftCardAlreadyUsedByUser {
    return Intl.message(
      'Redeem failed: this gift card has already been used by this user',
      name: 'fcboardGiftCardAlreadyUsedByUser',
      desc: '',
      args: [],
    );
  }

  /// `Redeem failed: this gift card does not exist`
  String get fcboardGiftCardNotFound {
    return Intl.message(
      'Redeem failed: this gift card does not exist',
      name: 'fcboardGiftCardNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Redeem successful: user information has been refreshed automatically`
  String get fcboardGiftCardRedeemSuccessRefreshed {
    return Intl.message(
      'Redeem successful: user information has been refreshed automatically',
      name: 'fcboardGiftCardRedeemSuccessRefreshed',
      desc: '',
      args: [],
    );
  }

  /// `Copy code`
  String get fcboardCopyInviteCode {
    return Intl.message(
      'Copy code',
      name: 'fcboardCopyInviteCode',
      desc: '',
      args: [],
    );
  }

  /// `Copy Link`
  String get fcboardCopyInviteLink {
    return Intl.message(
      'Copy Link',
      name: 'fcboardCopyInviteLink',
      desc: '',
      args: [],
    );
  }

  /// `Gift Card Redeem`
  String get fcboardGiftCardRedeemTitle {
    return Intl.message(
      'Gift Card Redeem',
      name: 'fcboardGiftCardRedeemTitle',
      desc: '',
      args: [],
    );
  }

  /// `Redemption history`
  String get fcboardGiftCardRedemptionRecords {
    return Intl.message(
      'Redemption history',
      name: 'fcboardGiftCardRedemptionRecords',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load redemption history`
  String get fcboardGiftCardRedemptionsLoadFailed {
    return Intl.message(
      'Failed to load redemption history',
      name: 'fcboardGiftCardRedemptionsLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `No redemption history`
  String get fcboardNoGiftCardRedemptions {
    return Intl.message(
      'No redemption history',
      name: 'fcboardNoGiftCardRedemptions',
      desc: '',
      args: [],
    );
  }

  /// `Account balance ¥{amount}`
  String fcboardGiftCardBalanceValue(Object amount) {
    return Intl.message(
      'Account balance ¥$amount',
      name: 'fcboardGiftCardBalanceValue',
      desc: '',
      args: [amount],
    );
  }

  /// `{days} day subscription duration`
  String fcboardGiftCardSubscriptionDuration(Object days) {
    return Intl.message(
      '$days day subscription duration',
      name: 'fcboardGiftCardSubscriptionDuration',
      desc: '',
      args: [days],
    );
  }

  /// `{amount} GB plan traffic`
  String fcboardGiftCardPlanTraffic(Object amount) {
    return Intl.message(
      '$amount GB plan traffic',
      name: 'fcboardGiftCardPlanTraffic',
      desc: '',
      args: [amount],
    );
  }

  /// `Reset plan traffic`
  String get fcboardGiftCardResetPlanTraffic {
    return Intl.message(
      'Reset plan traffic',
      name: 'fcboardGiftCardResetPlanTraffic',
      desc: '',
      args: [],
    );
  }

  /// `{name} ({days} days)`
  String fcboardGiftCardPlanDuration(Object name, Object days) {
    return Intl.message(
      '$name ($days days)',
      name: 'fcboardGiftCardPlanDuration',
      desc: '',
      args: [name, days],
    );
  }

  /// `Plan ({days} days)`
  String fcboardGiftCardPlanDurationFallback(Object days) {
    return Intl.message(
      'Plan ($days days)',
      name: 'fcboardGiftCardPlanDurationFallback',
      desc: '',
      args: [days],
    );
  }

  /// `1. Gift cards can be redeemed for account balance, traffic, subscription duration, and more.`
  String get fcboardGiftCardUsageGuideItem1 {
    return Intl.message(
      '1. Gift cards can be redeemed for account balance, traffic, subscription duration, and more.',
      name: 'fcboardGiftCardUsageGuideItem1',
      desc: '',
      args: [],
    );
  }

  /// `2. Gift cards can only be used with this account.`
  String get fcboardGiftCardUsageGuideItem2 {
    return Intl.message(
      '2. Gift cards can only be used with this account.',
      name: 'fcboardGiftCardUsageGuideItem2',
      desc: '',
      args: [],
    );
  }

  /// `3. Redemptions cannot be reversed.`
  String get fcboardGiftCardUsageGuideItem3 {
    return Intl.message(
      '3. Redemptions cannot be reversed.',
      name: 'fcboardGiftCardUsageGuideItem3',
      desc: '',
      args: [],
    );
  }

  /// `Device removed`
  String get fcboardDeviceRemoved {
    return Intl.message(
      'Device removed',
      name: 'fcboardDeviceRemoved',
      desc: '',
      args: [],
    );
  }

  /// `Online`
  String get fcboardDeviceOnline {
    return Intl.message(
      'Online',
      name: 'fcboardDeviceOnline',
      desc: '',
      args: [],
    );
  }

  /// `Offline`
  String get fcboardDeviceOffline {
    return Intl.message(
      'Offline',
      name: 'fcboardDeviceOffline',
      desc: '',
      args: [],
    );
  }

  /// `Removed`
  String get fcboardDeviceRevoked {
    return Intl.message(
      'Removed',
      name: 'fcboardDeviceRevoked',
      desc: '',
      args: [],
    );
  }

  /// `Expired`
  String get fcboardDeviceExpired {
    return Intl.message(
      'Expired',
      name: 'fcboardDeviceExpired',
      desc: '',
      args: [],
    );
  }

  /// `Unknown`
  String get fcboardDeviceUnknown {
    return Intl.message(
      'Unknown',
      name: 'fcboardDeviceUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Current device`
  String get fcboardDeviceCurrentDeviceLabel {
    return Intl.message(
      'Current device',
      name: 'fcboardDeviceCurrentDeviceLabel',
      desc: '',
      args: [],
    );
  }

  /// `History`
  String get fcboardDeviceHistory {
    return Intl.message(
      'History',
      name: 'fcboardDeviceHistory',
      desc: '',
      args: [],
    );
  }

  /// `Only removal records within 90 days are kept. Older records will be automatically cleaned up.`
  String get fcboardDeviceHistoryHint {
    return Intl.message(
      'Only removal records within 90 days are kept. Older records will be automatically cleaned up.',
      name: 'fcboardDeviceHistoryHint',
      desc: '',
      args: [],
    );
  }

  /// `Devices offline for more than 30 days will be automatically removed.`
  String get fcboardDeviceAutoOfflineHint {
    return Intl.message(
      'Devices offline for more than 30 days will be automatically removed.',
      name: 'fcboardDeviceAutoOfflineHint',
      desc: '',
      args: [],
    );
  }

  /// `Unlimited`
  String get fcboardDeviceUnlimited {
    return Intl.message(
      'Unlimited',
      name: 'fcboardDeviceUnlimited',
      desc: '',
      args: [],
    );
  }

  /// `No device records`
  String get fcboardDeviceNoRecords {
    return Intl.message(
      'No device records',
      name: 'fcboardDeviceNoRecords',
      desc: '',
      args: [],
    );
  }

  /// `Devices you've signed in with will appear here for easy management.`
  String get fcboardDeviceNoRecordsHint {
    return Intl.message(
      'Devices you\'ve signed in with will appear here for easy management.',
      name: 'fcboardDeviceNoRecordsHint',
      desc: '',
      args: [],
    );
  }

  /// `Device ID`
  String get fcboardDeviceLabelId {
    return Intl.message(
      'Device ID',
      name: 'fcboardDeviceLabelId',
      desc: '',
      args: [],
    );
  }

  /// `OS Version`
  String get fcboardDeviceLabelOsVersion {
    return Intl.message(
      'OS Version',
      name: 'fcboardDeviceLabelOsVersion',
      desc: '',
      args: [],
    );
  }

  /// `Last IP`
  String get fcboardDeviceLabelLastIp {
    return Intl.message(
      'Last IP',
      name: 'fcboardDeviceLabelLastIp',
      desc: '',
      args: [],
    );
  }

  /// `Location`
  String get fcboardDeviceLabelRegion {
    return Intl.message(
      'Location',
      name: 'fcboardDeviceLabelRegion',
      desc: '',
      args: [],
    );
  }

  /// `Revoked at`
  String get fcboardDeviceLabelRevokedAt {
    return Intl.message(
      'Revoked at',
      name: 'fcboardDeviceLabelRevokedAt',
      desc: '',
      args: [],
    );
  }

  /// `Revoked by`
  String get fcboardDeviceLabelRevokedBy {
    return Intl.message(
      'Revoked by',
      name: 'fcboardDeviceLabelRevokedBy',
      desc: '',
      args: [],
    );
  }

  /// `Last online`
  String get fcboardDeviceLabelLastOnline {
    return Intl.message(
      'Last online',
      name: 'fcboardDeviceLabelLastOnline',
      desc: '',
      args: [],
    );
  }

  /// `Unknown version`
  String get fcboardDeviceUnknownVersion {
    return Intl.message(
      'Unknown version',
      name: 'fcboardDeviceUnknownVersion',
      desc: '',
      args: [],
    );
  }

  /// `Remove device`
  String get fcboardDeviceRemoveTitle {
    return Intl.message(
      'Remove device',
      name: 'fcboardDeviceRemoveTitle',
      desc: '',
      args: [],
    );
  }

  /// `This is your current device. Removing it will log you out immediately.`
  String get fcboardDeviceRemoveCurrentConfirm {
    return Intl.message(
      'This is your current device. Removing it will log you out immediately.',
      name: 'fcboardDeviceRemoveCurrentConfirm',
      desc: '',
      args: [],
    );
  }

  /// `{count} active · Limit {limit}`
  String fcboardDeviceSummary(Object count, Object limit) {
    return Intl.message(
      '$count active · Limit $limit',
      name: 'fcboardDeviceSummary',
      desc: '',
      args: [count, limit],
    );
  }

  /// `Connection Health`
  String get fcboardConnectionHealth {
    return Intl.message(
      'Connection Health',
      name: 'fcboardConnectionHealth',
      desc: '',
      args: [],
    );
  }

  /// `Check server, subscription, node, and device status`
  String get fcboardConnectionHealthSubtitle {
    return Intl.message(
      'Check server, subscription, node, and device status',
      name: 'fcboardConnectionHealthSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Server status`
  String get fcboardServerStatus {
    return Intl.message(
      'Server status',
      name: 'fcboardServerStatus',
      desc: '',
      args: [],
    );
  }

  /// `Gateway status`
  String get fcboardGatewayStatus {
    return Intl.message(
      'Gateway status',
      name: 'fcboardGatewayStatus',
      desc: '',
      args: [],
    );
  }

  /// `Subscription status`
  String get fcboardSubscriptionHealth {
    return Intl.message(
      'Subscription status',
      name: 'fcboardSubscriptionHealth',
      desc: '',
      args: [],
    );
  }

  /// `Node status`
  String get fcboardNodeHealth {
    return Intl.message(
      'Node status',
      name: 'fcboardNodeHealth',
      desc: '',
      args: [],
    );
  }

  /// `Device status`
  String get fcboardDeviceHealth {
    return Intl.message(
      'Device status',
      name: 'fcboardDeviceHealth',
      desc: '',
      args: [],
    );
  }

  /// `Healthy`
  String get fcboardHealthy {
    return Intl.message('Healthy', name: 'fcboardHealthy', desc: '', args: []);
  }

  /// `Needs attention`
  String get fcboardNeedsAttention {
    return Intl.message(
      'Needs attention',
      name: 'fcboardNeedsAttention',
      desc: '',
      args: [],
    );
  }

  /// `Current gateway`
  String get fcboardCurrentGateway {
    return Intl.message(
      'Current gateway',
      name: 'fcboardCurrentGateway',
      desc: '',
      args: [],
    );
  }

  /// `Current business API`
  String get fcboardCurrentBusinessApi {
    return Intl.message(
      'Current business API',
      name: 'fcboardCurrentBusinessApi',
      desc: '',
      args: [],
    );
  }

  /// `{count} candidates`
  String fcboardGatewayCandidateCount(Object count) {
    return Intl.message(
      '$count candidates',
      name: 'fcboardGatewayCandidateCount',
      desc: '',
      args: [count],
    );
  }

  /// `{healthy}/{total} available`
  String fcboardServiceAvailableCount(Object healthy, Object total) {
    return Intl.message(
      '$healthy/$total available',
      name: 'fcboardServiceAvailableCount',
      desc: '',
      args: [healthy, total],
    );
  }

  /// `Checking all endpoints`
  String get fcboardServiceCheckingEndpoints {
    return Intl.message(
      'Checking all endpoints',
      name: 'fcboardServiceCheckingEndpoints',
      desc: '',
      args: [],
    );
  }

  /// `Detailed status is temporarily unavailable`
  String get fcboardServiceStatusUnavailable {
    return Intl.message(
      'Detailed status is temporarily unavailable',
      name: 'fcboardServiceStatusUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `This gateway version does not support detailed checks`
  String get fcboardServiceStatusUnsupported {
    return Intl.message(
      'This gateway version does not support detailed checks',
      name: 'fcboardServiceStatusUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `In use`
  String get fcboardServiceInUse {
    return Intl.message(
      'In use',
      name: 'fcboardServiceInUse',
      desc: '',
      args: [],
    );
  }

  /// `Primary`
  String get fcboardServicePrimary {
    return Intl.message(
      'Primary',
      name: 'fcboardServicePrimary',
      desc: '',
      args: [],
    );
  }

  /// `Backup {index}`
  String fcboardServiceBackup(Object index) {
    return Intl.message(
      'Backup $index',
      name: 'fcboardServiceBackup',
      desc: '',
      args: [index],
    );
  }

  /// `Business API {index}`
  String fcboardBusinessApiLabel(Object index) {
    return Intl.message(
      'Business API $index',
      name: 'fcboardBusinessApiLabel',
      desc: '',
      args: [index],
    );
  }

  /// `Gateway API {index}`
  String fcboardGatewayApiLabel(Object index) {
    return Intl.message(
      'Gateway API $index',
      name: 'fcboardGatewayApiLabel',
      desc: '',
      args: [index],
    );
  }

  /// `Healthy`
  String get fcboardServiceStateHealthy {
    return Intl.message(
      'Healthy',
      name: 'fcboardServiceStateHealthy',
      desc: '',
      args: [],
    );
  }

  /// `Confirming recovery`
  String get fcboardServiceStateRecovering {
    return Intl.message(
      'Confirming recovery',
      name: 'fcboardServiceStateRecovering',
      desc: '',
      args: [],
    );
  }

  /// `Circuit open`
  String get fcboardServiceStateCircuitOpen {
    return Intl.message(
      'Circuit open',
      name: 'fcboardServiceStateCircuitOpen',
      desc: '',
      args: [],
    );
  }

  /// `Connection timed out`
  String get fcboardServiceStateTimeout {
    return Intl.message(
      'Connection timed out',
      name: 'fcboardServiceStateTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Service error`
  String get fcboardServiceStateServerError {
    return Intl.message(
      'Service error',
      name: 'fcboardServiceStateServerError',
      desc: '',
      args: [],
    );
  }

  /// `Unreachable`
  String get fcboardServiceStateUnreachable {
    return Intl.message(
      'Unreachable',
      name: 'fcboardServiceStateUnreachable',
      desc: '',
      args: [],
    );
  }

  /// `Unavailable`
  String get fcboardServiceStateUnavailable {
    return Intl.message(
      'Unavailable',
      name: 'fcboardServiceStateUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Not checked`
  String get fcboardServiceStateUnknown {
    return Intl.message(
      'Not checked',
      name: 'fcboardServiceStateUnknown',
      desc: '',
      args: [],
    );
  }

  /// `{latency}ms`
  String fcboardServiceLatency(Object latency) {
    return Intl.message(
      '${latency}ms',
      name: 'fcboardServiceLatency',
      desc: '',
      args: [latency],
    );
  }

  /// `Recovery {current}/{required}`
  String fcboardServiceRecoveryProgress(Object current, Object required) {
    return Intl.message(
      'Recovery $current/$required',
      name: 'fcboardServiceRecoveryProgress',
      desc: '',
      args: [current, required],
    );
  }

  /// `Retry check in {seconds}s`
  String fcboardServiceCircuitRemaining(Object seconds) {
    return Intl.message(
      'Retry check in ${seconds}s',
      name: 'fcboardServiceCircuitRemaining',
      desc: '',
      args: [seconds],
    );
  }

  /// `Status source`
  String get fcboardServiceStatusSource {
    return Intl.message(
      'Status source',
      name: 'fcboardServiceStatusSource',
      desc: '',
      args: [],
    );
  }

  /// `Checked at`
  String get fcboardServiceCheckedAt {
    return Intl.message(
      'Checked at',
      name: 'fcboardServiceCheckedAt',
      desc: '',
      args: [],
    );
  }

  /// `No active gateway`
  String get fcboardNoGatewayActive {
    return Intl.message(
      'No active gateway',
      name: 'fcboardNoGatewayActive',
      desc: '',
      args: [],
    );
  }

  /// `Current domain`
  String get fcboardCurrentDomain {
    return Intl.message(
      'Current domain',
      name: 'fcboardCurrentDomain',
      desc: '',
      args: [],
    );
  }

  /// `{count} nodes`
  String fcboardNodeCount(Object count) {
    return Intl.message(
      '$count nodes',
      name: 'fcboardNodeCount',
      desc: '',
      args: [count],
    );
  }

  /// `Run check`
  String get fcboardRunDiagnosis {
    return Intl.message(
      'Run check',
      name: 'fcboardRunDiagnosis',
      desc: '',
      args: [],
    );
  }

  /// `Test current node`
  String get fcboardTestCurrentNode {
    return Intl.message(
      'Test current node',
      name: 'fcboardTestCurrentNode',
      desc: '',
      args: [],
    );
  }

  /// `Manage devices`
  String get fcboardManageDevices {
    return Intl.message(
      'Manage devices',
      name: 'fcboardManageDevices',
      desc: '',
      args: [],
    );
  }

  /// `View orders`
  String get fcboardCheckOrders {
    return Intl.message(
      'View orders',
      name: 'fcboardCheckOrders',
      desc: '',
      args: [],
    );
  }

  /// `Smart latency test started`
  String get fcboardSmartLatencyStarted {
    return Intl.message(
      'Smart latency test started',
      name: 'fcboardSmartLatencyStarted',
      desc: '',
      args: [],
    );
  }

  /// `If you paid but it has not arrived, refresh the order status.`
  String get fcboardPendingOrdersHint {
    return Intl.message(
      'If you paid but it has not arrived, refresh the order status.',
      name: 'fcboardPendingOrdersHint',
      desc: '',
      args: [],
    );
  }

  /// `Syncing account subscription...`
  String get fcboardSyncingSubscription {
    return Intl.message(
      'Syncing account subscription...',
      name: 'fcboardSyncingSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Buy plan`
  String get fcboardBuyPlan {
    return Intl.message('Buy plan', name: 'fcboardBuyPlan', desc: '', args: []);
  }

  /// `Latest event`
  String get fcboardHealthLastEvent {
    return Intl.message(
      'Latest event',
      name: 'fcboardHealthLastEvent',
      desc: '',
      args: [],
    );
  }

  /// `Copy diagnostics`
  String get fcboardCopyDiagnosticBundle {
    return Intl.message(
      'Copy diagnostics',
      name: 'fcboardCopyDiagnosticBundle',
      desc: '',
      args: [],
    );
  }

  /// `Diagnostics copied`
  String get fcboardDiagnosticBundleCopied {
    return Intl.message(
      'Diagnostics copied',
      name: 'fcboardDiagnosticBundleCopied',
      desc: '',
      args: [],
    );
  }

  /// `Checking helper`
  String get fcboardCoreStageCheckingHelper {
    return Intl.message(
      'Checking helper',
      name: 'fcboardCoreStageCheckingHelper',
      desc: '',
      args: [],
    );
  }

  /// `Starting service`
  String get fcboardCoreStageStartingService {
    return Intl.message(
      'Starting service',
      name: 'fcboardCoreStageStartingService',
      desc: '',
      args: [],
    );
  }

  /// `Helper reused`
  String get fcboardCoreStageHelperReady {
    return Intl.message(
      'Helper reused',
      name: 'fcboardCoreStageHelperReady',
      desc: '',
      args: [],
    );
  }

  /// `Reconnecting core`
  String get fcboardCoreStageCoreConnecting {
    return Intl.message(
      'Reconnecting core',
      name: 'fcboardCoreStageCoreConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Applying TUN`
  String get fcboardCoreStageTunApplying {
    return Intl.message(
      'Applying TUN',
      name: 'fcboardCoreStageTunApplying',
      desc: '',
      args: [],
    );
  }

  /// `Connected`
  String get fcboardCoreStageConnected {
    return Intl.message(
      'Connected',
      name: 'fcboardCoreStageConnected',
      desc: '',
      args: [],
    );
  }

  /// `Disconnecting`
  String get fcboardCoreStageStopping {
    return Intl.message(
      'Disconnecting',
      name: 'fcboardCoreStageStopping',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed`
  String get fcboardCoreStageFailed {
    return Intl.message(
      'Connection failed',
      name: 'fcboardCoreStageFailed',
      desc: '',
      args: [],
    );
  }

  /// `Checking subscription`
  String get fcboardCheckingSubscription {
    return Intl.message(
      'Checking subscription',
      name: 'fcboardCheckingSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Connecting`
  String get fcboardConnecting {
    return Intl.message(
      'Connecting',
      name: 'fcboardConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Disconnecting`
  String get fcboardDisconnecting {
    return Intl.message(
      'Disconnecting',
      name: 'fcboardDisconnecting',
      desc: '',
      args: [],
    );
  }

  /// `Subscription import: {message}`
  String fcboardHealthSubscriptionImport(String message) {
    return Intl.message(
      'Subscription import: $message',
      name: 'fcboardHealthSubscriptionImport',
      desc: '',
      args: [message],
    );
  }

  /// `Running`
  String get fcboardHealthCoreRunning {
    return Intl.message(
      'Running',
      name: 'fcboardHealthCoreRunning',
      desc: '',
      args: [],
    );
  }

  /// `Applied`
  String get fcboardHealthTunApplied {
    return Intl.message(
      'Applied',
      name: 'fcboardHealthTunApplied',
      desc: '',
      args: [],
    );
  }

  /// `Waiting to apply`
  String get fcboardHealthTunPending {
    return Intl.message(
      'Waiting to apply',
      name: 'fcboardHealthTunPending',
      desc: '',
      args: [],
    );
  }

  /// `Enabled`
  String get fcboardHealthEnabled {
    return Intl.message(
      'Enabled',
      name: 'fcboardHealthEnabled',
      desc: '',
      args: [],
    );
  }

  /// `Disabled`
  String get fcboardHealthDisabled {
    return Intl.message(
      'Disabled',
      name: 'fcboardHealthDisabled',
      desc: '',
      args: [],
    );
  }

  /// `DNS`
  String get fcboardHealthDns {
    return Intl.message('DNS', name: 'fcboardHealthDns', desc: '', args: []);
  }

  /// `Using custom DNS`
  String get fcboardHealthDnsCustom {
    return Intl.message(
      'Using custom DNS',
      name: 'fcboardHealthDnsCustom',
      desc: '',
      args: [],
    );
  }

  /// `Using default DNS`
  String get fcboardHealthDnsDefault {
    return Intl.message(
      'Using default DNS',
      name: 'fcboardHealthDnsDefault',
      desc: '',
      args: [],
    );
  }

  /// `One-click repair`
  String get fcboardOneClickRepair {
    return Intl.message(
      'One-click repair',
      name: 'fcboardOneClickRepair',
      desc: '',
      args: [],
    );
  }

  /// `Repair completed`
  String get fcboardRepairCompleted {
    return Intl.message(
      'Repair completed',
      name: 'fcboardRepairCompleted',
      desc: '',
      args: [],
    );
  }

  /// `Helper`
  String get fcboardHealthHelper {
    return Intl.message(
      'Helper',
      name: 'fcboardHealthHelper',
      desc: '',
      args: [],
    );
  }

  /// `Windows helper is not required on this platform`
  String get fcboardHealthHelperNotRequired {
    return Intl.message(
      'Windows helper is not required on this platform',
      name: 'fcboardHealthHelperNotRequired',
      desc: '',
      args: [],
    );
  }

  /// `Available`
  String get fcboardHealthHelperAvailable {
    return Intl.message(
      'Available',
      name: 'fcboardHealthHelperAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Unavailable`
  String get fcboardHealthHelperUnavailable {
    return Intl.message(
      'Unavailable',
      name: 'fcboardHealthHelperUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Helper HTTP is not responding`
  String get fcboardHealthHelperNoResponse {
    return Intl.message(
      'Helper HTTP is not responding',
      name: 'fcboardHealthHelperNoResponse',
      desc: '',
      args: [],
    );
  }

  /// `Checking`
  String get fcboardHealthHelperChecking {
    return Intl.message(
      'Checking',
      name: 'fcboardHealthHelperChecking',
      desc: '',
      args: [],
    );
  }

  /// `Check failed`
  String get fcboardHealthHelperCheckFailed {
    return Intl.message(
      'Check failed',
      name: 'fcboardHealthHelperCheckFailed',
      desc: '',
      args: [],
    );
  }

  /// `Release offline devices`
  String get fcboardReleaseOfflineDevices {
    return Intl.message(
      'Release offline devices',
      name: 'fcboardReleaseOfflineDevices',
      desc: '',
      args: [],
    );
  }

  /// `This will remove offline devices that still occupy your device limit. Your current device will not be affected. Continue?`
  String get fcboardReleaseOfflineDevicesConfirm {
    return Intl.message(
      'This will remove offline devices that still occupy your device limit. Your current device will not be affected. Continue?',
      name: 'fcboardReleaseOfflineDevicesConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Offline, using slot`
  String get fcboardOfflineButActive {
    return Intl.message(
      'Offline, using slot',
      name: 'fcboardOfflineButActive',
      desc: '',
      args: [],
    );
  }

  /// `Reload`
  String get fcboardReloadNodes {
    return Intl.message(
      'Reload',
      name: 'fcboardReloadNodes',
      desc: '',
      args: [],
    );
  }

  /// `Got it`
  String get fcboardGotIt {
    return Intl.message('Got it', name: 'fcboardGotIt', desc: '', args: []);
  }

  /// `QR Login`
  String get fcboardQrLogin {
    return Intl.message('QR Login', name: 'fcboardQrLogin', desc: '', args: []);
  }

  /// `Scan`
  String get fcboardScan {
    return Intl.message('Scan', name: 'fcboardScan', desc: '', args: []);
  }

  /// `Account Login`
  String get fcboardAccountLogin {
    return Intl.message(
      'Account Login',
      name: 'fcboardAccountLogin',
      desc: '',
      args: [],
    );
  }

  /// `Scan and confirm with a phone already signed in to FastCat`
  String get fcboardQrLoginDescription {
    return Intl.message(
      'Scan and confirm with a phone already signed in to FastCat',
      name: 'fcboardQrLoginDescription',
      desc: '',
      args: [],
    );
  }

  /// `Generating QR code…`
  String get fcboardQrGenerating {
    return Intl.message(
      'Generating QR code…',
      name: 'fcboardQrGenerating',
      desc: '',
      args: [],
    );
  }

  /// `QR code unavailable`
  String get fcboardQrUnavailable {
    return Intl.message(
      'QR code unavailable',
      name: 'fcboardQrUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `QR code expired`
  String get fcboardQrExpired {
    return Intl.message(
      'QR code expired',
      name: 'fcboardQrExpired',
      desc: '',
      args: [],
    );
  }

  /// `Refresh QR code`
  String get fcboardQrRefresh {
    return Intl.message(
      'Refresh QR code',
      name: 'fcboardQrRefresh',
      desc: '',
      args: [],
    );
  }

  /// `Could not refresh the QR code. Try again later.`
  String get fcboardQrRefreshFailed {
    return Intl.message(
      'Could not refresh the QR code. Try again later.',
      name: 'fcboardQrRefreshFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not load the QR code`
  String get fcboardQrLoadFailed {
    return Intl.message(
      'Could not load the QR code',
      name: 'fcboardQrLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Login failed. Refresh the QR code.`
  String get fcboardQrLoginFailed {
    return Intl.message(
      'Login failed. Refresh the QR code.',
      name: 'fcboardQrLoginFailed',
      desc: '',
      args: [],
    );
  }

  /// `Expires in {time}`
  String fcboardQrExpiresIn(String time) {
    return Intl.message(
      'Expires in $time',
      name: 'fcboardQrExpiresIn',
      desc: '',
      args: [time],
    );
  }

  /// `QR code expired. Press Select to refresh it.`
  String get fcboardQrExpiredSemantics {
    return Intl.message(
      'QR code expired. Press Select to refresh it.',
      name: 'fcboardQrExpiredSemantics',
      desc: '',
      args: [],
    );
  }

  /// `Login QR code. Expires in {time}. Press Select to refresh it.`
  String fcboardQrReadySemantics(String time) {
    return Intl.message(
      'Login QR code. Expires in $time. Press Select to refresh it.',
      name: 'fcboardQrReadySemantics',
      desc: '',
      args: [time],
    );
  }

  /// `{count} devices`
  String fcboardDeviceUnit(Object count) {
    return Intl.message(
      '$count devices',
      name: 'fcboardDeviceUnit',
      desc: '',
      args: [count],
    );
  }

  /// `Service is temporarily unavailable, please try again later.`
  String get fcboardLoginErrorNetwork {
    return Intl.message(
      'Service is temporarily unavailable, please try again later.',
      name: 'fcboardLoginErrorNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Configuration load failed, please try again later`
  String get fcboardLoginErrorConfigLoad {
    return Intl.message(
      'Configuration load failed, please try again later',
      name: 'fcboardLoginErrorConfigLoad',
      desc: '',
      args: [],
    );
  }

  /// `Invalid credentials, please check your account and password`
  String get fcboardLoginErrorCredentials {
    return Intl.message(
      'Invalid credentials, please check your account and password',
      name: 'fcboardLoginErrorCredentials',
      desc: '',
      args: [],
    );
  }

  /// `Too many login attempts. Please try again later.`
  String get fcboardLoginErrorLimited {
    return Intl.message(
      'Too many login attempts. Please try again later.',
      name: 'fcboardLoginErrorLimited',
      desc: '',
      args: [],
    );
  }

  /// `Device limit reached. Release an offline device first.`
  String get fcboardLoginErrorDeviceLimit {
    return Intl.message(
      'Device limit reached. Release an offline device first.',
      name: 'fcboardLoginErrorDeviceLimit',
      desc: '',
      args: [],
    );
  }

  /// `Subscription updated`
  String get subscriptionUpdateSuccess {
    return Intl.message(
      'Subscription updated',
      name: 'subscriptionUpdateSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Subscription imported`
  String get subscriptionImportSuccess {
    return Intl.message(
      'Subscription imported',
      name: 'subscriptionImportSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Invite code generated`
  String get inviteCodeGenerated {
    return Intl.message(
      'Invite code generated',
      name: 'inviteCodeGenerated',
      desc: '',
      args: [],
    );
  }

  /// `Maximum number of invites reached`
  String get backendErrorInviteLimitReached {
    return Intl.message(
      'Maximum number of invites reached',
      name: 'backendErrorInviteLimitReached',
      desc: '',
      args: [],
    );
  }

  /// `Subscription update failed`
  String get subscriptionUpdateFailed {
    return Intl.message(
      'Subscription update failed',
      name: 'subscriptionUpdateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Subscription import failed`
  String get subscriptionImportFailed {
    return Intl.message(
      'Subscription import failed',
      name: 'subscriptionImportFailed',
      desc: '',
      args: [],
    );
  }

  /// `Subscription refresh failed, please refresh manually later`
  String get fcboardRefreshFailedHint {
    return Intl.message(
      'Subscription refresh failed, please refresh manually later',
      name: 'fcboardRefreshFailedHint',
      desc: '',
      args: [],
    );
  }

  /// `Customer service page is loading slowly, please wait...`
  String get customerServiceLoadingSlow {
    return Intl.message(
      'Customer service page is loading slowly, please wait...',
      name: 'customerServiceLoadingSlow',
      desc: '',
      args: [],
    );
  }

  /// `Customer service page failed to load, please try again later`
  String get customerServiceLoadFailed {
    return Intl.message(
      'Customer service page failed to load, please try again later',
      name: 'customerServiceLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Clear cache and restart`
  String get clearCacheAndRestart {
    return Intl.message(
      'Clear cache and restart',
      name: 'clearCacheAndRestart',
      desc: '',
      args: [],
    );
  }

  /// `Diagnostics center`
  String get fcboardDiagnosticsCenter {
    return Intl.message(
      'Diagnostics center',
      name: 'fcboardDiagnosticsCenter',
      desc: '',
      args: [],
    );
  }

  /// `Check service status, proxy configuration, and network connectivity`
  String get fcboardDiagnosticsCenterSubtitle {
    return Intl.message(
      'Check service status, proxy configuration, and network connectivity',
      name: 'fcboardDiagnosticsCenterSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Service status`
  String get fcboardDiagnosticServiceStatus {
    return Intl.message(
      'Service status',
      name: 'fcboardDiagnosticServiceStatus',
      desc: '',
      args: [],
    );
  }

  /// `Network connectivity`
  String get fcboardDiagnosticNetworkConnectivity {
    return Intl.message(
      'Network connectivity',
      name: 'fcboardDiagnosticNetworkConnectivity',
      desc: '',
      args: [],
    );
  }

  /// `Business services`
  String get fcboardDiagnosticBusinessServices {
    return Intl.message(
      'Business services',
      name: 'fcboardDiagnosticBusinessServices',
      desc: '',
      args: [],
    );
  }

  /// `Proxy and system`
  String get fcboardDiagnosticProxyAndSystem {
    return Intl.message(
      'Proxy and system',
      name: 'fcboardDiagnosticProxyAndSystem',
      desc: '',
      args: [],
    );
  }

  /// `Network diagnostics`
  String get fcboardNetworkDiagnostics {
    return Intl.message(
      'Network diagnostics',
      name: 'fcboardNetworkDiagnostics',
      desc: '',
      args: [],
    );
  }

  /// `Check VPN status, DNS resolution, and HTTPS reachability`
  String get fcboardNetworkDiagnosticsSubtitle {
    return Intl.message(
      'Check VPN status, DNS resolution, and HTTPS reachability',
      name: 'fcboardNetworkDiagnosticsSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Test domain`
  String get fcboardNetworkDiagnosticsTestDomain {
    return Intl.message(
      'Test domain',
      name: 'fcboardNetworkDiagnosticsTestDomain',
      desc: '',
      args: [],
    );
  }

  /// `Start diagnostics`
  String get fcboardNetworkDiagnosticsStart {
    return Intl.message(
      'Start diagnostics',
      name: 'fcboardNetworkDiagnosticsStart',
      desc: '',
      args: [],
    );
  }

  /// `Diagnosing...`
  String get fcboardNetworkDiagnosticsRunning {
    return Intl.message(
      'Diagnosing...',
      name: 'fcboardNetworkDiagnosticsRunning',
      desc: '',
      args: [],
    );
  }

  /// `Copy report`
  String get fcboardNetworkDiagnosticsCopyReport {
    return Intl.message(
      'Copy report',
      name: 'fcboardNetworkDiagnosticsCopyReport',
      desc: '',
      args: [],
    );
  }

  /// `Connect the VPN before running network diagnostics.`
  String get fcboardNetworkDiagnosticsConnectFirst {
    return Intl.message(
      'Connect the VPN before running network diagnostics.',
      name: 'fcboardNetworkDiagnosticsConnectFirst',
      desc: '',
      args: [],
    );
  }

  /// `The VPN disconnected. Network diagnostics stopped and the current results were cleared.`
  String get fcboardNetworkDiagnosticsDisconnectedInvalidated {
    return Intl.message(
      'The VPN disconnected. Network diagnostics stopped and the current results were cleared.',
      name: 'fcboardNetworkDiagnosticsDisconnectedInvalidated',
      desc: '',
      args: [],
    );
  }

  /// `Xiaomi 204`
  String get fcboardNetworkDiagnosticsTargetXiaomi204 {
    return Intl.message(
      'Xiaomi 204',
      name: 'fcboardNetworkDiagnosticsTargetXiaomi204',
      desc: '',
      args: [],
    );
  }

  /// `vivo 204`
  String get fcboardNetworkDiagnosticsTargetVivo204 {
    return Intl.message(
      'vivo 204',
      name: 'fcboardNetworkDiagnosticsTargetVivo204',
      desc: '',
      args: [],
    );
  }

  /// `Huawei 204`
  String get fcboardNetworkDiagnosticsTargetHuawei204 {
    return Intl.message(
      'Huawei 204',
      name: 'fcboardNetworkDiagnosticsTargetHuawei204',
      desc: '',
      args: [],
    );
  }

  /// `Baidu`
  String get fcboardNetworkDiagnosticsTargetBaidu {
    return Intl.message(
      'Baidu',
      name: 'fcboardNetworkDiagnosticsTargetBaidu',
      desc: '',
      args: [],
    );
  }

  /// `VPN status`
  String get fcboardNetworkDiagnosticsVpnStatus {
    return Intl.message(
      'VPN status',
      name: 'fcboardNetworkDiagnosticsVpnStatus',
      desc: '',
      args: [],
    );
  }

  /// `Connected`
  String get fcboardNetworkDiagnosticsConnected {
    return Intl.message(
      'Connected',
      name: 'fcboardNetworkDiagnosticsConnected',
      desc: '',
      args: [],
    );
  }

  /// `Disconnected`
  String get fcboardNetworkDiagnosticsDisconnected {
    return Intl.message(
      'Disconnected',
      name: 'fcboardNetworkDiagnosticsDisconnected',
      desc: '',
      args: [],
    );
  }

  /// `Running time`
  String get fcboardNetworkDiagnosticsRunningTime {
    return Intl.message(
      'Running time',
      name: 'fcboardNetworkDiagnosticsRunningTime',
      desc: '',
      args: [],
    );
  }

  /// `DNS resolution`
  String get fcboardNetworkDiagnosticsDns {
    return Intl.message(
      'DNS resolution',
      name: 'fcboardNetworkDiagnosticsDns',
      desc: '',
      args: [],
    );
  }

  /// `HTTPS reachability`
  String get fcboardNetworkDiagnosticsHttps {
    return Intl.message(
      'HTTPS reachability',
      name: 'fcboardNetworkDiagnosticsHttps',
      desc: '',
      args: [],
    );
  }

  /// `Empty result`
  String get fcboardNetworkDiagnosticsEmptyResult {
    return Intl.message(
      'Empty result',
      name: 'fcboardNetworkDiagnosticsEmptyResult',
      desc: '',
      args: [],
    );
  }

  /// `Possible DNS pollution: private or reserved address`
  String get fcboardNetworkDiagnosticsSuspiciousAddress {
    return Intl.message(
      'Possible DNS pollution: private or reserved address',
      name: 'fcboardNetworkDiagnosticsSuspiciousAddress',
      desc: '',
      args: [],
    );
  }

  /// `Timed out`
  String get fcboardNetworkDiagnosticsTimeout {
    return Intl.message(
      'Timed out',
      name: 'fcboardNetworkDiagnosticsTimeout',
      desc: '',
      args: [],
    );
  }

  /// `FastCat network diagnostics report`
  String get fcboardNetworkDiagnosticsReportTitle {
    return Intl.message(
      'FastCat network diagnostics report',
      name: 'fcboardNetworkDiagnosticsReportTitle',
      desc: '',
      args: [],
    );
  }

  /// `Time`
  String get fcboardNetworkDiagnosticsTime {
    return Intl.message(
      'Time',
      name: 'fcboardNetworkDiagnosticsTime',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get fcboardNetworkDiagnosticsDomain {
    return Intl.message(
      'Domain',
      name: 'fcboardNetworkDiagnosticsDomain',
      desc: '',
      args: [],
    );
  }

  /// `Diagnostics report copied`
  String get fcboardNetworkDiagnosticsCopied {
    return Intl.message(
      'Diagnostics report copied',
      name: 'fcboardNetworkDiagnosticsCopied',
      desc: '',
      args: [],
    );
  }

  /// `DNS checks use the system resolver. Node diagnostics then check the actual endpoint DNS, TCP or UDP transport, proxy handshake, and HTTP reachability.`
  String get fcboardNetworkDiagnosticsDescription {
    return Intl.message(
      'DNS checks use the system resolver. Node diagnostics then check the actual endpoint DNS, TCP or UDP transport, proxy handshake, and HTTP reachability.',
      name: 'fcboardNetworkDiagnosticsDescription',
      desc: '',
      args: [],
    );
  }

  /// `Expected fake-IP result`
  String get fcboardNetworkDiagnosticsExpectedFakeIp {
    return Intl.message(
      'Expected fake-IP result',
      name: 'fcboardNetworkDiagnosticsExpectedFakeIp',
      desc: '',
      args: [],
    );
  }

  /// `Via current node`
  String get fcboardNetworkDiagnosticsViaNode {
    return Intl.message(
      'Via current node',
      name: 'fcboardNetworkDiagnosticsViaNode',
      desc: '',
      args: [],
    );
  }

  /// `Not available`
  String get fcboardNetworkDiagnosticsUnavailable {
    return Intl.message(
      'Not available',
      name: 'fcboardNetworkDiagnosticsUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Reachable`
  String get fcboardNetworkDiagnosticsReachable {
    return Intl.message(
      'Reachable',
      name: 'fcboardNetworkDiagnosticsReachable',
      desc: '',
      args: [],
    );
  }

  /// `Unreachable`
  String get fcboardNetworkDiagnosticsUnreachable {
    return Intl.message(
      'Unreachable',
      name: 'fcboardNetworkDiagnosticsUnreachable',
      desc: '',
      args: [],
    );
  }

  /// `Current node`
  String get fcboardNetworkDiagnosticsNode {
    return Intl.message(
      'Current node',
      name: 'fcboardNetworkDiagnosticsNode',
      desc: '',
      args: [],
    );
  }

  /// `Diagnostic conclusion`
  String get fcboardNetworkDiagnosticsConclusion {
    return Intl.message(
      'Diagnostic conclusion',
      name: 'fcboardNetworkDiagnosticsConclusion',
      desc: '',
      args: [],
    );
  }

  /// `Device IPv4 / IPv6 (system routing)`
  String get fcboardNetworkDiagnosticsIpConnectivity {
    return Intl.message(
      'Device IPv4 / IPv6 (system routing)',
      name: 'fcboardNetworkDiagnosticsIpConnectivity',
      desc: '',
      args: [],
    );
  }

  /// `Device HTTPS (independent of core test API)`
  String get fcboardNetworkDiagnosticsDirectHttps {
    return Intl.message(
      'Device HTTPS (independent of core test API)',
      name: 'fcboardNetworkDiagnosticsDirectHttps',
      desc: '',
      args: [],
    );
  }

  /// `Device HTTP 204`
  String get fcboardNetworkDiagnosticsDeviceHttp {
    return Intl.message(
      'Device HTTP 204',
      name: 'fcboardNetworkDiagnosticsDeviceHttp',
      desc: '',
      args: [],
    );
  }

  /// `Prerequisite unavailable; this check was not performed`
  String get fcboardNetworkDiagnosticsSkippedPrerequisite {
    return Intl.message(
      'Prerequisite unavailable; this check was not performed',
      name: 'fcboardNetworkDiagnosticsSkippedPrerequisite',
      desc: '',
      args: [],
    );
  }

  /// `The proxy configuration has not been applied, or the selected node is missing from the core. Reload the subscription or configuration first; this does not indicate a local network or node DNS failure.`
  String get fcboardNetworkDiagnosticsConclusionConfiguration {
    return Intl.message(
      'The proxy configuration has not been applied, or the selected node is missing from the core. Reload the subscription or configuration first; this does not indicate a local network or node DNS failure.',
      name: 'fcboardNetworkDiagnosticsConclusionConfiguration',
      desc: '',
      args: [],
    );
  }

  /// `No usable core diagnostic result was obtained. Check the core and configuration, then retry; this alone does not indicate a local network failure.`
  String get fcboardNetworkDiagnosticsConclusionCoreUnavailable {
    return Intl.message(
      'No usable core diagnostic result was obtained. Check the core and configuration, then retry; this alone does not indicate a local network failure.',
      name: 'fcboardNetworkDiagnosticsConclusionCoreUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Both the device baseline and node checks failed, but VPN/TUN may affect system routing. The results cannot distinguish a local network issue from a proxy issue. Check the core, configuration, and TUN state first.`
  String get fcboardNetworkDiagnosticsConclusionRouteUncertain {
    return Intl.message(
      'Both the device baseline and node checks failed, but VPN/TUN may affect system routing. The results cannot distinguish a local network issue from a proxy issue. Check the core, configuration, and TUN state first.',
      name: 'fcboardNetworkDiagnosticsConclusionRouteUncertain',
      desc: '',
      args: [],
    );
  }

  /// `Node proxy HTTPS (international reference)`
  String get fcboardNetworkDiagnosticsProxyHttps {
    return Intl.message(
      'Node proxy HTTPS (international reference)',
      name: 'fcboardNetworkDiagnosticsProxyHttps',
      desc: '',
      args: [],
    );
  }

  /// `DNS results are abnormal. Check DNS settings or the current network.`
  String get fcboardNetworkDiagnosticsConclusionDns {
    return Intl.message(
      'DNS results are abnormal. Check DNS settings or the current network.',
      name: 'fcboardNetworkDiagnosticsConclusionDns',
      desc: '',
      args: [],
    );
  }

  /// `The local network appears abnormal or unreachable.`
  String get fcboardNetworkDiagnosticsConclusionNetwork {
    return Intl.message(
      'The local network appears abnormal or unreachable.',
      name: 'fcboardNetworkDiagnosticsConclusionNetwork',
      desc: '',
      args: [],
    );
  }

  /// `VPN is connected, but the current node could not be identified.`
  String get fcboardNetworkDiagnosticsConclusionNodeUnknown {
    return Intl.message(
      'VPN is connected, but the current node could not be identified.',
      name: 'fcboardNetworkDiagnosticsConclusionNodeUnknown',
      desc: '',
      args: [],
    );
  }

  /// `The proxy node or proxy route is unavailable.`
  String get fcboardNetworkDiagnosticsConclusionProxy {
    return Intl.message(
      'The proxy node or proxy route is unavailable.',
      name: 'fcboardNetworkDiagnosticsConclusionProxy',
      desc: '',
      args: [],
    );
  }

  /// `The proxy route is working normally. Some direct targets are restricted on the current network, which does not affect proxy use.`
  String get fcboardNetworkDiagnosticsConclusionProxyWorking {
    return Intl.message(
      'The proxy route is working normally. Some direct targets are restricted on the current network, which does not affect proxy use.',
      name: 'fcboardNetworkDiagnosticsConclusionProxyWorking',
      desc: '',
      args: [],
    );
  }

  /// `DNS and network routes are working normally.`
  String get fcboardNetworkDiagnosticsConclusionHealthy {
    return Intl.message(
      'DNS and network routes are working normally.',
      name: 'fcboardNetworkDiagnosticsConclusionHealthy',
      desc: '',
      args: [],
    );
  }

  /// `This device has no usable network connection. The proxy core is running, but the local network or internet is unreachable. Check Wi-Fi, Ethernet, or system network settings.`
  String get fcboardNetworkDiagnosticsConclusionNoNetwork {
    return Intl.message(
      'This device has no usable network connection. The proxy core is running, but the local network or internet is unreachable. Check Wi-Fi, Ethernet, or system network settings.',
      name: 'fcboardNetworkDiagnosticsConclusionNoNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Network type`
  String get fcboardNetworkDiagnosticsNetworkType {
    return Intl.message(
      'Network type',
      name: 'fcboardNetworkDiagnosticsNetworkType',
      desc: '',
      args: [],
    );
  }

  /// `Mobile network`
  String get fcboardNetworkDiagnosticsNetworkMobile {
    return Intl.message(
      'Mobile network',
      name: 'fcboardNetworkDiagnosticsNetworkMobile',
      desc: '',
      args: [],
    );
  }

  /// `Ethernet`
  String get fcboardNetworkDiagnosticsNetworkEthernet {
    return Intl.message(
      'Ethernet',
      name: 'fcboardNetworkDiagnosticsNetworkEthernet',
      desc: '',
      args: [],
    );
  }

  /// `Other network`
  String get fcboardNetworkDiagnosticsNetworkOther {
    return Intl.message(
      'Other network',
      name: 'fcboardNetworkDiagnosticsNetworkOther',
      desc: '',
      args: [],
    );
  }

  /// `No network`
  String get fcboardNetworkDiagnosticsNetworkNone {
    return Intl.message(
      'No network',
      name: 'fcboardNetworkDiagnosticsNetworkNone',
      desc: '',
      args: [],
    );
  }

  /// `Node connection layers`
  String get fcboardNetworkDiagnosticsNodeLayers {
    return Intl.message(
      'Node connection layers',
      name: 'fcboardNetworkDiagnosticsNodeLayers',
      desc: '',
      args: [],
    );
  }

  /// `Node endpoint`
  String get fcboardNetworkDiagnosticsNodeEndpoint {
    return Intl.message(
      'Node endpoint',
      name: 'fcboardNetworkDiagnosticsNodeEndpoint',
      desc: '',
      args: [],
    );
  }

  /// `Node DNS`
  String get fcboardNetworkDiagnosticsNodeDns {
    return Intl.message(
      'Node DNS',
      name: 'fcboardNetworkDiagnosticsNodeDns',
      desc: '',
      args: [],
    );
  }

  /// `TCP port`
  String get fcboardNetworkDiagnosticsNodeTcp {
    return Intl.message(
      'TCP port',
      name: 'fcboardNetworkDiagnosticsNodeTcp',
      desc: '',
      args: [],
    );
  }

  /// `TLS handshake`
  String get fcboardNetworkDiagnosticsNodeTls {
    return Intl.message(
      'TLS handshake',
      name: 'fcboardNetworkDiagnosticsNodeTls',
      desc: '',
      args: [],
    );
  }

  /// `TLS / proxy handshake / HTTP`
  String get fcboardNetworkDiagnosticsNodeHandshake {
    return Intl.message(
      'TLS / proxy handshake / HTTP',
      name: 'fcboardNetworkDiagnosticsNodeHandshake',
      desc: '',
      args: [],
    );
  }

  /// `Node domain resolved successfully`
  String get fcboardNetworkDiagnosticsNodeDnsSuccess {
    return Intl.message(
      'Node domain resolved successfully',
      name: 'fcboardNetworkDiagnosticsNodeDnsSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Node domain resolution failed`
  String get fcboardNetworkDiagnosticsNodeDnsFailed {
    return Intl.message(
      'Node domain resolution failed',
      name: 'fcboardNetworkDiagnosticsNodeDnsFailed',
      desc: '',
      args: [],
    );
  }

  /// `TCP connection succeeded`
  String get fcboardNetworkDiagnosticsTcpSuccess {
    return Intl.message(
      'TCP connection succeeded',
      name: 'fcboardNetworkDiagnosticsTcpSuccess',
      desc: '',
      args: [],
    );
  }

  /// `TCP connection timed out; the endpoint may be unreachable or restricted by this network`
  String get fcboardNetworkDiagnosticsTcpTimeout {
    return Intl.message(
      'TCP connection timed out; the endpoint may be unreachable or restricted by this network',
      name: 'fcboardNetworkDiagnosticsTcpTimeout',
      desc: '',
      args: [],
    );
  }

  /// `TCP connection was refused; the server port may not be listening`
  String get fcboardNetworkDiagnosticsTcpRefused {
    return Intl.message(
      'TCP connection was refused; the server port may not be listening',
      name: 'fcboardNetworkDiagnosticsTcpRefused',
      desc: '',
      args: [],
    );
  }

  /// `No route to the node endpoint`
  String get fcboardNetworkDiagnosticsTcpUnreachable {
    return Intl.message(
      'No route to the node endpoint',
      name: 'fcboardNetworkDiagnosticsTcpUnreachable',
      desc: '',
      args: [],
    );
  }

  /// `UDP-based node; TCP port check is not applicable`
  String get fcboardNetworkDiagnosticsTcpSkippedUdp {
    return Intl.message(
      'UDP-based node; TCP port check is not applicable',
      name: 'fcboardNetworkDiagnosticsTcpSkippedUdp',
      desc: '',
      args: [],
    );
  }

  /// `TCP succeeded, but the TLS handshake failed`
  String get fcboardNetworkDiagnosticsTlsFailed {
    return Intl.message(
      'TCP succeeded, but the TLS handshake failed',
      name: 'fcboardNetworkDiagnosticsTlsFailed',
      desc: '',
      args: [],
    );
  }

  /// `The node endpoint is reachable, but the proxy protocol handshake failed`
  String get fcboardNetworkDiagnosticsProtocolFailed {
    return Intl.message(
      'The node endpoint is reachable, but the proxy protocol handshake failed',
      name: 'fcboardNetworkDiagnosticsProtocolFailed',
      desc: '',
      args: [],
    );
  }

  /// `The UDP node test timed out; UDP may be unavailable or restricted on this network`
  String get fcboardNetworkDiagnosticsUdpFailed {
    return Intl.message(
      'The UDP node test timed out; UDP may be unavailable or restricted on this network',
      name: 'fcboardNetworkDiagnosticsUdpFailed',
      desc: '',
      args: [],
    );
  }

  /// `The proxy connected, but the HTTP test failed`
  String get fcboardNetworkDiagnosticsHttpFailed {
    return Intl.message(
      'The proxy connected, but the HTTP test failed',
      name: 'fcboardNetworkDiagnosticsHttpFailed',
      desc: '',
      args: [],
    );
  }

  /// `Node handshake and HTTP test succeeded`
  String get fcboardNetworkDiagnosticsNodeHttpSuccess {
    return Intl.message(
      'Node handshake and HTTP test succeeded',
      name: 'fcboardNetworkDiagnosticsNodeHttpSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Node endpoint information is unavailable`
  String get fcboardNetworkDiagnosticsEndpointUnavailable {
    return Intl.message(
      'Node endpoint information is unavailable',
      name: 'fcboardNetworkDiagnosticsEndpointUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `No usable layered core diagnostic result was obtained. Unperformed checks are skipped; device HTTPS results are shown separately.`
  String get fcboardNetworkDiagnosticsCoreUnavailable {
    return Intl.message(
      'No usable layered core diagnostic result was obtained. Unperformed checks are skipped; device HTTPS results are shown separately.',
      name: 'fcboardNetworkDiagnosticsCoreUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `VPN is not connected. Node DNS, port, TLS, and proxy-route diagnostics were skipped.`
  String get fcboardNetworkDiagnosticsVpnRequired {
    return Intl.message(
      'VPN is not connected. Node DNS, port, TLS, and proxy-route diagnostics were skipped.',
      name: 'fcboardNetworkDiagnosticsVpnRequired',
      desc: '',
      args: [],
    );
  }

  /// `VPN is not connected. The basic network is working normally; connect VPN to diagnose the node route.`
  String get fcboardNetworkDiagnosticsConclusionDisconnectedHealthy {
    return Intl.message(
      'VPN is not connected. The basic network is working normally; connect VPN to diagnose the node route.',
      name: 'fcboardNetworkDiagnosticsConclusionDisconnectedHealthy',
      desc: '',
      args: [],
    );
  }

  /// `VPN is not connected, and the basic network DNS result is abnormal. Fix the local network or DNS before diagnosing the node route.`
  String get fcboardNetworkDiagnosticsConclusionDisconnectedDns {
    return Intl.message(
      'VPN is not connected, and the basic network DNS result is abnormal. Fix the local network or DNS before diagnosing the node route.',
      name: 'fcboardNetworkDiagnosticsConclusionDisconnectedDns',
      desc: '',
      args: [],
    );
  }

  /// `VPN is not connected, and the basic network appears abnormal or unreachable.`
  String get fcboardNetworkDiagnosticsConclusionDisconnectedNetwork {
    return Intl.message(
      'VPN is not connected, and the basic network appears abnormal or unreachable.',
      name: 'fcboardNetworkDiagnosticsConclusionDisconnectedNetwork',
      desc: '',
      args: [],
    );
  }

  /// `The selected node domain could not be resolved on the current network.`
  String get fcboardNetworkDiagnosticsConclusionNodeDns {
    return Intl.message(
      'The selected node domain could not be resolved on the current network.',
      name: 'fcboardNetworkDiagnosticsConclusionNodeDns',
      desc: '',
      args: [],
    );
  }

  /// `The device HTTPS baseline is reachable, but the selected node TCP endpoint timed out. The endpoint may be unreachable or restricted by the current network.`
  String get fcboardNetworkDiagnosticsConclusionTcp {
    return Intl.message(
      'The device HTTPS baseline is reachable, but the selected node TCP endpoint timed out. The endpoint may be unreachable or restricted by the current network.',
      name: 'fcboardNetworkDiagnosticsConclusionTcp',
      desc: '',
      args: [],
    );
  }

  /// `The selected node endpoint refused the TCP connection. Check the server process and listening port.`
  String get fcboardNetworkDiagnosticsConclusionTcpRefused {
    return Intl.message(
      'The selected node endpoint refused the TCP connection. Check the server process and listening port.',
      name: 'fcboardNetworkDiagnosticsConclusionTcpRefused',
      desc: '',
      args: [],
    );
  }

  /// `TCP connectivity succeeded, but the node TLS handshake failed. Check SNI, certificates, or network TLS filtering.`
  String get fcboardNetworkDiagnosticsConclusionTls {
    return Intl.message(
      'TCP connectivity succeeded, but the node TLS handshake failed. Check SNI, certificates, or network TLS filtering.',
      name: 'fcboardNetworkDiagnosticsConclusionTls',
      desc: '',
      args: [],
    );
  }

  /// `The node endpoint is reachable, but the proxy protocol handshake failed. Check transport and authentication parameters.`
  String get fcboardNetworkDiagnosticsConclusionProtocol {
    return Intl.message(
      'The node endpoint is reachable, but the proxy protocol handshake failed. Check transport and authentication parameters.',
      name: 'fcboardNetworkDiagnosticsConclusionProtocol',
      desc: '',
      args: [],
    );
  }

  /// `The UDP-based node timed out while the device HTTPS baseline is reachable. UDP may be unavailable or restricted on the current network.`
  String get fcboardNetworkDiagnosticsConclusionUdp {
    return Intl.message(
      'The UDP-based node timed out while the device HTTPS baseline is reachable. UDP may be unavailable or restricted on the current network.',
      name: 'fcboardNetworkDiagnosticsConclusionUdp',
      desc: '',
      args: [],
    );
  }

  /// `FastCat diagnostic report`
  String get fcboardDiagnosticSummaryTitle {
    return Intl.message(
      'FastCat diagnostic report',
      name: 'fcboardDiagnosticSummaryTitle',
      desc: '',
      args: [],
    );
  }

  /// `Overall status`
  String get fcboardDiagnosticOverall {
    return Intl.message(
      'Overall status',
      name: 'fcboardDiagnosticOverall',
      desc: '',
      args: [],
    );
  }

  /// `Healthy`
  String get fcboardDiagnosticOverallHealthy {
    return Intl.message(
      'Healthy',
      name: 'fcboardDiagnosticOverallHealthy',
      desc: '',
      args: [],
    );
  }

  /// `Services and system proxy are healthy; network connectivity has not been verified`
  String get fcboardDiagnosticOverallServiceHealthy {
    return Intl.message(
      'Services and system proxy are healthy; network connectivity has not been verified',
      name: 'fcboardDiagnosticOverallServiceHealthy',
      desc: '',
      args: [],
    );
  }

  /// `Generally healthy, with items requiring attention`
  String get fcboardDiagnosticOverallAttention {
    return Intl.message(
      'Generally healthy, with items requiring attention',
      name: 'fcboardDiagnosticOverallAttention',
      desc: '',
      args: [],
    );
  }

  /// `Issues detected`
  String get fcboardDiagnosticOverallAbnormal {
    return Intl.message(
      'Issues detected',
      name: 'fcboardDiagnosticOverallAbnormal',
      desc: '',
      args: [],
    );
  }

  /// `Problems`
  String get fcboardDiagnosticProblems {
    return Intl.message(
      'Problems',
      name: 'fcboardDiagnosticProblems',
      desc: '',
      args: [],
    );
  }

  /// `Items requiring attention`
  String get fcboardDiagnosticNotices {
    return Intl.message(
      'Items requiring attention',
      name: 'fcboardDiagnosticNotices',
      desc: '',
      args: [],
    );
  }

  /// `Healthy items`
  String get fcboardDiagnosticHealthyItems {
    return Intl.message(
      'Healthy items',
      name: 'fcboardDiagnosticHealthyItems',
      desc: '',
      args: [],
    );
  }

  /// `Suggestion`
  String get fcboardDiagnosticSuggestion {
    return Intl.message(
      'Suggestion',
      name: 'fcboardDiagnosticSuggestion',
      desc: '',
      args: [],
    );
  }

  /// `Proxy core is not running`
  String get fcboardDiagnosticIssueCore {
    return Intl.message(
      'Proxy core is not running',
      name: 'fcboardDiagnosticIssueCore',
      desc: '',
      args: [],
    );
  }

  /// `No available business gateway`
  String get fcboardDiagnosticIssueGateway {
    return Intl.message(
      'No available business gateway',
      name: 'fcboardDiagnosticIssueGateway',
      desc: '',
      args: [],
    );
  }

  /// `No available proxy nodes`
  String get fcboardDiagnosticIssueNodes {
    return Intl.message(
      'No available proxy nodes',
      name: 'fcboardDiagnosticIssueNodes',
      desc: '',
      args: [],
    );
  }

  /// `System proxy is enabled but not running`
  String get fcboardDiagnosticIssueProxy {
    return Intl.message(
      'System proxy is enabled but not running',
      name: 'fcboardDiagnosticIssueProxy',
      desc: '',
      args: [],
    );
  }

  /// `TUN is configured but is not currently active; traffic is using another proxy mode`
  String get fcboardDiagnosticNoticeTun {
    return Intl.message(
      'TUN is configured but is not currently active; traffic is using another proxy mode',
      name: 'fcboardDiagnosticNoticeTun',
      desc: '',
      args: [],
    );
  }

  /// `Unverified backup gateways`
  String get fcboardDiagnosticNoticeGateways {
    return Intl.message(
      'Unverified backup gateways',
      name: 'fcboardDiagnosticNoticeGateways',
      desc: '',
      args: [],
    );
  }

  /// `Proxy core is running`
  String get fcboardDiagnosticHealthyCore {
    return Intl.message(
      'Proxy core is running',
      name: 'fcboardDiagnosticHealthyCore',
      desc: '',
      args: [],
    );
  }

  /// `Current business gateway is available`
  String get fcboardDiagnosticHealthyGateway {
    return Intl.message(
      'Current business gateway is available',
      name: 'fcboardDiagnosticHealthyGateway',
      desc: '',
      args: [],
    );
  }

  /// `Available proxy nodes`
  String get fcboardDiagnosticHealthyNodes {
    return Intl.message(
      'Available proxy nodes',
      name: 'fcboardDiagnosticHealthyNodes',
      desc: '',
      args: [],
    );
  }

  /// `System proxy is running on port`
  String get fcboardDiagnosticHealthyProxy {
    return Intl.message(
      'System proxy is running on port',
      name: 'fcboardDiagnosticHealthyProxy',
      desc: '',
      args: [],
    );
  }

  /// `Account and subscription are available`
  String get fcboardDiagnosticHealthyAccount {
    return Intl.message(
      'Account and subscription are available',
      name: 'fcboardDiagnosticHealthyAccount',
      desc: '',
      args: [],
    );
  }

  /// `Device heartbeat succeeded`
  String get fcboardDiagnosticHealthyHeartbeat {
    return Intl.message(
      'Device heartbeat succeeded',
      name: 'fcboardDiagnosticHealthyHeartbeat',
      desc: '',
      args: [],
    );
  }

  /// `Refresh status or use one-click repair, then rerun network diagnostics and copy the report.`
  String get fcboardDiagnosticSuggestionRepair {
    return Intl.message(
      'Refresh status or use one-click repair, then rerun network diagnostics and copy the report.',
      name: 'fcboardDiagnosticSuggestionRepair',
      desc: '',
      args: [],
    );
  }

  /// `The connection is usable. Enable TUN only if some apps cannot use the system proxy.`
  String get fcboardDiagnosticSuggestionTun {
    return Intl.message(
      'The connection is usable. Enable TUN only if some apps cannot use the system proxy.',
      name: 'fcboardDiagnosticSuggestionTun',
      desc: '',
      args: [],
    );
  }

  /// `The current connection is working normally; no action is required.`
  String get fcboardDiagnosticSuggestionNone {
    return Intl.message(
      'The current connection is working normally; no action is required.',
      name: 'fcboardDiagnosticSuggestionNone',
      desc: '',
      args: [],
    );
  }

  /// `Services and system proxy settings are healthy. Run network diagnostics to verify the node endpoint, TLS, and proxy route.`
  String get fcboardDiagnosticSuggestionRunNetwork {
    return Intl.message(
      'Services and system proxy settings are healthy. Run network diagnostics to verify the node endpoint, TLS, and proxy route.',
      name: 'fcboardDiagnosticSuggestionRunNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Check Wi-Fi, Ethernet, or system network settings first, then rerun diagnostics after connectivity is restored.`
  String get fcboardDiagnosticSuggestionNetwork {
    return Intl.message(
      'Check Wi-Fi, Ethernet, or system network settings first, then rerun diagnostics after connectivity is restored.',
      name: 'fcboardDiagnosticSuggestionNetwork',
      desc: '',
      args: [],
    );
  }

  /// `The local network is available, but the current node route is unhealthy. Switch nodes and rerun diagnostics.`
  String get fcboardDiagnosticSuggestionNode {
    return Intl.message(
      'The local network is available, but the current node route is unhealthy. Switch nodes and rerun diagnostics.',
      name: 'fcboardDiagnosticSuggestionNode',
      desc: '',
      args: [],
    );
  }

  /// `Latest network connectivity check`
  String get fcboardDiagnosticLatestNetwork {
    return Intl.message(
      'Latest network connectivity check',
      name: 'fcboardDiagnosticLatestNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Network connectivity diagnostics have not been run`
  String get fcboardDiagnosticNetworkNotRun {
    return Intl.message(
      'Network connectivity diagnostics have not been run',
      name: 'fcboardDiagnosticNetworkNotRun',
      desc: '',
      args: [],
    );
  }

  /// `Checked at`
  String get fcboardDiagnosticNetworkSnapshotTime {
    return Intl.message(
      'Checked at',
      name: 'fcboardDiagnosticNetworkSnapshotTime',
      desc: '',
      args: [],
    );
  }

  /// `Platform`
  String get fcboardDiagnosticPlatform {
    return Intl.message(
      'Platform',
      name: 'fcboardDiagnosticPlatform',
      desc: '',
      args: [],
    );
  }

  /// `Expected address`
  String get fcboardProxyExpectedAddress {
    return Intl.message(
      'Expected address',
      name: 'fcboardProxyExpectedAddress',
      desc: '',
      args: [],
    );
  }

  /// `System address`
  String get fcboardProxyActualAddress {
    return Intl.message(
      'System address',
      name: 'fcboardProxyActualAddress',
      desc: '',
      args: [],
    );
  }

  /// `Local port`
  String get fcboardProxyLocalPort {
    return Intl.message(
      'Local port',
      name: 'fcboardProxyLocalPort',
      desc: '',
      args: [],
    );
  }

  /// `Listening`
  String get fcboardProxyListening {
    return Intl.message(
      'Listening',
      name: 'fcboardProxyListening',
      desc: '',
      args: [],
    );
  }

  /// `Not listening`
  String get fcboardProxyNotListening {
    return Intl.message(
      'Not listening',
      name: 'fcboardProxyNotListening',
      desc: '',
      args: [],
    );
  }

  /// `Client setting`
  String get fcboardProxyClientSetting {
    return Intl.message(
      'Client setting',
      name: 'fcboardProxyClientSetting',
      desc: '',
      args: [],
    );
  }

  /// `System source`
  String get fcboardProxyStatusSource {
    return Intl.message(
      'System source',
      name: 'fcboardProxyStatusSource',
      desc: '',
      args: [],
    );
  }

  /// `TUN is active; system proxy is not required`
  String get fcboardProxyStatusTunActive {
    return Intl.message(
      'TUN is active; system proxy is not required',
      name: 'fcboardProxyStatusTunActive',
      desc: '',
      args: [],
    );
  }

  /// `The core is stopped, but a stale system proxy is still enabled`
  String get fcboardProxyStatusStale {
    return Intl.message(
      'The core is stopped, but a stale system proxy is still enabled',
      name: 'fcboardProxyStatusStale',
      desc: '',
      args: [],
    );
  }

  /// `The local proxy port is not listening`
  String get fcboardProxyStatusPortUnavailable {
    return Intl.message(
      'The local proxy port is not listening',
      name: 'fcboardProxyStatusPortUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Unable to read the system proxy status`
  String get fcboardProxyStatusReadFailed {
    return Intl.message(
      'Unable to read the system proxy status',
      name: 'fcboardProxyStatusReadFailed',
      desc: '',
      args: [],
    );
  }

  /// `The device system proxy is not enabled`
  String get fcboardProxyStatusSystemDisabled {
    return Intl.message(
      'The device system proxy is not enabled',
      name: 'fcboardProxyStatusSystemDisabled',
      desc: '',
      args: [],
    );
  }

  /// `The client system proxy setting is not enabled`
  String get fcboardProxyStatusClientDisabled {
    return Intl.message(
      'The client system proxy setting is not enabled',
      name: 'fcboardProxyStatusClientDisabled',
      desc: '',
      args: [],
    );
  }

  /// `The system proxy IP or port does not match the client`
  String get fcboardProxyStatusMismatch {
    return Intl.message(
      'The system proxy IP or port does not match the client',
      name: 'fcboardProxyStatusMismatch',
      desc: '',
      args: [],
    );
  }

  /// `The proxy core is not running and its stale system proxy has been stopped. Connect first, then run one-click repair.`
  String get fcboardProxyRepairCoreNotRunning {
    return Intl.message(
      'The proxy core is not running and its stale system proxy has been stopped. Connect first, then run one-click repair.',
      name: 'fcboardProxyRepairCoreNotRunning',
      desc: '',
      args: [],
    );
  }

  /// `The local proxy port is not listening. Its stale system proxy has been stopped; reconnect to continue.`
  String get fcboardProxyRepairPortUnavailable {
    return Intl.message(
      'The local proxy port is not listening. Its stale system proxy has been stopped; reconnect to continue.',
      name: 'fcboardProxyRepairPortUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Failed to write the device system proxy settings.`
  String get fcboardProxyRepairWriteFailed {
    return Intl.message(
      'Failed to write the device system proxy settings.',
      name: 'fcboardProxyRepairWriteFailed',
      desc: '',
      args: [],
    );
  }

  /// `Connection repair timed out. Reconnect; if it still fails, copy the runtime logs for diagnosis.`
  String get fcboardProxyRepairTimeout {
    return Intl.message(
      'Connection repair timed out. Reconnect; if it still fails, copy the runtime logs for diagnosis.',
      name: 'fcboardProxyRepairTimeout',
      desc: '',
      args: [],
    );
  }

  /// `System proxy verification failed after repair; the IP or port still does not match.`
  String get fcboardProxyRepairVerifyFailed {
    return Intl.message(
      'System proxy verification failed after repair; the IP or port still does not match.',
      name: 'fcboardProxyRepairVerifyFailed',
      desc: '',
      args: [],
    );
  }

  /// `Cached mode`
  String get fcboardServiceOfflineCacheMode {
    return Intl.message(
      'Cached mode',
      name: 'fcboardServiceOfflineCacheMode',
      desc: '',
      args: [],
    );
  }

  /// `No network`
  String get fcboardServiceNoNetwork {
    return Intl.message(
      'No network',
      name: 'fcboardServiceNoNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Restricted`
  String get fcboardServiceNetworkRestricted {
    return Intl.message(
      'Restricted',
      name: 'fcboardServiceNetworkRestricted',
      desc: '',
      args: [],
    );
  }

  /// `Unstable`
  String get fcboardServiceConnectionDegraded {
    return Intl.message(
      'Unstable',
      name: 'fcboardServiceConnectionDegraded',
      desc: '',
      args: [],
    );
  }

  /// `Recovering`
  String get fcboardServiceRecovering {
    return Intl.message(
      'Recovering',
      name: 'fcboardServiceRecovering',
      desc: '',
      args: [],
    );
  }

  /// `Initializing`
  String get fcboardInitializing {
    return Intl.message(
      'Initializing',
      name: 'fcboardInitializing',
      desc: '',
      args: [],
    );
  }

  /// `The local internet connection is working, but the business service is temporarily unreachable. The proxy can continue using cached subscriptions and nodes, while login, plans, and payments may be unavailable. Offline cache mode ends automatically after recovery.`
  String get fcboardServiceOfflineCacheTooltip {
    return Intl.message(
      'The local internet connection is working, but the business service is temporarily unreachable. The proxy can continue using cached subscriptions and nodes, while login, plans, and payments may be unavailable. Offline cache mode ends automatically after recovery.',
      name: 'fcboardServiceOfflineCacheTooltip',
      desc: '',
      args: [],
    );
  }

  /// `This device has no usable network connection, so the proxy cannot work either. Check Wi-Fi, mobile data, or Ethernet.`
  String get fcboardServiceNoNetworkTooltip {
    return Intl.message(
      'This device has no usable network connection, so the proxy cannot work either. Check Wi-Fi, mobile data, or Ethernet.',
      name: 'fcboardServiceNoNetworkTooltip',
      desc: '',
      args: [],
    );
  }

  /// `A network or proxy connection issue is temporarily preventing access to the service. Try switching nodes. If the issue persists, check your Wi-Fi, mobile data, or DNS settings, or run network diagnostics.`
  String get fcboardServiceNetworkRestrictedTooltip {
    return Intl.message(
      'A network or proxy connection issue is temporarily preventing access to the service. Try switching nodes. If the issue persists, check your Wi-Fi, mobile data, or DNS settings, or run network diagnostics.',
      name: 'fcboardServiceNetworkRestrictedTooltip',
      desc: '',
      args: [],
    );
  }

  /// `A business request failed. The client is checking the local network and business gateways.`
  String get fcboardServiceDegradedTooltip {
    return Intl.message(
      'A business request failed. The client is checking the local network and business gateways.',
      name: 'fcboardServiceDegradedTooltip',
      desc: '',
      args: [],
    );
  }

  /// `The network has recovered. The client is confirming business gateway availability.`
  String get fcboardServiceRecoveringTooltip {
    return Intl.message(
      'The network has recovered. The client is confirming business gateway availability.',
      name: 'fcboardServiceRecoveringTooltip',
      desc: '',
      args: [],
    );
  }

  /// `Offline mode: checking cached subscription`
  String get fcboardCheckingCachedSubscription {
    return Intl.message(
      'Offline mode: checking cached subscription',
      name: 'fcboardCheckingCachedSubscription',
      desc: '',
      args: [],
    );
  }

  /// `Server response is slow; using cached data`
  String get fcboardSubscriptionSlowUsingCache {
    return Intl.message(
      'Server response is slow; using cached data',
      name: 'fcboardSubscriptionSlowUsingCache',
      desc: '',
      args: [],
    );
  }

  /// `Streaming & AI check`
  String get fcboardStreamingCheck {
    return Intl.message(
      'Streaming & AI check',
      name: 'fcboardStreamingCheck',
      desc: '',
      args: [],
    );
  }

  /// `Check common streaming and AI services through the current node`
  String get fcboardStreamingCheckSubtitle {
    return Intl.message(
      'Check common streaming and AI services through the current node',
      name: 'fcboardStreamingCheckSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Start check`
  String get fcboardStreamingStart {
    return Intl.message(
      'Start check',
      name: 'fcboardStreamingStart',
      desc: '',
      args: [],
    );
  }

  /// `Check again`
  String get fcboardStreamingRetest {
    return Intl.message(
      'Check again',
      name: 'fcboardStreamingRetest',
      desc: '',
      args: [],
    );
  }

  /// `Checking…`
  String get fcboardStreamingChecking {
    return Intl.message(
      'Checking…',
      name: 'fcboardStreamingChecking',
      desc: '',
      args: [],
    );
  }

  /// `Copy report`
  String get fcboardStreamingCopyReport {
    return Intl.message(
      'Copy report',
      name: 'fcboardStreamingCopyReport',
      desc: '',
      args: [],
    );
  }

  /// `Visit`
  String get fcboardStreamingVisit {
    return Intl.message(
      'Visit',
      name: 'fcboardStreamingVisit',
      desc: '',
      args: [],
    );
  }

  /// `VPN connected`
  String get fcboardStreamingConnected {
    return Intl.message(
      'VPN connected',
      name: 'fcboardStreamingConnected',
      desc: '',
      args: [],
    );
  }

  /// `VPN not connected`
  String get fcboardStreamingNotConnected {
    return Intl.message(
      'VPN not connected',
      name: 'fcboardStreamingNotConnected',
      desc: '',
      args: [],
    );
  }

  /// `Connect the VPN first. Streaming and AI checks must run through the current node.`
  String get fcboardStreamingConnectFirst {
    return Intl.message(
      'Connect the VPN first. Streaming and AI checks must run through the current node.',
      name: 'fcboardStreamingConnectFirst',
      desc: '',
      args: [],
    );
  }

  /// `The VPN disconnected. These results are no longer valid.`
  String get fcboardStreamingDisconnected {
    return Intl.message(
      'The VPN disconnected. These results are no longer valid.',
      name: 'fcboardStreamingDisconnected',
      desc: '',
      args: [],
    );
  }

  /// `The node changed during the check. Run the check again.`
  String get fcboardStreamingNodeChanged {
    return Intl.message(
      'The node changed during the check. Run the check again.',
      name: 'fcboardStreamingNodeChanged',
      desc: '',
      args: [],
    );
  }

  /// `The current node is temporarily unavailable. Try again shortly.`
  String get fcboardStreamingNodeUnavailable {
    return Intl.message(
      'The current node is temporarily unavailable. Try again shortly.',
      name: 'fcboardStreamingNodeUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Current node`
  String get fcboardStreamingCurrentNode {
    return Intl.message(
      'Current node',
      name: 'fcboardStreamingCurrentNode',
      desc: '',
      args: [],
    );
  }

  /// `Exit region`
  String get fcboardStreamingExitRegion {
    return Intl.message(
      'Exit region',
      name: 'fcboardStreamingExitRegion',
      desc: '',
      args: [],
    );
  }

  /// `Summary`
  String get fcboardStreamingSummary {
    return Intl.message(
      'Summary',
      name: 'fcboardStreamingSummary',
      desc: '',
      args: [],
    );
  }

  /// `Confirmed available`
  String get fcboardStreamingSummaryAccessible {
    return Intl.message(
      'Confirmed available',
      name: 'fcboardStreamingSummaryAccessible',
      desc: '',
      args: [],
    );
  }

  /// `Partially available`
  String get fcboardStreamingSummaryPartial {
    return Intl.message(
      'Partially available',
      name: 'fcboardStreamingSummaryPartial',
      desc: '',
      args: [],
    );
  }

  /// `Restricted/unavailable`
  String get fcboardStreamingSummaryRestricted {
    return Intl.message(
      'Restricted/unavailable',
      name: 'fcboardStreamingSummaryRestricted',
      desc: '',
      args: [],
    );
  }

  /// `Verification required`
  String get fcboardStreamingSummaryVerification {
    return Intl.message(
      'Verification required',
      name: 'fcboardStreamingSummaryVerification',
      desc: '',
      args: [],
    );
  }

  /// `Error/inconclusive`
  String get fcboardStreamingSummaryInconclusive {
    return Intl.message(
      'Error/inconclusive',
      name: 'fcboardStreamingSummaryInconclusive',
      desc: '',
      args: [],
    );
  }

  /// `Results`
  String get fcboardStreamingResults {
    return Intl.message(
      'Results',
      name: 'fcboardStreamingResults',
      desc: '',
      args: [],
    );
  }

  /// `Progress`
  String get fcboardStreamingProgress {
    return Intl.message(
      'Progress',
      name: 'fcboardStreamingProgress',
      desc: '',
      args: [],
    );
  }

  /// `Accessible services`
  String get fcboardStreamingAccessibleCount {
    return Intl.message(
      'Accessible services',
      name: 'fcboardStreamingAccessibleCount',
      desc: '',
      args: [],
    );
  }

  /// `Accessible`
  String get fcboardStreamingAccessible {
    return Intl.message(
      'Accessible',
      name: 'fcboardStreamingAccessible',
      desc: '',
      args: [],
    );
  }

  /// `Partially available`
  String get fcboardStreamingPartiallyAccessible {
    return Intl.message(
      'Partially available',
      name: 'fcboardStreamingPartiallyAccessible',
      desc: '',
      args: [],
    );
  }

  /// `Region restricted`
  String get fcboardStreamingRestricted {
    return Intl.message(
      'Region restricted',
      name: 'fcboardStreamingRestricted',
      desc: '',
      args: [],
    );
  }

  /// `IP blocked by service`
  String get fcboardStreamingBlocked {
    return Intl.message(
      'IP blocked by service',
      name: 'fcboardStreamingBlocked',
      desc: '',
      args: [],
    );
  }

  /// `Browser verification required`
  String get fcboardStreamingVerificationRequired {
    return Intl.message(
      'Browser verification required',
      name: 'fcboardStreamingVerificationRequired',
      desc: '',
      args: [],
    );
  }

  /// `Unable to confirm`
  String get fcboardStreamingUncertain {
    return Intl.message(
      'Unable to confirm',
      name: 'fcboardStreamingUncertain',
      desc: '',
      args: [],
    );
  }

  /// `Unavailable`
  String get fcboardStreamingUnavailable {
    return Intl.message(
      'Unavailable',
      name: 'fcboardStreamingUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Timed out`
  String get fcboardStreamingTimeout {
    return Intl.message(
      'Timed out',
      name: 'fcboardStreamingTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Check failed`
  String get fcboardStreamingError {
    return Intl.message(
      'Check failed',
      name: 'fcboardStreamingError',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get fcboardStreamingCancelled {
    return Intl.message(
      'Cancelled',
      name: 'fcboardStreamingCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Unknown`
  String get fcboardStreamingUnknown {
    return Intl.message(
      'Unknown',
      name: 'fcboardStreamingUnknown',
      desc: '',
      args: [],
    );
  }

  /// `FastCat Streaming & AI Check Report`
  String get fcboardStreamingReportTitle {
    return Intl.message(
      'FastCat Streaming & AI Check Report',
      name: 'fcboardStreamingReportTitle',
      desc: '',
      args: [],
    );
  }

  /// `Checked at`
  String get fcboardStreamingReportTime {
    return Intl.message(
      'Checked at',
      name: 'fcboardStreamingReportTime',
      desc: '',
      args: [],
    );
  }

  /// `Client version`
  String get fcboardStreamingReportVersion {
    return Intl.message(
      'Client version',
      name: 'fcboardStreamingReportVersion',
      desc: '',
      args: [],
    );
  }

  /// `System`
  String get fcboardStreamingReportSystem {
    return Intl.message(
      'System',
      name: 'fcboardStreamingReportSystem',
      desc: '',
      args: [],
    );
  }

  /// `Evidence`
  String get fcboardStreamingReportDetail {
    return Intl.message(
      'Evidence',
      name: 'fcboardStreamingReportDetail',
      desc: '',
      args: [],
    );
  }

  /// `Streaming and AI check report copied`
  String get fcboardStreamingReportCopied {
    return Intl.message(
      'Streaming and AI check report copied',
      name: 'fcboardStreamingReportCopied',
      desc: '',
      args: [],
    );
  }

  /// `Results are based on service-endpoint and public-page access through the current node and are for reference only. Service policies, account regions, sign-in status, and licensing restrictions may affect actual use.`
  String get fcboardStreamingDisclaimer {
    return Intl.message(
      'Results are based on service-endpoint and public-page access through the current node and are for reference only. Service policies, account regions, sign-in status, and licensing restrictions may affect actual use.',
      name: 'fcboardStreamingDisclaimer',
      desc: '',
      args: [],
    );
  }

  /// `Loading configuration...`
  String get fcboardLoadingConfiguration {
    return Intl.message(
      'Loading configuration...',
      name: 'fcboardLoadingConfiguration',
      desc: '',
      args: [],
    );
  }

  /// `Logging in...`
  String get fcboardLoggingIn {
    return Intl.message(
      'Logging in...',
      name: 'fcboardLoggingIn',
      desc: '',
      args: [],
    );
  }

  /// `Password changed successfully`
  String get fcboardPasswordChanged {
    return Intl.message(
      'Password changed successfully',
      name: 'fcboardPasswordChanged',
      desc: '',
      args: [],
    );
  }

  /// `Ticket details`
  String get fcboardTicketDetails {
    return Intl.message(
      'Ticket details',
      name: 'fcboardTicketDetails',
      desc: '',
      args: [],
    );
  }

  /// `Close ticket`
  String get fcboardCloseTicket {
    return Intl.message(
      'Close ticket',
      name: 'fcboardCloseTicket',
      desc: '',
      args: [],
    );
  }

  /// `Close this ticket? You will not be able to reply after it is closed.`
  String get fcboardCloseTicketConfirm {
    return Intl.message(
      'Close this ticket? You will not be able to reply after it is closed.',
      name: 'fcboardCloseTicketConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Close`
  String get fcboardConfirmClose {
    return Intl.message(
      'Close',
      name: 'fcboardConfirmClose',
      desc: '',
      args: [],
    );
  }

  /// `Reply failed. Please try again later.`
  String get fcboardReplyFailedRetry {
    return Intl.message(
      'Reply failed. Please try again later.',
      name: 'fcboardReplyFailedRetry',
      desc: '',
      args: [],
    );
  }

  /// `No messages`
  String get fcboardNoMessages {
    return Intl.message(
      'No messages',
      name: 'fcboardNoMessages',
      desc: '',
      args: [],
    );
  }

  /// `Ticket closed`
  String get fcboardTicketClosedMessage {
    return Intl.message(
      'Ticket closed',
      name: 'fcboardTicketClosedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Enter a reply...`
  String get fcboardReplyHint {
    return Intl.message(
      'Enter a reply...',
      name: 'fcboardReplyHint',
      desc: '',
      args: [],
    );
  }

  /// `Image upload is not configured. Contact support.`
  String get fcboardImageUploadUnavailable {
    return Intl.message(
      'Image upload is not configured. Contact support.',
      name: 'fcboardImageUploadUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Online support`
  String get fcboardOnlineSupport {
    return Intl.message(
      'Online support',
      name: 'fcboardOnlineSupport',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load. Check your network.`
  String get fcboardLoadFailedCheckNetwork {
    return Intl.message(
      'Failed to load. Check your network.',
      name: 'fcboardLoadFailedCheckNetwork',
      desc: '',
      args: [],
    );
  }

  /// `TUN mode`
  String get fcboardTunModeTitle {
    return Intl.message(
      'TUN mode',
      name: 'fcboardTunModeTitle',
      desc: '',
      args: [],
    );
  }

  /// `TUN mode uses a virtual network interface to proxy application traffic more completely.`
  String get fcboardTunModeDescription {
    return Intl.message(
      'TUN mode uses a virtual network interface to proxy application traffic more completely.',
      name: 'fcboardTunModeDescription',
      desc: '',
      args: [],
    );
  }

  /// `All-traffic proxy`
  String get fcboardTunAllTraffic {
    return Intl.message(
      'All-traffic proxy',
      name: 'fcboardTunAllTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Captures traffic from all apps without separate configuration.`
  String get fcboardTunAllTrafficDescription {
    return Intl.message(
      'Captures traffic from all apps without separate configuration.',
      name: 'fcboardTunAllTrafficDescription',
      desc: '',
      args: [],
    );
  }

  /// `Transparent proxy`
  String get fcboardTunTransparentProxy {
    return Intl.message(
      'Transparent proxy',
      name: 'fcboardTunTransparentProxy',
      desc: '',
      args: [],
    );
  }

  /// `Apps use the proxy without extra setup for better compatibility.`
  String get fcboardTunTransparentProxyDescription {
    return Intl.message(
      'Apps use the proxy without extra setup for better compatibility.',
      name: 'fcboardTunTransparentProxyDescription',
      desc: '',
      args: [],
    );
  }

  /// `Performance optimization`
  String get fcboardTunPerformance {
    return Intl.message(
      'Performance optimization',
      name: 'fcboardTunPerformance',
      desc: '',
      args: [],
    );
  }

  /// `Reduces proxy layers to improve network speed.`
  String get fcboardTunPerformanceDescription {
    return Intl.message(
      'Reduces proxy layers to improve network speed.',
      name: 'fcboardTunPerformanceDescription',
      desc: '',
      args: [],
    );
  }

  /// `Recommended usage`
  String get fcboardTunRecommendedUsage {
    return Intl.message(
      'Recommended usage',
      name: 'fcboardTunRecommendedUsage',
      desc: '',
      args: [],
    );
  }

  /// `Daily use: Rules + TUN for smart routing and best performance`
  String get fcboardTunRuleRecommendation {
    return Intl.message(
      'Daily use: Rules + TUN for smart routing and best performance',
      name: 'fcboardTunRuleRecommendation',
      desc: '',
      args: [],
    );
  }

  /// `Fallback: Global + TUN when rules mode does not work as expected`
  String get fcboardTunGlobalRecommendation {
    return Intl.message(
      'Fallback: Global + TUN when rules mode does not work as expected',
      name: 'fcboardTunGlobalRecommendation',
      desc: '',
      args: [],
    );
  }

  /// `Maybe later`
  String get fcboardMaybeLater {
    return Intl.message(
      'Maybe later',
      name: 'fcboardMaybeLater',
      desc: '',
      args: [],
    );
  }

  /// `Sign in on a new device`
  String get fcboardQrAuthorizeTitle {
    return Intl.message(
      'Sign in on a new device',
      name: 'fcboardQrAuthorizeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Allow this computer or TV to sign in to your FastCat account?`
  String get fcboardQrAuthorizeMessage {
    return Intl.message(
      'Allow this computer or TV to sign in to your FastCat account?',
      name: 'fcboardQrAuthorizeMessage',
      desc: '',
      args: [],
    );
  }

  /// `Allow sign-in`
  String get fcboardQrAuthorizeConfirm {
    return Intl.message(
      'Allow sign-in',
      name: 'fcboardQrAuthorizeConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Device sign-in approved`
  String get fcboardQrAuthorizeSuccess {
    return Intl.message(
      'Device sign-in approved',
      name: 'fcboardQrAuthorizeSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Authorization failed. Please try again.`
  String get fcboardQrAuthorizeFailed {
    return Intl.message(
      'Authorization failed. Please try again.',
      name: 'fcboardQrAuthorizeFailed',
      desc: '',
      args: [],
    );
  }

  /// `Scan to sign in on a device`
  String get fcboardQrScannerTitle {
    return Intl.message(
      'Scan to sign in on a device',
      name: 'fcboardQrScannerTitle',
      desc: '',
      args: [],
    );
  }

  /// `Scan the sign-in QR code on your computer or TV\nPinch to zoom`
  String get fcboardQrScannerHint {
    return Intl.message(
      'Scan the sign-in QR code on your computer or TV\nPinch to zoom',
      name: 'fcboardQrScannerHint',
      desc: '',
      args: [],
    );
  }

  /// `Scan a valid FastCat sign-in QR code on your computer or TV`
  String get fcboardQrInvalidCode {
    return Intl.message(
      'Scan a valid FastCat sign-in QR code on your computer or TV',
      name: 'fcboardQrInvalidCode',
      desc: '',
      args: [],
    );
  }

  /// `Reset the current plan's data usage`
  String get fcboardResetTrafficDescription {
    return Intl.message(
      'Reset the current plan\'s data usage',
      name: 'fcboardResetTrafficDescription',
      desc: '',
      args: [],
    );
  }

  /// `Online support is not configured`
  String get fcboardCustomerServiceNotConfigured {
    return Intl.message(
      'Online support is not configured',
      name: 'fcboardCustomerServiceNotConfigured',
      desc: '',
      args: [],
    );
  }

  /// `Loading timed out. Check your network and try again.`
  String get fcboardCustomerServiceLoadTimeout {
    return Intl.message(
      'Loading timed out. Check your network and try again.',
      name: 'fcboardCustomerServiceLoadTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Your device session has changed. Please sign in again.`
  String get fcboardDeviceGatewayRelogin {
    return Intl.message(
      'Your device session has changed. Please sign in again.',
      name: 'fcboardDeviceGatewayRelogin',
      desc: '',
      args: [],
    );
  }

  /// `Password changed. Please enter your new password the next time you sign in.`
  String get fcboardPasswordChangedRememberFailed {
    return Intl.message(
      'Password changed. Please enter your new password the next time you sign in.',
      name: 'fcboardPasswordChangedRememberFailed',
      desc: '',
      args: [],
    );
  }

  /// `Camera access is disabled. Allow FastCat to use the camera in system settings, then retry.`
  String get fcboardCameraPermissionDenied {
    return Intl.message(
      'Camera access is disabled. Allow FastCat to use the camera in system settings, then retry.',
      name: 'fcboardCameraPermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Camera unavailable. Check your device and retry.`
  String get fcboardCameraUnavailable {
    return Intl.message(
      'Camera unavailable. Check your device and retry.',
      name: 'fcboardCameraUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Tutorial image unavailable. Follow the text instructions or contact support.`
  String get fcboardDocImageUnavailable {
    return Intl.message(
      'Tutorial image unavailable. Follow the text instructions or contact support.',
      name: 'fcboardDocImageUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Preparing…`
  String get fcboardInitPreparing {
    return Intl.message(
      'Preparing…',
      name: 'fcboardInitPreparing',
      desc: '',
      args: [],
    );
  }

  /// `Fetching configuration…`
  String get fcboardInitFetchingConfig {
    return Intl.message(
      'Fetching configuration…',
      name: 'fcboardInitFetchingConfig',
      desc: '',
      args: [],
    );
  }

  /// `Connecting to server…`
  String get fcboardInitConnecting {
    return Intl.message(
      'Connecting to server…',
      name: 'fcboardInitConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Initializing…`
  String get fcboardInitInitializing {
    return Intl.message(
      'Initializing…',
      name: 'fcboardInitInitializing',
      desc: '',
      args: [],
    );
  }

  /// `Ready`
  String get fcboardInitReady {
    return Intl.message('Ready', name: 'fcboardInitReady', desc: '', args: []);
  }

  /// `Initialization failed`
  String get fcboardInitFailed {
    return Intl.message(
      'Initialization failed',
      name: 'fcboardInitFailed',
      desc: '',
      args: [],
    );
  }

  /// `Service gateway unavailable. Please try again later.`
  String get fcboardGatewayUnavailable {
    return Intl.message(
      'Service gateway unavailable. Please try again later.',
      name: 'fcboardGatewayUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `No valid fastcat-config-v2 signed configuration. Check the network, OSS file and signing public key.`
  String get fcboardSignedConfigUnavailable {
    return Intl.message(
      'No valid fastcat-config-v2 signed configuration. Check the network, OSS file and signing public key.',
      name: 'fcboardSignedConfigUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Import cancelled`
  String get fcboardImportCancelled {
    return Intl.message(
      'Import cancelled',
      name: 'fcboardImportCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Announcements`
  String get fcboardNoticeTitle {
    return Intl.message(
      'Announcements',
      name: 'fcboardNoticeTitle',
      desc: '',
      args: [],
    );
  }

  /// `No announcements`
  String get fcboardNoNotice {
    return Intl.message(
      'No announcements',
      name: 'fcboardNoNotice',
      desc: '',
      args: [],
    );
  }

  /// `Loading announcements…`
  String get fcboardNoticeLoading {
    return Intl.message(
      'Loading announcements…',
      name: 'fcboardNoticeLoading',
      desc: '',
      args: [],
    );
  }

  /// `Announcements are temporarily unavailable`
  String get fcboardNoticeUnavailable {
    return Intl.message(
      'Announcements are temporarily unavailable',
      name: 'fcboardNoticeUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `No new announcements`
  String get fcboardNoLatestNotice {
    return Intl.message(
      'No new announcements',
      name: 'fcboardNoLatestNotice',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect failed`
  String get fcboardCoreDisconnectFailed {
    return Intl.message(
      'Disconnect failed',
      name: 'fcboardCoreDisconnectFailed',
      desc: '',
      args: [],
    );
  }

  /// `Verifying core connection`
  String get fcboardCoreVerifying {
    return Intl.message(
      'Verifying core connection',
      name: 'fcboardCoreVerifying',
      desc: '',
      args: [],
    );
  }

  /// `Restoring system VPN`
  String get fcboardCoreRestoring {
    return Intl.message(
      'Restoring system VPN',
      name: 'fcboardCoreRestoring',
      desc: '',
      args: [],
    );
  }

  /// `Open camera settings`
  String get fcboardOpenCameraSettings {
    return Intl.message(
      'Open camera settings',
      name: 'fcboardOpenCameraSettings',
      desc: '',
      args: [],
    );
  }

  /// `Unable to open settings. Enable camera access in system settings.`
  String get fcboardCameraSettingsUnavailable {
    return Intl.message(
      'Unable to open settings. Enable camera access in system settings.',
      name: 'fcboardCameraSettingsUnavailable',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
