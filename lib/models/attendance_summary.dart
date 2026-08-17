class AttendanceSummary {
  final int totalCalendarDays;
  final int totalWorkedDays;
  final int totalAbsences;
  final int totalHalfDays;
  final double averageMinPerDay;
  final double totalMinWorked;

  AttendanceSummary({
    required this.totalCalendarDays,
    required this.totalWorkedDays,
    required this.totalAbsences,
    required this.totalHalfDays,
    required this.averageMinPerDay,
    required this.totalMinWorked,
  });

  factory AttendanceSummary.fromJson(Map<String, dynamic> json) {
    return AttendanceSummary(
      totalCalendarDays: json['total_calendar_days'],
      totalWorkedDays: json['total_worked_days'],
      totalAbsences: json['total_absences'],
      totalHalfDays: json['total_half_days'],
      averageMinPerDay: json['average_min_per_day'] is num
          ? (json['average_min_per_day'] as num).toDouble()
          : 0.0,

      totalMinWorked: json['total_min_worked'] is num
          ? (json['total_min_worked'] as num).toDouble()
          : 0.0,
    );
  }
}
