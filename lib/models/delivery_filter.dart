class DeliveryFilter {
  final String? orderId;
  final String? status;

  const DeliveryFilter({this.orderId, this.status});

  const DeliveryFilter.initial() : orderId = null, status = null;

  static const _sentinel = Object();

  DeliveryFilter copyWith({
    Object? orderId = _sentinel,
    Object? status = _sentinel,
  }) {
    return DeliveryFilter(
      orderId: identical(orderId, _sentinel)
          ? this.orderId
          : orderId as String?,
      status: identical(status, _sentinel) ? this.status : status as String?,
    );
  }
}
