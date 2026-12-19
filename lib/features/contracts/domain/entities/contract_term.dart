/// One clause a contract can carry. Every clause is written in both languages,
/// because the contract is exported in the language the client reads.
class ContractTerm {
  const ContractTerm({
    required this.id,
    required this.textAr,
    required this.textEn,
    this.isCustom = false,
  });

  final String id;
  final String textAr;
  final String textEn;

  /// True for a clause the user wrote himself, not one of the suggestions.
  final bool isCustom;

  String textFor({required bool isArabic}) => isArabic ? textAr : textEn;
}
