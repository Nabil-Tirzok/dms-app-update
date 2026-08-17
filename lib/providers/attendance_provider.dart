import 'package:dms_app/models/attendance_info.dart';
import 'package:dms_app/models/attendance_summary.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/attendance_repo.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/image_converter.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';

final attendanceRepository = Provider((ref) => AttendanceRepo());

final getTodayAttendanceProvider = FutureProvider.autoDispose((ref) async {
  final attendanceRepo = ref.read(attendanceRepository);
  final authInfo = ref.watch(authProvider);
  return attendanceRepo.checkAttendanceToday(authInfo.token);
});

final checkInOrOutProvider =
    FutureProvider.family<
      ApiResult<AttendanceInfo>,
      ({double lat, double long, XFile? image})
    >((ref, args) async {
      final attendanceRepo = ref.read(attendanceRepository);
      final authInfo = ref.watch(authProvider);

      return attendanceRepo.checkInOrOut(
        authInfo.token,
        args.lat,
        args.long,
        args.image!.name,
        await imageToBase64(args.image!),
      );
    });

final attendanceListProvider =
    StateNotifierProvider.family<
      PaginatedListNotifier<AttendanceInfo>,
      PaginatedListState<AttendanceInfo>,
      ({String? startDate, String? endDate, int limit})
    >((ref, params) {
      final repo = ref.read(attendanceRepository);
      final authToken = ref.watch(authProvider).token;

      return PaginatedListNotifier<AttendanceInfo>(
        limit: params.limit,
        fetchPage: (offset, limit) async {
          return repo.attendanceList(
            token: authToken,
            limit: limit,
            offset: offset,
            startDate: params.startDate,
            endDate: params.endDate,
          );
        },
      );
    });

final attendanceSummaryProvider =
    FutureProvider.family<
      AttendanceSummary,
      ({String startDate, String endDate})
    >((ref, params) {
      final repo = ref.read(attendanceRepository);
      final authToken = ref.watch(authProvider).token;

      return repo.fetchSummary(
        token: authToken,
        startDate: params.startDate,
        endDate: params.endDate,
      );
    });
