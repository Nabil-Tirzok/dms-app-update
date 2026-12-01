import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/sale_summary.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/repositories/dashboard_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dashboardRepositoryProvider = Provider((ref) => DashboardRepo());

class SaleSummaryResult {
  final SaleSummary? summary;
  final bool isOffline;

  const SaleSummaryResult({this.summary, this.isOffline = false});
}

final saleSummaryProvider = FutureProvider<SaleSummaryResult>((ref) async {
  final repo = ref.read(dashboardRepositoryProvider);
  final auth = ref.watch(authProvider);
  if (auth.token.isEmpty) return const SaleSummaryResult();

  try {
    return SaleSummaryResult(summary: await repo.fetchSaleSummary(auth.token));
  } on DioException catch (error) {
    if (!ApiClient.isConnectionFailure(error)) rethrow;
    return const SaleSummaryResult(isOffline: true);
  }
});
