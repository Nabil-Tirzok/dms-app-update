import 'dart:async';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/collection_filter.dart';
import 'package:dms_app/models/invoice_info.dart';
import 'package:dms_app/models/register_payment.dart';
import 'package:dms_app/pages/collection/collection_entry.dart';
import 'package:dms_app/providers/collection_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class InvoiceList extends ConsumerStatefulWidget {
  const InvoiceList({super.key});

  @override
  ConsumerState<InvoiceList> createState() => _InvoiceListState();
}

class _InvoiceListState extends ConsumerState<InvoiceList> {
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();
  final Map<int, Invoice> _invoiceMap = {};
  final Map<int, PaymentInfo> _paymentInfos = {};

  double _totalDue = 0;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      final query = _searchController.text.trim();
      _applyFilters(reference: query.isEmpty ? null : query);
    });
  }

  void _applyFilters({String? reference}) {
    final current = ref.read(collectionFilterProvider);
    final next = current.copyWith(reference: reference);

    if (next == current) return;

    ref.read(collectionFilterProvider.notifier).state = next;
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final paymentRegisterState = ref.watch(registerPaymentProvider);
    final PaginatedListState<Invoice> invoiceState = ref.watch(
      invoiceListProvider,
    );
    final invoiceNotifier = ref.read(invoiceListProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.outstandingInvoices,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: themeData.scaffoldBackgroundColor,
        leadingWidth: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: PopScope(
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            ref.read(registerPaymentProvider.notifier).reset();
            ref.read(collectionFilterProvider.notifier).state =
                const CollectionFilter.initial();
          }
        },
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsetsGeometry.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      RoundedCachedImage(
                        imageUrl: paymentRegisterState.partner?.imageUrl ?? "",
                        borderRadius: BorderRadius.circular(30),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              paymentRegisterState.partner?.shopName ??
                                  appText.unknownShop,
                              style: textTheme.bodyLarge!.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 5),
                            Text(
                              paymentRegisterState.partner?.address ??
                                  appText.unknownAddress,
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.secondaryFixedDim,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Row(
                              children: [
                                SizedBox(height: 5),
                                Text(
                                  "${appText.totalOutstanding}:",
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colorScheme.secondaryFixedDim,
                                  ),
                                ),
                                SizedBox(width: 5),
                                Text(
                                  "৳${IntlUtils.formatIndian(paymentRegisterState.partner?.totalDueAmount ?? 0)}",
                                  style: textTheme.bodyLarge!.copyWith(
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  AppTextField(
                    hint: "Search by reference",
                    hintColor: colorScheme.secondaryFixedDim,
                    hintFontWeight: FontWeight.w500,
                    height: 45,
                    controller: _searchController,
                    prefixIcon: Icon(Icons.search),
                    prefixIconColor: colorScheme.tertiaryFixed,
                    fillColor: colorScheme.surface,
                    textColor: colorScheme.tertiaryFixed,
                    borderRadius: 30,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    appText.invoices,
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Expanded(
                    child: _buildInfiniteList(
                      invoiceState,
                      invoiceNotifier,
                      colorScheme,
                      textTheme,
                      appText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(25),
                        topRight: Radius.circular(25),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              appText.selectedDueAmount,
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.secondaryFixedDim,
                              ),
                            ),
                            Spacer(),
                            Text(
                              "৳${IntlUtils.formatIndian(_totalDue)}",
                              style: textTheme.bodyLarge!.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5),
                        AppButton(
                          label: "${appText.proceedToCollection}  ➔",
                          onPressed: () {
                            if (_invoiceMap.isNotEmpty) {
                              final registerNotifier = ref.read(
                                registerPaymentProvider.notifier,
                              );
                              registerNotifier.setInvoices(
                                _invoiceMap.values.toList(),
                              );
                              registerNotifier.addPaymentInfos(_paymentInfos);
                              registerNotifier.addTotalDue(_totalDue);
                              Navigator.of(
                                context,
                              ).push(ScaleRoute(page: CollectionEntry()));
                            } else {
                              CustomSnackBar.showInfo(
                                context,
                                "Please select an invoice.",
                                showCloseIcon: true,
                              );
                            }
                          },
                          bgColor: colorScheme.primary,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        SizedBox(height: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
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
    final bool isSelected = _invoiceMap.containsKey(invoice.id);
    bool useInvoiceState =
        invoice.invoiceState == InvoiceState.draft ||
        invoice.invoiceState == InvoiceState.cancel;

    return Container(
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
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckboxTheme(
            data: CheckboxThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: Checkbox(
              value: isSelected,
              onChanged: (checked) {
                setState(() {
                  if (invoice.paymentState == PaymentState.paid) {
                    CustomSnackBar.showWarning(
                      context,
                      "Invoice already paid",
                      showCloseIcon: true,
                    );
                    return;
                  }
                  if (invoice.invoiceState == InvoiceState.cancel) {
                    CustomSnackBar.showWarning(
                      context,
                      "Invoice cancelled",
                      showCloseIcon: true,
                    );
                    return;
                  }
                  if (invoice.invoiceState == InvoiceState.draft) {
                    CustomSnackBar.showWarning(
                      context,
                      "Invoice is in draft state, contact admin",
                      showCloseIcon: true,
                    );
                    return;
                  }
                  if (checked == true) {
                    _invoiceMap[invoice.id!] = invoice;
                    _paymentInfos[invoice.id!] = PaymentInfo();
                    _totalDue += invoice.amountResidual ?? 0;
                  } else {
                    _invoiceMap.remove(invoice.id);
                    _paymentInfos.remove(invoice.id);
                    _totalDue -= invoice.amountResidual ?? 0;
                  }
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (invoice.reference?.isNotEmpty ?? false)
                      ? invoice.reference!
                      : appText.unknownReference,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                (invoice.sourceDocument != null &&
                        invoice.sourceDocument!.isNotEmpty)
                    ? Text(
                        '${appText.orderId}: ${invoice.sourceDocument!}',
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.onSecondaryContainer,
                        ),
                      )
                    : SizedBox.shrink(),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: colorScheme.secondaryFixedDim,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      IntlUtils.formatHumanReadableTimeFromString(
                            invoice.dueDate,
                            Constants.ddMMYYTimeFormat,
                          ) ??
                          '-',
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  (invoice.amountPaid != null && invoice.amountPaid! > 0)
                      ? "${appText.paid}: ৳${IntlUtils.formatIndian(invoice.amountPaid!)}"
                      : appText.invoiceTotal,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.secondaryFixedDim,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "৳${IntlUtils.formatIndian(invoice.amountTotal ?? 0)}",
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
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
                          color: useInvoiceState
                              ? invoice.invoiceState?.color.withAlpha(
                                  (.1 * 255).round(),
                                )
                              : invoice.paymentState.color.withAlpha(
                                  (.1 * 255).round(),
                                ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: useInvoiceState
                                ? invoice.invoiceState!.color.withAlpha(
                                    (.2 * 255).round(),
                                  )
                                : invoice.paymentState.color.withAlpha(
                                    (.2 * 255).round(),
                                  ),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              useInvoiceState
                                  ? invoice.invoiceState!.iconData
                                  : invoice.paymentState.iconData,
                              color: useInvoiceState
                                  ? invoice.invoiceState!.color
                                  : invoice.paymentState.color,
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                useInvoiceState
                                    ? invoice.invoiceState!.displayValue
                                    : invoice.paymentState.displayValue,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                                style: textTheme.bodySmall!.copyWith(
                                  color: useInvoiceState
                                      ? invoice.invoiceState!.color
                                      : invoice.paymentState.color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              SizedBox(height: 20),
              Text(
                appText.dueAmount,
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.secondaryFixedDim,
                ),
              ),
              Text(
                "৳${IntlUtils.formatIndian(invoice.amountResidual ?? 0)}",
                style: textTheme.bodyLarge!.copyWith(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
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
}
