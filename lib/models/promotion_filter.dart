class PromotionFilter {
  final String? status;
  final String? targetPartner;

  const PromotionFilter({this.status, this.targetPartner});

  const PromotionFilter.initial() : status = null, targetPartner = null;

  static const _sentinel = Object();

  PromotionFilter copyWith({
    Object? status = _sentinel,
    Object? targetPartner = _sentinel,
  }) {
    return PromotionFilter(
      status: identical(status, _sentinel) ? this.status : status as String?,
      targetPartner: identical(targetPartner, _sentinel)
          ? this.targetPartner
          : targetPartner as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PromotionFilter &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          targetPartner == other.targetPartner;

  @override
  int get hashCode => status.hashCode ^ targetPartner.hashCode;
}
