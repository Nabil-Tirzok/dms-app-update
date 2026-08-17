class LeaveFilter {
  final String? status;

  const LeaveFilter({this.status});

  static const _sentinel = Object();

  LeaveFilter copyWith({Object? status = _sentinel}) {
    return LeaveFilter(
      status: identical(status, _sentinel) ? this.status : status as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is LeaveFilter && status == other.status;

  @override
  int get hashCode => status.hashCode;
}
