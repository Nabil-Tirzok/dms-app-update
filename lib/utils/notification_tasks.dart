enum RepeatingSeries {
  attendanceSelfie(
    id: 'attendance_selfie',
    defaultMinutes: 25,
    defaultTitle: 'Attendance Check-In',
    defaultBody: 'Please take your attendance selfie now',
    defaultAction: 'open_attendance_selfie_screen',
  );

  final String id;
  final int defaultMinutes;
  final String defaultTitle;
  final String defaultBody;
  final String defaultAction;

  const RepeatingSeries({
    required this.id,
    required this.defaultMinutes,
    required this.defaultTitle,
    required this.defaultBody,
    required this.defaultAction,
  });
}
