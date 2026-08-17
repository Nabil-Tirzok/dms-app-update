class VisitFilter {
  final DateTime? visitDate;
  final String? status;

  const VisitFilter({this.visitDate, this.status});

  const VisitFilter.initial() : visitDate = null, status = null;

  static const _sentinel = Object();

  VisitFilter copyWith({
    Object? limit = _sentinel,
    Object? visitDate = _sentinel,
    Object? status = _sentinel,
  }) {
    return VisitFilter(
      visitDate: identical(visitDate, _sentinel)
          ? this.visitDate
          : visitDate as DateTime?,
      status: identical(status, _sentinel) ? this.status : status as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VisitFilter &&
          runtimeType == other.runtimeType &&
          visitDate == other.visitDate &&
          status == other.status;

  @override
  int get hashCode => visitDate.hashCode ^ status.hashCode;
}
