class ReturnFilter {
  final String? status;
  final String? reference;

  const ReturnFilter({this.status, this.reference});

  const ReturnFilter.initial() : status = null, reference = null;

  static const _sentinel = Object();

  ReturnFilter copyWith({
    Object? status = _sentinel,
    Object? reference = _sentinel,
  }) {
    return ReturnFilter(
      status: identical(status, _sentinel) ? this.status : status as String?,
      reference: identical(reference, _sentinel)
          ? this.reference
          : reference as String?,
    );
  }
}
