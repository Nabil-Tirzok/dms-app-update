class DistributorFilter {
  final String? name;
  final String? appRole;
  final bool? isDue;

  const DistributorFilter({this.name, this.appRole, this.isDue});

  bool get hasFilter =>
      (name != null && name!.isNotEmpty) ||
      (appRole != null && appRole!.isNotEmpty) ||
      (isDue != null);

  static const _sentinel = Object();

  DistributorFilter copyWith({
    Object? name = _sentinel,
    Object? appRole = _sentinel,
    Object? isDue = _sentinel,
  }) {
    return DistributorFilter(
      name: identical(name, _sentinel) ? this.name : name as String?,
      appRole: identical(appRole, _sentinel)
          ? this.appRole
          : appRole as String?,
      isDue: identical(isDue, _sentinel) ? this.isDue : isDue as bool?,
    );
  }
}
