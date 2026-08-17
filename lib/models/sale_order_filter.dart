class SaleOrderFilter {
  final String? state;
  final String? orderName;

  const SaleOrderFilter({this.state, this.orderName});

  const SaleOrderFilter.initial() : state = null, orderName = null;

  /// Sentinel object to detect whether a parameter was provided
  static const _sentinel = Object();

  SaleOrderFilter copyWith({
    Object? state = _sentinel,
    Object? orderName = _sentinel,
  }) {
    return SaleOrderFilter(
      state: identical(state, _sentinel) ? this.state : state as String?,
      orderName: identical(orderName, _sentinel)
          ? this.orderName
          : orderName as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaleOrderFilter &&
          state == other.state &&
          orderName == other.orderName;

  @override
  int get hashCode => Object.hash(state, orderName);
}
