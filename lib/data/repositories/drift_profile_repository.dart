import 'package:drift/drift.dart';

import '../../domain/models/business_profile.dart';
import '../../domain/models/taxpayer_type.dart';
import '../../domain/repositories/profile_repository.dart';
import '../database/app_database.dart';
import '../database/sql_formats.dart';
import 'taxpayer_type_codec.dart';

class DriftProfileRepository implements ProfileRepository {
  DriftProfileRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  static const int _profileId = 1;

  final AppDatabase _db;
  final DateTime Function() _now;

  SimpleSelectStatement<$BusinessProfilesTable, BusinessProfileRow>
  get _query =>
      _db.select(_db.businessProfiles)..where((p) => p.id.equals(_profileId));

  @override
  Future<BusinessProfile?> get() async {
    final row = await _query.getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Stream<BusinessProfile?> watch() => _query.watchSingleOrNull().map(
    (row) => row == null ? null : _toDomain(row),
  );

  @override
  Future<void> save(BusinessProfile profile) async {
    final name = profile.businessName.trim();
    if (name.isEmpty) {
      throw ArgumentError.value(
        profile.businessName,
        'businessName',
        'Must not be empty',
      );
    }
    final cooperativeYear = profile.taxpayerType == TaxpayerType.cooperative
        ? profile.cooperativeRegisteredYear
        : null;
    final now = toSqlTimestamp(_now());

    await _db.transaction(() async {
      final existing = await _query.getSingleOrNull();
      if (existing == null) {
        await _db
            .into(_db.businessProfiles)
            .insert(
              BusinessProfilesCompanion.insert(
                id: const Value(_profileId),
                businessName: name,
                taxpayerType: taxpayerTypeToSql(profile.taxpayerType),
                isFreeProfession: Value(profile.isFreeProfession),
                cooperativeRegisteredYear: Value(cooperativeYear),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (_db.update(
          _db.businessProfiles,
        )..where((p) => p.id.equals(_profileId))).write(
          BusinessProfilesCompanion(
            businessName: Value(name),
            taxpayerType: Value(taxpayerTypeToSql(profile.taxpayerType)),
            isFreeProfession: Value(profile.isFreeProfession),
            cooperativeRegisteredYear: Value(cooperativeYear),
            updatedAt: Value(now),
          ),
        );
      }
    });
  }

  BusinessProfile _toDomain(BusinessProfileRow row) => BusinessProfile(
    businessName: row.businessName,
    taxpayerType: taxpayerTypeFromSql(row.taxpayerType),
    isFreeProfession: row.isFreeProfession,
    cooperativeRegisteredYear: row.cooperativeRegisteredYear,
  );
}
