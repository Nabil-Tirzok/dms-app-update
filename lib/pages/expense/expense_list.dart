import 'dart:async';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/expense_filter.dart';
import 'package:dms_app/models/expense_info.dart';
import 'package:dms_app/pages/expense/add_expense.dart';
import 'package:dms_app/pages/expense/expense_details.dart';
import 'package:dms_app/providers/expense_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/app_top_filter.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExpenseList extends ConsumerStatefulWidget {
  const ExpenseList({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ExpenseListState();
}

class _ExpenseListState extends ConsumerState<ExpenseList> {
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();

  final List<AppTopFilterData> _statusList = ExpenseState.values
      .where((status) => status != ExpenseState.unknown)
      .map(
        (status) =>
            AppTopFilterData(label: status.displayValue, value: status.value),
      )
      .toList();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(expenseFilterProvider.notifier).state = const ExpenseFilter();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      final query = _searchController.text.trim();
      final status = _statusController.text.trim();

      _applyFilters(
        expense: query.isEmpty ? null : query,
        status: status.isEmpty ? null : status,
      );
    });
  }

  void _onStatusChanged(String? value) {
    _statusController.text = value ?? '';

    _applyFilters(
      expense: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      status: value,
    );
  }

  void _applyFilters({String? expense, String? status}) {
    final current = ref.read(expenseFilterProvider);
    final next = current.copyWith(expense: expense, status: status);

    if (next == current) return;

    ref.read(expenseFilterProvider.notifier).state = next;
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    final appText = AppLocalizations.of(context)!;
    final PaginatedListState<ExpenseItem> expenseState = ref.watch(
      expenseListProvider,
    );
    final PaginatedListNotifier<ExpenseItem> expenseNotifier = ref.read(
      expenseListProvider.notifier,
    );

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          appText.myExpenses,
          style: textTheme.titleMedium!.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: themeData.colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: GestureDetector(
        onTap: () => Navigator.push(context, ScaleRoute(page: CreateExpense())),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  hint: "Search by name",
                  hintColor: colorScheme.secondaryFixedDim,
                  controller: _searchController,
                  prefixIcon: Icon(Icons.search),
                  prefixIconColor: colorScheme.tertiaryFixed,
                  fillColor: themeData.colorScheme.surface,
                  textColor: colorScheme.tertiaryFixed,
                ),
                const SizedBox(height: 10),
                AppTopFilter(
                  data: _statusList,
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
                const SizedBox(height: 10),
                Expanded(
                  child: _buildInfiniteList(
                    expenseState,
                    expenseNotifier,
                    colorScheme,
                    textTheme,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfiniteList(
    PaginatedListState<ExpenseItem> expenseState,
    PaginatedListNotifier<ExpenseItem> expenseNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return InfiniteScrollList<ExpenseItem>(
      state: expenseState,
      onLoadMore: () {
        expenseNotifier.loadMore();
      },
      onRefresh: () {
        expenseNotifier.refresh();
      },
      itemBuilder: (context, item, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 2),
          child: InkWell(
            onTap: () => Navigator.of(
              context,
            ).push(ScaleRoute(page: ExpenseDetails(expenseItem: item))),
            child: _buildExpenseItem(
              context,
              item,
              expenseNotifier,
              colorScheme,
              textTheme,
            ),
          ),
        );
      },
      emptyWidget: _buildEmptyWidget(colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
    );
  }

  Widget _buildExpenseItem(
    BuildContext context,
    ExpenseItem expenseItem,
    PaginatedListNotifier<ExpenseItem> expenseNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    const List<Color> backgroundColors = [
      Color(0xFFB7EBF5), // Light blue
      Color(0xFF7EFBA4), // Mint green
      Color(0xFFD1BCFF), // Lavender
      Color(0xFFE8F5E9), // Soft green
      Color(0xFFFFF3CD), // Soft yellow
      Color(0xFFFFE4E1), // Misty rose
      Color(0xFFE3F2FD), // Pale sky blue
      Color(0xFFF3E5F5), // Light purple
      Color(0xFFFFF8E1), // Cream
      Color(0xFFECEFF1), // Blue grey
      Color(0xFFEEEEEE), // Equivalent to Colors.grey.shade300
    ];

    final backgroundColor = expenseItem.expenseTypeImageUrl != null
        ? backgroundColors[expenseItem.expenseTypeImageUrl.hashCode.abs() %
              backgroundColors.length]
        : colorScheme.primaryContainer.withAlpha((.3 * 255).round());
    AppLocalizations appText = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: colorScheme.secondaryFixedDim.withAlpha((0.2 * 255).round()),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withAlpha((0.04 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: backgroundColor,
            child: expenseItem.expenseTypeImageUrl != null
                ? ClipOval(
                    child: RoundedCachedImage(
                      imageUrl: expenseItem.expenseTypeImageUrl!,
                      width: 25,
                      height: 25,
                    ),
                  )
                : Icon(Icons.extension, color: colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expenseItem.name ?? appText.unknownExpense,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      expenseItem.date != null
                          ? IntlUtils.formatHumanReadableTimeFromString(
                                  expenseItem.date!,
                                  Constants.mmMDdYyyySpaceDateFormat,
                                ) ??
                                ""
                          : "",
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                        fontSize: 9,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        expenseItem.expenseType != null
                            ? " • ${expenseItem.expenseType}"
                            : "",
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.secondaryFixedDim,
                          fontSize: 9,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${expenseItem.currency ?? "৳"} ${IntlUtils.formatIndianDouble(expenseItem.amount ?? 0.0)}",
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color:
                      expenseItem.state?.color ??
                      colorScheme.primaryContainer.withAlpha(
                        (.5 * 255).round(),
                      ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  expenseItem.state?.displayValue ?? appText.unknown,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.surface,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget(ColorScheme colorScheme, TextTheme textTheme) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long,
            size: 64,
            color: colorScheme.onSecondaryContainer.withAlpha(
              (.3 * 255).round(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            appText.noExpensesFound,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.expensesWillAppearOnceAdded,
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
