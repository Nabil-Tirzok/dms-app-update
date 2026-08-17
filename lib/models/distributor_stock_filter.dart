class DistributorStockFilter {
  final int? distributorId;
  final String? productCategoryId;
  final String? status;

  const DistributorStockFilter({
    this.distributorId,
    this.productCategoryId,
    this.status,
  });

  const DistributorStockFilter.initial()
    : this(distributorId: null, productCategoryId: null, status: null);

  static const _sentinel = Object();

  DistributorStockFilter copyWith({
    Object? distributorId = _sentinel,
    Object? productCategoryId = _sentinel,
    Object? status = _sentinel,
  }) {
    return DistributorStockFilter(
      distributorId: identical(distributorId, _sentinel)
          ? this.distributorId
          : distributorId as int?,
      productCategoryId: identical(productCategoryId, _sentinel)
          ? this.productCategoryId
          : productCategoryId as String?,
      status: identical(status, _sentinel) ? this.status : status as String?,
    );
  }
}
