import 'taxpayer_type.dart';

/// The single business profile of the app. Holds no NPWP, NIK, or other
/// personal identity data.
class BusinessProfile {
  const BusinessProfile({
    required this.businessName,
    required this.taxpayerType,
    this.isFreeProfession = false,
    this.cooperativeRegisteredYear,
  });

  final String businessName;
  final TaxpayerType taxpayerType;

  /// Income comes from a free profession (doctor, notary, content creator,
  /// and similar).
  final bool isFreeProfession;

  /// Year the cooperative was registered. Optional, cooperatives only.
  final int? cooperativeRegisteredYear;

  BusinessProfile copyWith({
    String? businessName,
    TaxpayerType? taxpayerType,
    bool? isFreeProfession,
    int? Function()? cooperativeRegisteredYear,
  }) {
    return BusinessProfile(
      businessName: businessName ?? this.businessName,
      taxpayerType: taxpayerType ?? this.taxpayerType,
      isFreeProfession: isFreeProfession ?? this.isFreeProfession,
      cooperativeRegisteredYear: cooperativeRegisteredYear != null
          ? cooperativeRegisteredYear()
          : this.cooperativeRegisteredYear,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BusinessProfile &&
      other.businessName == businessName &&
      other.taxpayerType == taxpayerType &&
      other.isFreeProfession == isFreeProfession &&
      other.cooperativeRegisteredYear == cooperativeRegisteredYear;

  @override
  int get hashCode => Object.hash(
    businessName,
    taxpayerType,
    isFreeProfession,
    cooperativeRegisteredYear,
  );

  @override
  String toString() =>
      'BusinessProfile($businessName, $taxpayerType, '
      'freeProfession: $isFreeProfession, '
      'cooperativeYear: $cooperativeRegisteredYear)';
}
