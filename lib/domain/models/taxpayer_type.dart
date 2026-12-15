/// Kind of taxpayer that owns the business profile.
enum TaxpayerType {
  /// Orang pribadi. The only type with the tax-free revenue allowance.
  individual,

  /// PT Perorangan (company founded by one person).
  soleProprietorCompany,

  /// Koperasi.
  cooperative,

  /// Lainnya: CV, firma, regular PT, and similar entities.
  other,
}
