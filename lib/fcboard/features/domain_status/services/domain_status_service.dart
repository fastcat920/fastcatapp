import 'package:fl_clash/fcboard/core/core.dart';
import 'package:fl_clash/fcboard/config/fcboard_config.dart';
// SDK通过Provider自动初始化

// 初始化文件级日志器
final _logger = FileLogger('domain_status_service.dart');


/// 域名状态服务
/// 
/// 负责域名检测、状态管理和FCboard服务初始化
class DomainStatusService {
  // 使用V2配置模块
  bool _isInitialized = false;

  /// 初始化服务
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _logger.info('开始初始化');
      
      // 确保V2配置模块已初始化
      if (!FCboardConfig.isInitialized) {
        await FCboardConfig.initialize();
      }

      _logger.info('V2配置模块初始化成功');

      _isInitialized = true;
      _logger.info('初始化完成');
    } catch (e) {
      _logger.error('初始化失败', e);
      rethrow;
    }
  }

  /// 检查域名状态
  Future<Map<String, dynamic>> checkDomainStatus() async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      _logger.info('开始检查域名状态');

      // 若远程配置尚未加载（面板列表为空），先从 OSS 加载远程配置。
      // 首次安装/无缓存时 FCboardConfig.initialize() 使用 autoWarmUp:false，
      // 不会自动拉取远程配置，导致 allPanelUrls 为空 → 直接返回 null → "无可用域名"。
      // 这是 FCboard 首次使用必现的问题（FCboard 因有历史缓存而正常）。
      if (FCboardConfig.allPanelUrls.isEmpty) {
        _logger.info('面板列表为空，先加载远程配置...');
        try {
          await FCboardConfig.refresh();
          _logger.info('远程配置加载完成，面板数: ${FCboardConfig.allPanelUrls.length}');
        } catch (e) {
          _logger.error('加载远程配置失败，继续尝试竞速（可能使用过期缓存）', e);
        }
      }

      // 使用竞速方式获取最优域名信息
      final startTime = DateTime.now();
      final bestDomain = await FCboardConfig.getFastestPanelUrl();
      final availableDomains = FCboardConfig.allPanelUrls;
      final endTime = DateTime.now();
      final latency = endTime.difference(startTime).inMilliseconds;

      if (bestDomain != null && bestDomain.isNotEmpty) {

        // 初始化FCboard服务
        await _initializeFCboardService(bestDomain);

        _logger.info('域名检查成功: $bestDomain (${latency}ms)');

        return {
          'success': true,
          'domain': bestDomain,
          'latency': latency,
          'availableDomains': availableDomains,
          'message': null,
        };
      } else {
        _logger.warning('未找到可用域名');
        return {
          'success': false,
          'domain': null,
          'latency': latency,
          'availableDomains': <String>[],
          'message': '无法连接服务器，请检查网络后重试',
        };
      }
    } catch (e) {
      _logger.error('域名检查失败', e);
      return {
        'success': false,
        'domain': null,
        'latency': null,
        'availableDomains': <String>[],
        'message': '域名检查失败: $e',
      };
    }
  }

  /// 刷新域名缓存
  Future<void> refreshDomainCache() async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      _logger.info('刷新域名缓存');
      // 使用config_v2刷新配置
      await FCboardConfig.refresh();
    } catch (e) {
      _logger.error('刷新缓存失败', e);
      rethrow;
    }
  }

  /// 验证特定域名
  Future<bool> validateDomain(String domain) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      _logger.info('验证域名: $domain');
      // 简化验证：检查域名是否在可用列表中
      final availableDomains = FCboardConfig.allPanelUrls;
      return availableDomains.contains(domain);
    } catch (e) {
      _logger.error('域名验证失败', e);
      return false;
    }
  }

  /// 获取统计信息
  Map<String, dynamic> getStatistics() {
    return FCboardConfig.stats;
  }

  /// 初始化FCboard服务
  Future<void> _initializeFCboardService(String domain) async {
    try {
      _logger.info('初始化FCboard服务: $domain');
      // SDK现在通过Provider自动初始化，无需手动调用
      // 域名竞速结果会被FCboardConfig记录，SDK Provider会自动使用
      _logger.info('FCboard服务将在需要时自动初始化');
    } catch (e) {
      _logger.error('FCboard服务检查失败', e);
      // 不抛出异常，因为域名检查已经成功
    }
  }

  /// 释放资源
  void dispose() {
    _logger.info('释放资源');
    _isInitialized = false;
  }
}