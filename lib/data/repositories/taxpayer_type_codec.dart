import '../../domain/models/taxpayer_type.dart';

/// Values stored in business_profile.taxpayer_type (docs/PRD.md "Model data").
const Map<TaxpayerType, String> _toSql = {
  TaxpayerType.individual: 'individual',
  TaxpayerType.soleProprietorCompany: 'sole_proprietor_company',
  TaxpayerType.cooperative: 'cooperative',
  TaxpayerType.other: 'other',
};

String taxpayerTypeToSql(TaxpayerType type) => _toSql[type]!;

TaxpayerType taxpayerTypeFromSql(String value) {
  for (final entry in _toSql.entries) {
    if (entry.value == value) return entry.key;
  }
  throw FormatException('Unknown taxpayer type', value);
}
