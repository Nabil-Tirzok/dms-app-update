import 'package:dms_app/models/expense_filter.dart';
import 'package:dms_app/models/expense_info.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/expense_repo.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final expenseRepoProvider = Provider((ref) => ExpenseRepo());

final expenseSummaryProvider = FutureProvider.autoDispose((ref) {
  final repo = ref.read(expenseRepoProvider);
  final authInfo = ref.watch(authProvider);

  return repo.getExpenseSummary(token: authInfo.token);
});

final expenseFilterProvider = StateProvider<ExpenseFilter>(
  (ref) => const ExpenseFilter(),
);

final expenseListProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<ExpenseItem>,
      PaginatedListState<ExpenseItem>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(expenseRepoProvider);
      final filter = ref.watch(expenseFilterProvider);

      return PaginatedListNotifier<ExpenseItem>(
        limit: 10,
        fetchPage: (offset, limit) async {
          ApiResult<List<ExpenseItem>> expenseResult = await repo.getExpenses(
            token: authInfo.token,
            offset: offset,
            limit: limit,
            state: filter.status,
          );

          return ResponseList<ExpenseItem>(
            items: expenseResult.data ?? [],
            totalCount: expenseResult.totalCount,
          );
        },
      );
    });

final expenseTypesProvider = FutureProvider.autoDispose((ref) {
  final repo = ref.read(expenseRepoProvider);
  final authInfo = ref.watch(authProvider);

  return repo.getExpenseTypes(token: authInfo.token);
});
