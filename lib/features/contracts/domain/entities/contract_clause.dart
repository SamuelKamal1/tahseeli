import 'package:equatable/equatable.dart';

/// One clause inside a contract, kept in both languages so the contract can be
/// read or exported in either. A contract holds its own copy, so editing the
/// reusable list later never rewrites a contract that is already with a client.
class ContractClause extends Equatable {
  const ContractClause({required this.textAr, required this.textEn});

  final String textAr;
  final String textEn;

  String textFor({required bool isArabic}) => isArabic ? textAr : textEn;

  @override
  List<Object?> get props => [textAr, textEn];
}
