/// What a home is worth to its owner once the lender and the housing
/// association have been paid out of it.
class HomeEquity {
  const HomeEquity({
    required this.value,
    required this.loan,
    required this.associationShare,
  });

  final double value;
  final double loan;
  final double associationShare;

  /// The owner's part. Negative when the debts exceed the value.
  double get equity => value - loan - associationShare;

  /// Widths of the three parts of the split bar, as fractions of one.
  ///
  /// The bar is drawn over the larger of the value and the debts, so a home
  /// worth less than it owes fills the bar with debt and leaves no share for
  /// the owner.
  ({double loan, double association, double yours}) get split {
    final debts = loan + associationShare;
    final whole = value > debts ? value : debts;
    if (whole <= 0) return (loan: 0, association: 0, yours: 0);
    final yours = equity > 0 ? equity : 0.0;
    return (
      loan: loan / whole,
      association: associationShare / whole,
      yours: yours / whole,
    );
  }
}
