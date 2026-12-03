import 'package:fl_clash/security/local_test_profile_scope.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_clash/fcboard/features/profile/profile.dart';
import 'package:fl_clash/fcboard/core/core.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/fcboard/utils/fcboard_notification.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';

// 初始化文件级日志器
final _logger = FileLogger('profile_import_provider.dart');

class ProfileImportNotifier extends StateNotifier<ImportState> {
  final Ref _ref;
  int _generation = 0;
  Future<void>? _cancellation;

  ProfileImportNotifier(this._ref) : super(const ImportState());

  Future<bool> importSubscription(String url,
      {bool forceRefresh = false, bool backgroundAccountSync = false}) async {
    if (isLocalFastCatProfile(_ref.read(currentProfileIdProvider))) {
      _logger.info('保留当前本地测试配置，不用订阅刷新替换');
      return false;
    }
    if (_cancellation != null) return false;
    final generation = ++_generation;
    _logger.info(
        '开始导入订阅: ${SensitiveMasker.maskUrl(url)}, forceRefresh: $forceRefresh');

    state = state.copyWith(
      status: ImportStatus.downloading,
      isImporting: true,
      progress: 0.0,
      message: appLocalizations.fcboardPreparingImport,
      currentUrl: url,
    );

    try {
      // 使用实际的导入服务
      final importService = _ref.read(fcboardProfileImportServiceProvider);

      final result = await importService.importSubscription(
        url,
        backgroundAccountSync: backgroundAccountSync,
        onProgress: (status, progress, message) {
          if (generation != _generation) return;
          state = state.copyWith(
            status: status,
            progress: progress,
            message: ImportState(status: status).statusText,
          );
        },
      );
      if (generation != _generation) {
        return false;
      }

      final isSuccess = result.isSuccess;
      final isConcurrent = result.errorType == ImportErrorType.concurrentImport;

      // 并发导入时静默忽略，不更新状态（不影响正在进行的导入）
      if (isConcurrent) {
        return false;
      }

      state = state.copyWith(
        status: isSuccess ? ImportStatus.success : ImportStatus.failed,
        isImporting: false,
        progress: isSuccess ? 1.0 : 0.0,
        message: isSuccess
            ? appLocalizations.fcboardImportSuccess
            : ImportState(lastResult: result).errorTypeMessage ??
                appLocalizations.fcboardImportFailed,
        lastSuccessTime: isSuccess ? DateTime.now() : null,
        lastResult: result,
      );

      if (isSuccess) {
        if (forceRefresh) {
          FCboardNotification.showSuccess(
            appLocalizations.subscriptionUpdateSuccess,
          );
        }
      } else {
        unawaited(_restoreLocalGroups());
        if (forceRefresh) {
          FCboardNotification.showError(
            appLocalizations.subscriptionUpdateFailed,
          );
        }
      }

      return result.isSuccess;
    } catch (e) {
      if (generation != _generation) {
        return false;
      }
      state = state.copyWith(
        status: ImportStatus.failed,
        isImporting: false,
        progress: 0.0,
        message: appLocalizations.fcboardImportFailed,
        lastResult: ImportResult.failure(
          errorMessage: '导入失败: $e',
          errorType: ImportErrorType.unknownError,
        ),
      );
      unawaited(_restoreLocalGroups());
      if (forceRefresh) {
        FCboardNotification.showError(
          appLocalizations.subscriptionUpdateFailed,
        );
      }
      return false;
    }
  }

  Future<void> _restoreLocalGroups() async {
    if (_ref.read(groupsProvider).isNotEmpty) return;
    if (_ref.read(currentProfileProvider) == null) return;
    try {
      await globalState.appController.loadGroupsFromLocalProfile();
      if (_ref.read(groupsProvider).isEmpty && globalState.isStart) {
        await globalState.appController.updateGroups();
      }
    } catch (error) {
      _logger.info('订阅导入失败后恢复本地节点失败: $error');
    }
  }

  Future<bool> retryLastImport() async {
    final url = state.currentUrl;
    if (url == null || url.isEmpty) {
      _logger.info('没有可重试的导入URL');
      return false;
    }
    _logger.info('重试导入: ${SensitiveMasker.maskUrl(url)}');
    return await importSubscription(url);
  }

  void cancelImport() {
    unawaited(cancelImportAndWait());
  }

  Future<void> cancelImportAndWait() =>
      _cancellation ??= _cancelImportAndWait().whenComplete(() {
        _cancellation = null;
      });

  Future<void> _cancelImportAndWait() async {
    final generation = ++_generation;
    final service = _ref.read(fcboardProfileImportServiceProvider);
    // Consult the service even if the UI state was already cleared.
    if (mounted) {
      state = state.copyWith(isImporting: service.hasPendingImport);
    }
    await service.cancelCurrentImportAndWait();
    if (mounted && generation == _generation) {
      state = state.copyWith(
        status: ImportStatus.idle,
        isImporting: false,
        message: appLocalizations.fcboardImportCancelled,
      );
    }
    _logger.info('导入及回滚已结束');
  }

  void clearState() {
    state = const ImportState();
    _logger.info('请求清除导入状态');
  }

  void clearError() {
    if (state.lastResult?.isSuccess == false) {
      state = state.copyWith(
        status: ImportStatus.idle,
        message: null,
        lastResult: null,
      );
    }
  }

  bool get hasError => state.lastResult?.isSuccess == false;
  String? get errorMessage => state.lastResult?.errorMessage;
  ImportErrorType? get errorType => state.lastResult?.errorType;
  bool get canRetry => hasError && state.currentUrl?.isNotEmpty == true;
}

final profileImportProvider =
    StateNotifierProvider<ProfileImportNotifier, ImportState>((ref) {
  return ProfileImportNotifier(ref);
});

extension ProfileImportProviderExtension on WidgetRef {
  ImportState get importState => watch(profileImportProvider);
  ProfileImportNotifier get importNotifier =>
      read(profileImportProvider.notifier);
  bool get isImporting =>
      watch(profileImportProvider.select((state) => state.isImporting));
  double get importProgress =>
      watch(profileImportProvider.select((state) => state.progress));
  String get importStatusText =>
      watch(profileImportProvider.select((state) => state.statusText));
  bool get hasImportError => watch(profileImportProvider
      .select((state) => state.lastResult?.isSuccess == false));
}
