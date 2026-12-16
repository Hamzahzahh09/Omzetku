import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../domain/models/business_profile.dart';
import '../../../domain/models/taxpayer_type.dart';
import '../tax_warnings.dart';
import '../taxpayer_type_labels.dart';
import 'tax_warning_card.dart';

/// Validates the optional cooperative registration year.
/// Returns an error message, or null when the text is empty or valid.
String? validateRegisteredYear(String text, {required int currentYear}) {
  final value = text.trim();
  if (value.isEmpty) return null;
  final year = int.tryParse(value);
  if (value.length != 4 || year == null || year > currentYear) {
    return 'Isi tahun 4 digit, paling lambat $currentYear';
  }
  return null;
}

/// Business profile form shared by onboarding and Settings.
///
/// The submit button stays disabled until a business name and a taxpayer
/// type are filled in. Tax warnings appear as soon as they apply.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.submitLabel,
    required this.onSubmit,
    this.initialProfile,
    this.header,
    this.currentYear,
  });

  final String submitLabel;

  /// Saves the profile. A thrown error shows a snackbar and keeps the form.
  final Future<void> Function(BusinessProfile profile) onSubmit;

  /// Values to start with when editing an existing profile.
  final BusinessProfile? initialProfile;

  /// Optional content above the fields, such as a welcome text.
  final Widget? header;

  /// Latest accepted registration year. Defaults to the current year.
  final int? currentYear;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final TextEditingController _name;
  late final TextEditingController _registeredYear;
  TaxpayerType? _taxpayerType;
  late bool _isFreeProfession;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProfile;
    _name = TextEditingController(text: initial?.businessName ?? '')
      ..addListener(_rebuild);
    _registeredYear = TextEditingController(
      text: initial?.cooperativeRegisteredYear?.toString() ?? '',
    )..addListener(_rebuild);
    _taxpayerType = initial?.taxpayerType;
    _isFreeProfession = initial?.isFreeProfession ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _registeredYear.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  bool get _isCooperative => _taxpayerType == TaxpayerType.cooperative;

  String? get _registeredYearError => _isCooperative
      ? validateRegisteredYear(
          _registeredYear.text,
          currentYear: widget.currentYear ?? DateTime.now().year,
        )
      : null;

  bool get _canSubmit =>
      !_saving &&
      _name.text.trim().isNotEmpty &&
      _taxpayerType != null &&
      _registeredYearError == null;

  Future<void> _submit() async {
    final yearText = _registeredYear.text.trim();
    final profile = BusinessProfile(
      businessName: _name.text.trim(),
      taxpayerType: _taxpayerType!,
      isFreeProfession: _isFreeProfession,
      cooperativeRegisteredYear: _isCooperative && yearText.isNotEmpty
          ? int.parse(yearText)
          : null,
    );
    setState(() => _saving = true);
    try {
      await widget.onSubmit(profile);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil gagal disimpan. Coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final warnings = profileWarnings(
      taxpayerType: _taxpayerType,
      isFreeProfession: _isFreeProfession,
    );

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.header != null) ...[
                  widget.header!,
                  const SizedBox(height: 24),
                ],
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Nama usaha',
                    hintText: 'Contoh: Warung Bu Sri',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Jenis wajib pajak', style: textTheme.titleMedium),
                RadioGroup<TaxpayerType>(
                  groupValue: _taxpayerType,
                  onChanged: (type) => setState(() => _taxpayerType = type),
                  child: Column(
                    children: [
                      for (final type in TaxpayerType.values)
                        RadioListTile<TaxpayerType>(
                          value: type,
                          contentPadding: EdgeInsets.zero,
                          title: Text(taxpayerTypeLabel(type)),
                          subtitle: switch (taxpayerTypeDescription(type)) {
                            final String text => Text(text),
                            null => null,
                          },
                        ),
                    ],
                  ),
                ),
                if (_isCooperative) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _registeredYear,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Tahun terdaftar (opsional)',
                      hintText: 'Contoh: 2024',
                      border: const OutlineInputBorder(),
                      errorText: _registeredYearError,
                    ),
                  ),
                ],
                for (final warning in warnings)
                  if (warning != TaxWarning.freeProfession)
                    TaxWarningCard(warning),
                const SizedBox(height: 16),
                SwitchListTile(
                  value: _isFreeProfession,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (value) =>
                      setState(() => _isFreeProfession = value),
                  title: const Text(
                    'Penghasilan dari pekerjaan bebas (dokter, notaris, '
                    'kreator konten, dan sejenisnya)',
                  ),
                ),
                if (warnings.contains(TaxWarning.freeProfession))
                  const TaxWarningCard(TaxWarning.freeProfession),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            onPressed: _canSubmit ? _submit : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: _saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.submitLabel),
          ),
        ),
      ],
    );
  }
}
