import 'package:dms_app/database/local_order_database.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/server_info.dart';
import 'package:dms_app/pages/order/order_draft_details.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/offline_order_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_top_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SyncCenter extends ConsumerStatefulWidget {
  const SyncCenter({super.key});

  @override
  ConsumerState<SyncCenter> createState() => _SyncCenterState();
}

class _SyncCenterState extends ConsumerState<SyncCenter> {
  String? _selectedStatus;
  bool _isSyncing = false;

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    final drafts = ref.watch(offlineOrderDraftsProvider);

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: themeData.scaffoldBackgroundColor,
        foregroundColor: colorScheme.primary,
        elevation: 0,
        title: Text(
          'Sync Center',
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: AppButton(
            label: _isSyncing ? 'Syncing orders...' : 'Sync Now',
            icon: Icons.sync_rounded,
            loading: _isSyncing,
            onPressed: _syncOrders,
            height: 52,
            bgColor: colorScheme.tertiaryFixed,
            disabledBgColor: colorScheme.tertiaryFixed,
            disabledTextColor: colorScheme.onPrimary,
            borderRadius: BorderRadius.circular(25),
          ),
        ),
      ),

      body: drafts.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: colorScheme.primary),
        ),

        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Could not load offline drafts: $error',
              style: textTheme.bodyMedium!.copyWith(
                color: colorScheme.error,
              ),
            ),
          ),
        ),

        data: (items) {
          final filteredItems = _selectedStatus == null
              ? items
              : items
                  .where((draft) => draft.status == _selectedStatus)
                  .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==========================================
              // STATISTICS CARDS
              // ==========================================
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Pending',
                        _countStatus(items, 'pending_sync'),
                        Icons.schedule_rounded,
                        const Color(0xFFEF7900),
                        const Color(0xFFFFF1E3),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: _buildStatCard(
                        'Synced',
                        _countStatus(items, 'synced'),
                        Icons.check_rounded,
                        const Color(0xFF00A653),
                        const Color(0xFFE5F8EE),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: _buildStatCard(
                        'Failed',
                        _countStatus(items, 'failed'),
                        Icons.error_rounded,
                        const Color(0xFFE53935),
                        const Color(0xFFFFEAEA),
                      ),
                    ),
                  ],
                ),
              ),

              // ==========================================
              // SECTION TITLE
              // ==========================================
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Offline Orders',
                      style: textTheme.bodyLarge!.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    Text(
                      '${items.length} Drafts',
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              // ==========================================
              // FILTERS
              // ==========================================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: AppTopFilter(
                  data: [
                    AppTopFilterData(
                      label: 'All (${items.length})',
                      value: null,
                    ),

                    AppTopFilterData(
                      label: 'Pending (${_countStatus(items, 'pending_sync')})',
                      value: 'pending_sync',
                    ),

                    AppTopFilterData(
                      label: 'Synced (${_countStatus(items, 'synced')})',
                      value: 'synced',
                    ),

                    AppTopFilterData(
                      label: 'Failed (${_countStatus(items, 'failed')})',
                      value: 'failed',
                    ),
                  ],

                  onSelected: (filter) {
                    setState(() {
                      _selectedStatus = filter?.value;
                    });
                  },

                  selectedBgColor: colorScheme.primary,
                  nonSelectedBgColor: colorScheme.surface,

                  selectedTextStyle: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),

                  nonSelectedTextStyle: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),

                  borderRadius: BorderRadius.circular(15),
                ),
              ),

              const SizedBox(height: 12),

              // ==========================================
              // OFFLINE ORDERS LIST WITH PULL TO REFRESH
              // ==========================================
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(offlineOrderDraftsProvider);
                    await ref.read(offlineOrderDraftsProvider.future);
                  },
                  color: colorScheme.primary,
                  child: filteredItems.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: 300,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.cloud_off_outlined,
                                      size: 55,
                                      color: colorScheme.secondaryFixedDim,
                                    ),

                                    const SizedBox(height: 12),

                                    Text(
                                      items.isEmpty
                                          ? 'No order drafts to sync'
                                          : 'No ${_statusLabel(_selectedStatus!)} orders',
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: colorScheme.secondaryFixedDim,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          itemCount: filteredItems.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final draft = filteredItems[index];

                            return _buildOrderCard(draft, themeData);
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ==========================================
  // SYNC ORDERS
  // ==========================================

  Future<void> _syncOrders() async {
    if (_isSyncing) return;

    final authInfo = ref.read(authProvider);

    if (authInfo.status != AuthStatus.authenticated ||
        authInfo.token.isEmpty) {
      CustomSnackBar.showError(
        context,
        'Please sign in before syncing orders.',
      );
      return;
    }

    final initialServer = ref.read(serverProvider);

    if (initialServer.baseUrl.isEmpty) {
      CustomSnackBar.showError(
        context,
        'Configure a server before syncing orders.',
      );
      return;
    }

    setState(() => _isSyncing = true);

    try {
      await ref.read(serverProvider.notifier).verifyConnection();

      if (!mounted) return;

      final serverInfo = ref.read(serverProvider);

      if (serverInfo.status != ServerStatus.connected) {
        CustomSnackBar.showError(
          context,
          'The server is unavailable. Drafts remain saved locally.',
        );
        return;
      }

      final serverKey = LocalOrderDatabase.scopeFor(
        serverUrl: serverInfo.baseUrl,
        login: authInfo.login,
      );

      final result = await ref
          .read(offlineOrderSyncRepositoryProvider)
          .syncPendingOrders(
            serverKey: serverKey,
            token: authInfo.token,
          );

      if (!mounted) return;

      ref.invalidate(offlineOrderDraftsProvider);

      if (result.attempted == 0) {
        CustomSnackBar.showWarning(
          context,
          result.needsReview > 0
              ? 'No orders were submitted. ${result.needsReview} draft(s) need review.'
              : 'There are no pending or failed drafts to sync.',
        );
        return;
      }

      final summary = [
        '${result.synced} synced',
        if (result.failed > 0) '${result.failed} failed',
        if (result.needsReview > 0) '${result.needsReview} need review',
      ].join(', ');

      if (result.failed > 0 || result.needsReview > 0) {
        CustomSnackBar.showWarning(
          context,
          'Sync finished: $summary.',
        );
      } else {
        CustomSnackBar.showSuccess(
          context,
          'Sync finished: $summary.',
        );
      }
    } catch (error) {
      if (mounted) {
        CustomSnackBar.showError(
          context,
          'Could not sync drafts: $error',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  // ==========================================
  // STATISTICS CARD
  // ==========================================

  Widget _buildStatCard(
    String label,
    int count,
    IconData icon,
    Color iconColor,
    Color iconBackground,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      constraints: const BoxConstraints(
        minHeight: 155,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 5,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: iconColor.withAlpha(30),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 23,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            '$count',
            style: textTheme.headlineMedium!.copyWith(
              color: colorScheme.primary,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall!.copyWith(
              color: colorScheme.secondaryFixedDim,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // OFFLINE ORDER CARD
  // ==========================================

  Widget _buildOrderCard(OfflineOrderDraft draft, ThemeData themeData) {
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;

    final statusColor = _statusColor(draft.status, colorScheme);

    final isSecondary = draft.saleType == 'secondary';

    final orderTypeColor = isSecondary
        ? colorScheme.secondary
        : colorScheme.primary;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.of(context).push(
          FadeRoute(page: OrderDraftDetails(draft: draft)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colorScheme.secondaryFixedDim.withAlpha(50),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ORDER ICON
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: orderTypeColor.withAlpha(24),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isSecondary
                    ? Icons.inventory_2_outlined
                    : Icons.description_outlined,
                size: 26,
                color: orderTypeColor,
              ),
            ),

            const SizedBox(width: 12),

            // ORDER DETAILS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    draft.partnerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    isSecondary ? 'Secondary order' : 'Primary order',
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  if (draft.sellerName?.isNotEmpty == true) ...[
                    const SizedBox(height: 5),

                    _buildMetadataRow(
                      Icons.storefront_outlined,
                      'Dealer: ${draft.sellerName}',
                      themeData,
                    ),
                  ],

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 17,
                        color: colorScheme.tertiaryFixed,
                      ),

                      const SizedBox(width: 5),

                      Text(
                        '${draft.itemCount} products',
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  _buildMetadataRow(
                    Icons.access_time_rounded,
                    'Saved ${_formatDate(draft.createdAt.toLocal())}',
                    themeData,
                  ),

                  const SizedBox(height: 8),

                  // STATUS BADGE
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(24),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _statusIcon(draft.status),
                          size: 15,
                          color: statusColor,
                        ),

                        const SizedBox(width: 5),

                        Text(
                          _statusLabel(draft.status),
                          style: textTheme.bodySmall!.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // DELETE BUTTON
            IconButton(
              tooltip: 'Delete draft',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
              onPressed: _isSyncing
                  ? null
                  : () async {
                      await ref
                          .read(offlineOrderRepositoryProvider)
                          .deleteDraft(draft.id);

                      ref.invalidate(offlineOrderDraftsProvider);
                    },
              icon: Icon(
                Icons.delete_outline_rounded,
                color: colorScheme.error,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // METADATA ROW
  // ==========================================

  Widget _buildMetadataRow(
    IconData icon,
    String label,
    ThemeData themeData,
  ) {
    final colorScheme = themeData.colorScheme;

    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: colorScheme.secondaryFixedDim,
        ),

        const SizedBox(width: 5),

        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: themeData.textTheme.bodySmall!.copyWith(
              color: colorScheme.secondaryFixedDim,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // STATUS HELPERS
  // ==========================================

  int _countStatus(List<OfflineOrderDraft> items, String status) {
    return items.where((draft) => draft.status == status).length;
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending_sync':
        return 'Pending Sync';

      case 'synced':
        return 'Synced';

      case 'failed':
        return 'Failed';

      default:
        return status.replaceAll('_', ' ');
    }
  }

  Color _statusColor(String status, ColorScheme colorScheme) {
    switch (status) {
      case 'pending_sync':
        return colorScheme.tertiaryFixed;

      case 'needs_review':
        return colorScheme.primary;

      case 'synced':
        return Colors.green.shade700;

      case 'failed':
        return colorScheme.error;

      default:
        return colorScheme.secondaryFixedDim;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'pending_sync':
        return Icons.schedule_rounded;

      case 'needs_review':
        return Icons.visibility_outlined;

      case 'synced':
        return Icons.check_circle_rounded;

      case 'failed':
        return Icons.error_rounded;

      default:
        return Icons.info_outline_rounded;
    }
  }

  // ==========================================
  // DATE FORMATTER
  // ==========================================

  String _formatDate(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;

    final minute = date.minute.toString().padLeft(2, '0');

    final period = date.hour >= 12 ? 'PM' : 'AM';

    final day = date.day.toString().padLeft(2, '0');

    final month = _monthName(date.month);

    return '$hour:$minute $period, $day $month ${date.year}';
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month - 1];
  }
}