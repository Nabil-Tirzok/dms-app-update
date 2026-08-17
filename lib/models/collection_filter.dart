class CollectionFilter {
  final String? paymentMethod;
  final String? customerId;
  final String? reference;

  CollectionFilter({this.paymentMethod, this.customerId, this.reference});

  /// Sentinel object to detect whether a parameter was provided
  static const _sentinel = Object();

  CollectionFilter copyWith({
    Object? paymentMethod = _sentinel,
    Object? customerId = _sentinel,
    Object? reference = _sentinel,
  }) {
    return CollectionFilter(
      paymentMethod: identical(paymentMethod, _sentinel)
          ? this.paymentMethod
          : paymentMethod as String?, // allows null
      customerId: identical(customerId, _sentinel)
          ? this.customerId
          : customerId as String?,
      reference: identical(reference, _sentinel)
          ? this.reference
          : reference as String?,
    );
  }

  const CollectionFilter.initial()
    : paymentMethod = null,
      customerId = null,
      reference = null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CollectionFilter &&
          runtimeType == other.runtimeType &&
          paymentMethod == other.paymentMethod &&
          customerId == other.customerId &&
          reference == other.reference;

  @override
  int get hashCode =>
      paymentMethod.hashCode ^ customerId.hashCode ^ reference.hashCode;
}
