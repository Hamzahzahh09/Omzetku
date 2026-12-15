import 'package:flutter_test/flutter_test.dart';
import 'package:omzetku/data/database/app_database.dart';
import 'package:omzetku/data/repositories/drift_profile_repository.dart';
import 'package:omzetku/domain/models/business_profile.dart';
import 'package:omzetku/domain/models/taxpayer_type.dart';

import 'test_database.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late DriftProfileRepository repo;

  setUp(() {
    db = createTestDatabase();
    now = DateTime.utc(2026, 12, 15, 8);
    repo = DriftProfileRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  test('get returns null before onboarding', () async {
    expect(await repo.get(), isNull);
  });

  test('save then get returns the profile with a trimmed name', () async {
    await repo.save(
      const BusinessProfile(
        businessName: '  Warung Bu Sri ',
        taxpayerType: TaxpayerType.individual,
        isFreeProfession: true,
      ),
    );

    expect(
      await repo.get(),
      const BusinessProfile(
        businessName: 'Warung Bu Sri',
        taxpayerType: TaxpayerType.individual,
        isFreeProfession: true,
      ),
    );
  });

  test('saving again replaces the single row and keeps created_at', () async {
    await repo.save(
      const BusinessProfile(
        businessName: 'Warung',
        taxpayerType: TaxpayerType.individual,
      ),
    );
    now = DateTime.utc(2026, 12, 20, 10);
    await repo.save(
      const BusinessProfile(
        businessName: 'Koperasi Maju',
        taxpayerType: TaxpayerType.cooperative,
        cooperativeRegisteredYear: 2024,
      ),
    );

    final rows = await db.select(db.businessProfiles).get();
    expect(rows, hasLength(1));
    expect(rows.single.id, 1);
    expect(rows.single.taxpayerType, 'cooperative');
    expect(rows.single.createdAt, '2026-12-15T08:00:00.000Z');
    expect(rows.single.updatedAt, '2026-12-20T10:00:00.000Z');
    expect((await repo.get())!.cooperativeRegisteredYear, 2024);
  });

  test('stores every taxpayer type with the PRD text values', () async {
    const expected = {
      TaxpayerType.individual: 'individual',
      TaxpayerType.soleProprietorCompany: 'sole_proprietor_company',
      TaxpayerType.cooperative: 'cooperative',
      TaxpayerType.other: 'other',
    };
    for (final entry in expected.entries) {
      await repo.save(
        BusinessProfile(businessName: 'Usaha', taxpayerType: entry.key),
      );
      final row = await db.select(db.businessProfiles).getSingle();
      expect(row.taxpayerType, entry.value);
      expect((await repo.get())!.taxpayerType, entry.key);
    }
  });

  test('drops the cooperative year for other taxpayer types', () async {
    await repo.save(
      const BusinessProfile(
        businessName: 'PT Satu Orang',
        taxpayerType: TaxpayerType.soleProprietorCompany,
        cooperativeRegisteredYear: 2020,
      ),
    );
    expect((await repo.get())!.cooperativeRegisteredYear, isNull);
  });

  test('rejects an empty business name', () async {
    await expectLater(
      repo.save(
        const BusinessProfile(
          businessName: '   ',
          taxpayerType: TaxpayerType.individual,
        ),
      ),
      throwsArgumentError,
    );
    expect(await repo.get(), isNull);
  });

  test('watch emits null, then the saved profile', () async {
    const profile = BusinessProfile(
      businessName: 'Toko Online',
      taxpayerType: TaxpayerType.other,
    );
    final expectation = expectLater(
      repo.watch(),
      emitsInOrder([isNull, profile]),
    );
    await pumpEventQueue();
    await repo.save(profile);
    await expectation;
  });
}
