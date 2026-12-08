import 'package:fl_clash/fcboard/features/shared/widgets/android_handheld_layout.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_fcboard_sdk/flutter_fcboard_sdk.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/fcboard/adapter/initialization/sdk_provider.dart';
import 'package:fl_clash/fcboard/adapter/state/order_state.dart';
import 'package:fl_clash/fcboard/features/auth/providers/fcboard_user_provider.dart';
import 'package:fl_clash/fcboard/features/payment/pages/order_detail_page.dart';
import 'package:fl_clash/fcboard/features/shared/styles/styles.dart';
import 'package:fl_clash/fcboard/features/shared/widgets/xb_error_state.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/fcboard/utils/backend_message_mapper.dart';

class OrderPage extends ConsumerStatefulWidget {
  const OrderPage({super.key});

  @override
  ConsumerState<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends ConsumerState<OrderPage> {
  static const _cacheTtl = Duration(seconds: 60);
  static final Map<String, _OrderListSnapshot> _cacheByAccount = {};

  final _scrollController = ScrollController();
  final _orders = <OrderModel>[];
  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _loadGeneration = 0;
  Object? _error;
  int _total = 0;
  static const _pageSize = 10;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    final snapshot = _readCache();
    if (snapshot == null) {
      _loadFirstPage();
    } else {
      _restoreSnapshot(snapshot);
      if (snapshot.isExpired(_cacheTtl)) {
        _loadFirstPage(showLoading: false);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isLoading || _isRefreshing || _isLoadingMore || !_hasMore) return;
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll < 200) {
      _loadNextPage();
    }
  }

  String? get _accountCacheKey {
    final userState = ref.read(fcboardUserProvider);
    final email =
        (userState.email ?? userState.userInfo?.email)?.trim().toLowerCase();
    return email == null || email.isEmpty ? null : email;
  }

  _OrderListSnapshot? _readCache() {
    final key = _accountCacheKey;
    return key == null ? null : _cacheByAccount[key];
  }

  void _restoreSnapshot(_OrderListSnapshot snapshot) {
    _orders
      ..clear()
      ..addAll(snapshot.orders);
    _currentPage = snapshot.currentPage;
    _total = snapshot.total;
    _hasMore = _orders.length < _total;
    _isLoading = false;
    _error = null;
  }

  void _saveCache() {
    final key = _accountCacheKey;
    if (key == null) return;
    _cacheByAccount[key] = _OrderListSnapshot(
      orders: List<OrderModel>.unmodifiable(_orders),
      currentPage: _currentPage,
      total: _total,
      savedAt: DateTime.now(),
    );
  }

  Future<void> _loadFirstPage({bool showLoading = true}) async {
    if (_isRefreshing) return;
    final generation = ++_loadGeneration;
    setState(() {
      _isRefreshing = true;
      _isLoadingMore = false;
      if (showLoading) _isLoading = true;
      _error = null;
    });
    try {
      final sdk = await ref.read(fcboardSdkProvider.future);
      final result =
          await sdk.order.getOrdersPage(page: 1, pageSize: _pageSize);
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _orders.clear();
        _orders.addAll(result.orders);
        _currentPage = 1;
        _total = result.total;
        _hasMore = _orders.length < _total;
        _isLoading = false;
        _isRefreshing = false;
      });
      _saveCache();
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        if (_orders.isEmpty) {
          _error = BackendMessageMapper.mapError(e,
              context: BackendMessageContext.order);
        }
        _isLoading = false;
        _isRefreshing = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoading || _isRefreshing || _isLoadingMore || !_hasMore) return;
    final generation = _loadGeneration;
    setState(() => _isLoadingMore = true);
    try {
      final sdk = await ref.read(fcboardSdkProvider.future);
      final result = await sdk.order.getOrdersPage(
        page: _currentPage + 1,
        pageSize: _pageSize,
      );
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        final existing = _orders.map((order) => order.tradeNo).toSet();
        final additions = result.orders
            .where((order) =>
                order.tradeNo == null || !existing.contains(order.tradeNo))
            .toList();
        _orders.addAll(additions);
        _currentPage++;
        _total = result.total;
        _hasMore = additions.isNotEmpty && _orders.length < result.total;
        _isLoadingMore = false;
      });
      _saveCache();
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _doRefresh() async {
    clearGetOrdersCache();
    await _loadFirstPage(showLoading: false);
  }

  Future<void> _navigateToOrderDetail(OrderModel order) async {
    var orderChanged = false;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderDetailPage(
          tradeNo: order.tradeNo!,
          discountAmount: order.couponPrice != null
              ? order.couponPrice! / 100
              : order.discountAmount != null
                  ? order.discountAmount! / 100
                  : null,
          onOrderChanged: () => orderChanged = true,
        ),
      ),
    );
    if (!mounted || !orderChanged) return;
    clearGetOrdersCache();
    await _loadFirstPage(showLoading: false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return FastCatPageScaffold(
      backgroundColor: isDark ? null : XbUiTokens.pageBackgroundLight,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).fcboardOrderRecords),
        actions: [
          if (Platform.isLinux ||
              Platform.isWindows ||
              Platform.isMacOS ||
              system.isTV)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _doRefresh,
              ),
            ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return XbErrorState(
        message: _error,
        onRetry: _loadFirstPage,
      );
    }
    if (_orders.isEmpty) {
      return const _EmptyView();
    }
    return RefreshIndicator(
      onRefresh: _doRefresh,
      child: ListView.builder(
        controller: _scrollController,
        padding: XbUiTokens.pagePadding,
        itemCount: _orders.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _orders.length) {
            return _LoadingMoreIndicator(isLoadingMore: _isLoadingMore);
          }
          final order = _orders[index];
          return _OrderCard(
            order: order,
            onTap: order.tradeNo == null || order.tradeNo!.isEmpty
                ? null
                : () => _navigateToOrderDetail(order),
          );
        },
      ),
    );
  }
}

class _OrderListSnapshot {
  final List<OrderModel> orders;
  final int currentPage;
  final int total;
  final DateTime savedAt;

  const _OrderListSnapshot({
    required this.orders,
    required this.currentPage,
    required this.total,
    required this.savedAt,
  });

  bool isExpired(Duration ttl) => DateTime.now().difference(savedAt) > ttl;
}

class _LoadingMoreIndicator extends StatelessWidget {
  final bool isLoadingMore;
  const _LoadingMoreIndicator({required this.isLoadingMore});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: isLoadingMore
              ? const CircularProgressIndicator(strokeWidth: 2)
              : null,
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 64, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text(AppLocalizations.of(context).fcboardNoOrderRecords,
              style: XbUiText.sectionTitle(context).copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback? onTap;

  const _OrderCard({required this.order, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(context, order.status);
    final statusLabel = _statusLabel(order.status, context);
    final tradeNo = order.tradeNo ?? '';
    final isDeposit = order.period == 'deposit';
    final planName = isDeposit
        ? AppLocalizations.of(context).fcboardRechargeBalance
        : (order.orderPlan?.name ??
            AppLocalizations.of(context).fcboardUnknownPlan);
    final period = _formatPeriod(order.period, context);
    final amount = (order.totalAmount ?? 0.0) / 100;

    final isDark = theme.brightness == Brightness.dark;
    return Card(
      elevation: 0,
      margin: XbUiTokens.listCardGapBottom10,
      color: isDark ? null : Colors.white,
      shape: XbUiCardStyle.shape(context, radius: XbUiTokens.radiusCardCompact),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      planName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: XbUiText.cardTitle(context),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.access_time_outlined,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            period,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                    if (order.createdAt != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _formatDate(order.createdAt!),
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.45)),
                      ),
                    ],
                    if (tradeNo.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${AppLocalizations.of(context).fcboardOrderNumber}: $tradeNo',
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.4),
                            fontSize: 11),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          statusLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: statusColor,
                            fontWeight: XbFontWeight.semibold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '¥${amount.toStringAsFixed(2)}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: XbFontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(BuildContext context, int? status) {
    switch (status) {
      case 0:
        return XbUiStatusColor.pending(context);
      case 1:
        return XbUiStatusColor.info(context);
      case 2:
        return XbUiStatusColor.error(context);
      case 3:
        return XbUiStatusColor.success(context);
      case 4:
        return XbUiStatusColor.offset(context);
      default:
        return XbUiStatusColor.muted(context);
    }
  }

  String _statusLabel(int? status, BuildContext context) {
    final l10n = AppLocalizations.of(context);
    switch (status) {
      case 0:
        return l10n.fcboardOrderStatusPending;
      case 1:
        return l10n.fcboardOrderStatusOpening;
      case 2:
        return l10n.fcboardOrderStatusCancelled;
      case 3:
        return l10n.fcboardOrderStatusCompleted;
      case 4:
        return l10n.fcboardOrderStatusOffset;
      default:
        return l10n.unknown;
    }
  }

  String _formatPeriod(String? period, BuildContext context) {
    final l10n = AppLocalizations.of(context);
    switch (period) {
      case 'month_price':
        return l10n.fcboardMonthlyPayment;
      case 'quarter_price':
        return l10n.fcboardQuarterlyPayment;
      case 'half_year_price':
        return l10n.fcboardHalfYearlyPayment;
      case 'year_price':
        return l10n.fcboardYearlyPayment;
      case 'two_year_price':
        return l10n.fcboardTwoYearPayment;
      case 'three_year_price':
        return l10n.fcboardThreeYearPayment;
      case 'onetime_price':
        return l10n.fcboardOneTimePayment;
      case 'reset_price':
        return l10n.fcboardResetTraffic;
      case 'deposit':
        return l10n.fcboardRecharge;
      default:
        return period ?? l10n.fcboardUnknownPeriod;
    }
  }

  String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')} '
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}
