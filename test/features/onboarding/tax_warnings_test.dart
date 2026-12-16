import 'package:flutter_test/flutter_test.dart';
import 'package:omzetku/domain/models/taxpayer_type.dart';
import 'package:omzetku/features/onboarding/tax_warnings.dart';
import 'package:omzetku/features/onboarding/taxpayer_type_labels.dart';

void main() {
  group('profileWarnings', () {
    test('no warnings before a type is chosen', () {
      expect(
        profileWarnings(taxpayerType: null, isFreeProfession: false),
        isEmpty,
      );
    });

    test('no warnings for individuals and PT Perorangan', () {
      for (final type in [
        TaxpayerType.individual,
        TaxpayerType.soleProprietorCompany,
      ]) {
        expect(
          profileWarnings(taxpayerType: type, isFreeProfession: false),
          isEmpty,
          reason: type.name,
        );
      }
    });

    test('Lainnya shows the transition period warning', () {
      expect(
        profileWarnings(
          taxpayerType: TaxpayerType.other,
          isFreeProfession: false,
        ),
        [TaxWarning.transitionPeriod],
      );
    });

    test('Koperasi shows the time limit warning', () {
      expect(
        profileWarnings(
          taxpayerType: TaxpayerType.cooperative,
          isFreeProfession: false,
        ),
        [TaxWarning.cooperativeTimeLimit],
      );
    });

    test('free profession adds its warning to any type', () {
      expect(profileWarnings(taxpayerType: null, isFreeProfession: true), [
        TaxWarning.freeProfession,
      ]);
      expect(
        profileWarnings(
          taxpayerType: TaxpayerType.cooperative,
          isFreeProfession: true,
        ),
        [TaxWarning.cooperativeTimeLimit, TaxWarning.freeProfession],
      );
    });
  });

  group('warning texts use the numbers from tax_rules.dart', () {
    test('rate is written as 0,5%', () {
      expect(taxRateLabel, '0,5%');
      expect(TaxWarning.transitionPeriod.message, contains('tarif 0,5%'));
      expect(TaxWarning.transitionPeriod.message, contains('masa transisi'));
      expect(TaxWarning.transitionPeriod.message, contains('KPP'));
    });

    test('cooperative limit is 4 tax years since registration', () {
      expect(
        TaxWarning.cooperativeTimeLimit.message,
        contains('4 tahun pajak sejak terdaftar'),
      );
    });

    test('free profession is outside the scheme and marked as simulation', () {
      expect(
        TaxWarning.freeProfession.message,
        contains('tidak masuk skema PPh final UMKM'),
      );
      expect(TaxWarning.freeProfession.message, contains('simulasi'));
    });

    test('combined revenue mentions the Rp4.8 billion threshold', () {
      expect(TaxWarning.combinedRevenue.message, contains('Rp4.800.000.000'));
      expect(
        TaxWarning.combinedRevenue.message,
        contains('hanya menghitung omzet yang dicatat'),
      );
    });
  });

  test('every taxpayer type has an Indonesian label', () {
    expect(TaxpayerType.values.map(taxpayerTypeLabel), [
      'Orang pribadi',
      'PT Perorangan',
      'Koperasi',
      'Lainnya',
    ]);
  });
}
