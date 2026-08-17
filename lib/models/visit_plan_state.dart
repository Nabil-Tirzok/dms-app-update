class VisitPlanState {
  final bool isCheckedIn;
  final String? notes;

  VisitPlanState({this.isCheckedIn = false, this.notes});

  factory VisitPlanState.initial() {
    return VisitPlanState(isCheckedIn: false, notes: null);
  }

  VisitPlanState copyWith({bool? isCheckedIn, String? notes}) {
    return VisitPlanState(
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
      notes: notes ?? this.notes,
    );
  }
}
