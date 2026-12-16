import '../../domain/models/taxpayer_type.dart';

/// Indonesian name of a taxpayer type, as shown to the user.
String taxpayerTypeLabel(TaxpayerType type) => switch (type) {
  TaxpayerType.individual => 'Orang pribadi',
  TaxpayerType.soleProprietorCompany => 'PT Perorangan',
  TaxpayerType.cooperative => 'Koperasi',
  TaxpayerType.other => 'Lainnya',
};

/// Short explanation under the label, or null when the label is enough.
String? taxpayerTypeDescription(TaxpayerType type) => switch (type) {
  TaxpayerType.individual => null,
  TaxpayerType.soleProprietorCompany => 'PT yang didirikan satu orang',
  TaxpayerType.cooperative => null,
  TaxpayerType.other => 'CV, firma, PT biasa, dan sejenisnya',
};
