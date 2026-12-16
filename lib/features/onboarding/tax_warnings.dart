import '../../core/formatters.dart';
import '../../domain/models/taxpayer_type.dart';
import '../../domain/tax_rules.dart';

// Warning texts from docs/PRD.md, section "Peringatan yang ditampilkan
// (tanpa dihitung otomatis)". They are shown, never calculated. Reused by
// onboarding, Settings, and the dashboard. Do not add new claims here.

/// The tax rate as shown to users, for example `0,5%`.
final String taxRateLabel = formatPercent(
  taxRateNumerator * 100 / taxRateDenominator,
);

/// A static tax warning shown to the user.
enum TaxWarning {
  /// Income from a free profession (PRD table "Penghasilan dikecualikan").
  freeProfession,

  /// CV, firma, regular PT: rate only during the transition period.
  transitionPeriod,

  /// Cooperatives: limited number of tax years since registration.
  cooperativeTimeLimit,

  /// Revenue of husband, wife, and their PT Perorangan is combined for the
  /// annual threshold. Planned for the dashboard threshold indicator.
  combinedRevenue;

  String get message => switch (this) {
    TaxWarning.freeProfession =>
      'Penghasilan dari jasa pekerjaan bebas tidak masuk skema PPh final '
          'UMKM. Angka PPh di aplikasi ini hanya simulasi.',
    TaxWarning.transitionPeriod =>
      'Untuk CV, firma, atau PT biasa, tarif $taxRateLabel hanya berlaku '
          'selama masa transisi. Cek ke KPP apakah usaha ini masih boleh '
          'memakainya.',
    TaxWarning.cooperativeTimeLimit =>
      'Koperasi hanya bisa memakai tarif PPh final $taxRateLabel paling lama '
          '$cooperativeMaxTaxYears tahun pajak sejak terdaftar.',
    TaxWarning.combinedRevenue =>
      'Untuk batas omzet ${formatRupiah(annualRevenueThreshold)} per tahun, '
          'omzet suami, istri, dan PT Perorangan milik mereka dijumlahkan. '
          'Aplikasi ini hanya menghitung omzet yang dicatat di sini.',
  };
}

/// Warnings that follow from the business profile, in display order.
/// [taxpayerType] is null while the user has not picked one yet.
List<TaxWarning> profileWarnings({
  required TaxpayerType? taxpayerType,
  required bool isFreeProfession,
}) {
  return [
    if (taxpayerType == TaxpayerType.other) TaxWarning.transitionPeriod,
    if (taxpayerType == TaxpayerType.cooperative)
      TaxWarning.cooperativeTimeLimit,
    if (isFreeProfession) TaxWarning.freeProfession,
  ];
}
