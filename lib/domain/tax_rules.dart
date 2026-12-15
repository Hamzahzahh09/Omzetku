/// Tax rule constants for the final income tax (PPh final) on MSME revenue.
///
/// Source: docs/PRD.md, section "Aturan pajak yang dipakai", based on
/// PP 20/2026 (amending PP 55/2022). The PRD values come from news articles,
/// not the regulation text, so verify them against PP 20/2026 or the tax
/// office (KPP) before release. Change numbers only here.
library;

/// Date the rules below took effect (PP 20/2026).
final DateTime taxRulesEffectiveDate = DateTime(2026, 4, 22);

/// Tax rate 0.5% expressed as an integer fraction: 5 / 1000.
const int taxRateNumerator = 5;
const int taxRateDenominator = 1000;

/// Gross revenue limit per tax year: Rp4.8 billion. Exceeding it means the
/// facility cannot be used in the following tax year.
const int annualRevenueThreshold = 4800000000;

/// First Rp500 million of gross revenue per tax year is not taxed.
/// Applies to individuals only, counted cumulatively from January.
const int individualTaxFreeRevenue = 500000000;

/// Payment is due by this day of the month after the tax period.
const int paymentDueDay = 15;

/// Cooperatives may use the facility for at most this many tax years since
/// registration. Shown as a static warning, not calculated.
const int cooperativeMaxTaxYears = 4;

/// Coretax billing codes for self-paid final MSME income tax.
const String taxPaymentKap = '411128';
const String taxPaymentKjs = '420';
