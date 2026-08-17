import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/collection_filter.dart';
import 'package:dms_app/models/invoice_info.dart';
import 'package:dms_app/models/partner.dart';
import 'package:dms_app/models/partner_info.dart';
import 'package:dms_app/models/payment_journal.dart';
import 'package:dms_app/pages/collection/collection_partner_list.dart';
import 'package:dms_app/pages/collection/invoice_list.dart';
import 'package:dms_app/providers/collection_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_top_filter.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CollectionList extends ConsumerStatefulWidget {
  const CollectionList({super.key});

  @override
  ConsumerState<CollectionList> createState() => _CollectionListState();
}

class _CollectionListState extends ConsumerState<CollectionList> {
  final TextEditingController _statusController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _statusController.text = '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(collectionFilterProvider.notifier).state =
          CollectionFilter.initial();
    });
  }

  @override
  void dispose() {
    _statusController.dispose();
    super.dispose();
  }

  List<AppTopFilterData> _mapToFilterData(List<PaymentJournal> journals) {
    return [
      AppTopFilterData(label: "All", value: null),
      ...journals.map(
        (j) => AppTopFilterData(
          label: j.name ?? '-',
          value: j.id?.toString() ?? '-',
        ),
      ),
    ];
  }

  void _onStatusChanged(String? value) {
    _statusController.text = value ?? '';

    _applyFilters(status: value);
  }

  void _applyFilters({String? status}) {
    final current = ref.read(collectionFilterProvider);
    final next = current.copyWith(paymentMethod: status);

    if (next == current) return;

    ref.read(collectionFilterProvider.notifier).state = next;
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final PaginatedListState<Invoice> invoiceState = ref.watch(
      invoiceListProvider,
    );
    final invoiceNotifier = ref.read(invoiceListProvider.notifier);
    final InvoiceSummary invoiceSummary = ref.watch(invoiceSummaryProvider);
    final paymentJournalAsync = ref.watch(paymentJournalProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.collections,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: themeData.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: colorScheme.primary,
        onPressed: () {
          Navigator.of(context).push(ScaleRoute(page: CollectionPartnerList()));
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: Icon(Icons.add, color: colorScheme.onPrimary),
      ),

      backgroundColor: themeData.scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    icon: Icon(Icons.payments, color: colorScheme.primary),
                    iconBgColor: colorScheme.primary.withAlpha(
                      (0.12 * 255).round(),
                    ),
                    delay: 0.0,
                    label: appText.totalCollections,
                    amountValue: invoiceSummary.totalPaidAmount ?? 0.0,
                    colorScheme: colorScheme,
                    textTheme: textTheme,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    icon: const Icon(
                      Icons.pending_actions,
                      color: Color(0xFFFF5722),
                    ),
                    iconBgColor: const Color(
                      0xFFFF5722,
                    ).withAlpha((0.12 * 255).round()),
                    delay: 0.3, // Starts after 300ms
                    label: appText.totalOutstanding,
                    amountValue: invoiceSummary.totalRemainingDue ?? 0.0,
                    colorScheme: colorScheme,
                    textTheme: textTheme,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              appText.recentActivity,
              style: textTheme.bodyLarge!.copyWith(
                color: colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),

            SizedBox(height: 10),

            paymentJournalAsync.when(
              loading: () => Center(child: CircularProgressIndicator()),
              error: (err, stack) => SizedBox.shrink(),
              data: (data) => AppTopFilter(
                data: _mapToFilterData(data),
                onSelected: (appTopFilterData) {
                  _onStatusChanged(appTopFilterData?.value);
                },
                selectedBgColor: colorScheme.primary,
                nonSelectedBgColor: colorScheme.surface,
                selectedTextStyle: textTheme.bodySmall!.copyWith(
                  color: colorScheme.surface,
                ),
                nonSelectedTextStyle: textTheme.bodySmall!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            SizedBox(height: 15),

            Expanded(
              child: _buildInfiniteList(
                invoiceState,
                invoiceNotifier,
                colorScheme,
                textTheme,
                appText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfiniteList(
    PaginatedListState<Invoice> invoiceState,
    PaginatedListNotifier<Invoice> invoiceNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    return InfiniteScrollList<Invoice>(
      state: invoiceState,
      onLoadMore: () {
        invoiceNotifier.loadMore();
      },
      onRefresh: () {
        invoiceNotifier.refresh();
      },
      itemBuilder: (context, item, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 2),
          child: _buildInvoiceItem(
            context,
            item,
            colorScheme,
            textTheme,
            appText,
          ),
        );
      },
      emptyWidget: _buildEmptyWidget(appText, colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
    );
  }

  Widget _buildInvoiceItem(
    BuildContext context,
    Invoice invoice,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    return InkWell(
      onTap: () {
        Partner? partner = invoice.partner;
        ref
            .read(registerPaymentProvider.notifier)
            .setPartner(
              PartnerDetailedInfo(
                id: partner?.id,
                name: partner?.name,
                shopName: partner?.shopName,
                address: partner?.address,
                mobile: partner?.phone,
                latitude: partner?.latitude,
                longitude: partner?.longitude,
                appRole: partner?.userRole,
                imageUrl: partner?.imageUrl,
              ),
            );

        ref.read(collectionFilterProvider.notifier).state = ref
            .read(collectionFilterProvider)
            .copyWith(customerId: invoice.partner?.id?.toString());

        Navigator.of(context).push(ScaleRoute(page: InvoiceList()));
      },
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.08 * 255).round()),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                color: invoice.paymentMethod.color.withAlpha(
                  (.2 * 255).round(),
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                invoice.paymentMethod.iconData,
                color: invoice.paymentMethod.color,
              ),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (invoice.partner?.shopName?.isNotEmpty ?? false)
                      ? invoice.partner!.shopName!
                      : appText.unknownShop,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      invoice.paymentMethod.displayValue,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.onSecondaryContainer.withAlpha(
                          (.6 * 255).round(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        color: colorScheme.onSecondaryContainer.withAlpha(
                          (.3 * 255).round(),
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      IntlUtils.formatHumanReadableTimeFromString(
                            invoice.dueDate,
                            Constants.ddMMYYTimeFormat,
                          ) ??
                          '-',
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.onSecondaryContainer.withAlpha(
                          (.6 * 255).round(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Spacer(),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "৳${IntlUtils.formatIndian(invoice.amountTotal)}",
                  textAlign: TextAlign.right,
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.tertiaryFixed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                invoice.paymentState == PaymentState.paid
                    ? Icon(
                        invoice.paymentState.iconData,
                        color: invoice.paymentState.color,
                        size: 20,
                      )
                    : ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 72),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: invoice.paymentState.color.withAlpha(
                              (.1 * 255).round(),
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: invoice.paymentState.color.withAlpha(
                                (.2 * 255).round(),
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                invoice.paymentState.iconData,
                                color: invoice.paymentState.color,
                                size: 14,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  invoice.paymentState.displayValue,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.right,
                                  style: textTheme.bodySmall!.copyWith(
                                    color: invoice.paymentState.color,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget(
    AppLocalizations appText,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.store_outlined,
            size: 64,
            color: colorScheme.onSecondaryContainer.withAlpha(
              (.3 * 255).round(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            appText.noInvoicesFound,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.invoicesWillAppearOnceAdded,
            style: textTheme.bodySmall!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.4 * 255).round(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required Icon icon,
    required Color iconBgColor,
    required String label,
    required double amountValue,
    required double delay,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Interval(delay, 1.0, curve: Curves.easeOutCubic),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.06 * 255).round()),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: icon,
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.secondaryFixedDim,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),

              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: amountValue),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeOutExpo,
                builder: (context, animatedValue, child) {
                  final formattedAmount = animatedValue
                      .toInt()
                      .toString()
                      .replaceAllMapped(
                        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                        (Match m) => '${m[1]},',
                      );
                  return Text(
                    "৳$formattedAmount",
                    style: textTheme.titleLarge!.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
