import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/expense_filter.dart';
import 'package:dms_app/models/expense_info.dart';
import 'package:dms_app/pages/expense/add_expense.dart';
import 'package:dms_app/pages/expense/expense_details.dart';
import 'package:dms_app/pages/expense/expense_list.dart';
import 'package:dms_app/providers/expense_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExpenseHome extends ConsumerStatefulWidget {
  const ExpenseHome({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ExpenseHomeState();
}

class _ExpenseHomeState extends ConsumerState<ExpenseHome> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshAllData();
      if (!mounted) return;
      ref.read(expenseFilterProvider.notifier).state = const ExpenseFilter();
    });
  }

  void _refreshAllData() {
    ref.invalidate(expenseSummaryProvider);

    ref.read(expenseListProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    final appText = AppLocalizations.of(context)!;
    final expenseSummaryAsyncValue = ref.watch(expenseSummaryProvider);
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
          appText.expenseHub,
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Animated Container containing the AsyncValue states
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, 30 * (1 - value)),
                    child: Opacity(opacity: value, child: child),
                  );
                },
                child: expenseSummaryAsyncValue.when(
                  data: (data) {
                    final expenseSummary = data.data;
                    return Row(
                      children: [
                        Expanded(
                          child: _buildExpenseSummaryCard(
                            context: context,
                            title: appText.today,
                            currencySymbol:
                                expenseSummary?.todayCurrency ?? "৳",
                            amount:
                                expenseSummary?.todayAmount?.toDouble() ?? 0.0,
                            count: expenseSummary?.todayCount ?? 0,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildExpenseSummaryCard(
                            context: context,
                            title: appText.thisMonth,
                            currencySymbol:
                                expenseSummary?.thisMonthCurrency ?? "৳",
                            amount:
                                expenseSummary?.thisMonthAmount?.toDouble() ??
                                0.0,
                            count: expenseSummary?.thisMonthCount ?? 0,
                          ),
                        ),
                      ],
                    );
                  },
                  error: (err, stack) => Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        "Failed to load summaries",
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Add Expense Button
              AppButton(
                label: appText.addExpense,
                onPressed: () {
                  Navigator.of(
                    context,
                  ).push(ScaleRoute(page: const CreateExpense()));
                },
                bgColor: colorScheme.primary,
                icons: Icon(
                  Icons.add_circle_outline,
                  color: colorScheme.onPrimary,
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment:
                    CrossAxisAlignment.baseline, // FIXED: Added cross alignment
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    appText.recentExpenses,
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(context, ScaleRoute(page: ExpenseList()));
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      appText.viewAll,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10),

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
    );
  }

  Widget _buildExpenseSummaryCard({
    required BuildContext context,
    required String title,
    required String currencySymbol,
    required double amount,
    required int count,
  }) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final appText = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withAlpha((0.4 * 255).round()),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: themeData.textTheme.labelMedium!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (0.7 * 255).round(),
              ),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              "$currencySymbol ${IntlUtils.formatIndian(amount)}",
              style: themeData.textTheme.titleLarge!.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withAlpha((.5 * 255).round()),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              "$count ${appText.expenses}",
              style: themeData.textTheme.bodySmall!.copyWith(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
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
          color: colorScheme.outlineVariant.withAlpha((0.4 * 255).round()),
          width: 1,
        ),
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
