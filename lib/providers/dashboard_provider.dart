import 'package:dms_app/models/sale_summary.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/repositories/dashboard_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dashboardRepositoryProvider = Provider((ref) => DashboardRepo());

final saleSummaryProvider = FutureProvider<SaleSummary?>((ref) async {
  final repo = ref.read(dashboardRepositoryProvider);
  final auth = ref.watch(authProvider);
  if (auth.token.isEmpty) return null;

  return repo.fetchSaleSummary(auth.token);
});
