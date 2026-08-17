class ExpenseFilter {
  final String? expense;
  final String? status;

  const ExpenseFilter({this.expense, this.status});

  static const _sentinel = Object();

  ExpenseFilter copyWith({
    Object? expense = _sentinel,
    Object? status = _sentinel,
  }) {
    return ExpenseFilter(
      expense: identical(expense, _sentinel)
          ? this.expense
          : expense as String?,
      status: identical(status, _sentinel) ? this.status : status as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseFilter &&
          expense == other.expense &&
          status == other.status;

  @override
  int get hashCode => Object.hash(expense, status);
}
