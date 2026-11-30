/// What the USD rate sheet returns: a new rate, or [cleared] when the user
/// removed it.
class UsdRateChoice {
  const UsdRateChoice(this.egpPerUsd);

  static const cleared = UsdRateChoice(null);

  /// EGP for one USD. Null means no rate is set.
  final double? egpPerUsd;

  bool get isCleared => egpPerUsd == null;
}
