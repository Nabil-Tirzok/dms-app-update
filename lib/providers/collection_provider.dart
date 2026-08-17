import 'package:dio/dio.dart';
import 'package:dms_app/models/collection_filter.dart';
import 'package:dms_app/models/invoice_info.dart';
import 'package:dms_app/models/payment_journal.dart';
import 'package:dms_app/models/register_payment.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/collection_notifier.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/collection_repo.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final collectionRepositoryProvider = Provider((ref) => CollectionRepo());

final collectionFilterProvider = StateProvider<CollectionFilter>(
  (ref) => CollectionFilter(),
);

final invoiceSummaryProvider = StateProvider<InvoiceSummary>(
  (ref) => InvoiceSummary(totalPaidAmount: 0.0, totalRemainingDue: 0.0),
);

final registerPaymentProvider =
    StateNotifierProvider<RegisterPaymentNotifier, RegisterPaymentState>(
      (ref) => RegisterPaymentNotifier(),
    );

final invoiceListProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<Invoice>,
      PaginatedListState<Invoice>
    >((ref) {
      final authInfo = ref.read(authProvider);
      final repo = ref.read(collectionRepositoryProvider);

      final filter = ref.watch(collectionFilterProvider);

      final notifier = PaginatedListNotifier<Invoice>(
        limit: 10,
        fetchPage: (offset, limit) async {
          final Response<dynamic> res = await repo.fetchInvoices(
            token: authInfo.token,
            offset: offset,
            limit: limit,
            paymentMethod: filter.paymentMethod,
            customerId: filter.customerId,
            reference: filter.reference,
          );

          if (res.data is! Map || res.data['success'] != true) {
            return ResponseList(items: const [], totalCount: 0);
          }

          final data = res.data as Map<String, dynamic>;
          final items =
              (data['data'] as List?)
                  ?.whereType<Map<String, dynamic>>()
                  .map(Invoice.fromJson)
                  .toList() ??
              [];

          final totalCount = data['count'] is int
              ? data['count']
              : int.tryParse(data['count']?.toString() ?? '0') ?? 0;

          // Update summary in the background
          if (data['summary'] != null) {
            ref
                .read(invoiceSummaryProvider.notifier)
                .state = InvoiceSummary.fromJson(
              data['summary'] as Map<String, dynamic>,
            );
          }

          return ResponseList(items: items, totalCount: totalCount);
        },
      );

      // 2. Trigger the fetch immediately upon creation/re-creation
      Future.microtask(() => notifier.refresh());

      return notifier;
    });

final paymentJournalProvider = FutureProvider.autoDispose<List<PaymentJournal>>(
  (ref) async {
    final authInfo = ref.read(authProvider);
    final repo = ref.read(collectionRepositoryProvider);

    final result = await repo.fetchPaymentJournals(token: authInfo.token);

    if (!result.isSuccess || result.data == null) {
      throw Exception(result.errorMessage ?? 'Failed to load payment journals');
    }

    return result.data!;
  },
);
