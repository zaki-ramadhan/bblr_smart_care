import 'package:flutter/material.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../shared/presentation/widgets/app_info_number_field.dart';
import '../../../shared/presentation/widgets/app_text_field.dart';

class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key});

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _parityCtrl;
  late final TextEditingController _pregnancyIntervalCtrl;
  late final TextEditingController _prematureHistoryCtrl;
  late final TextEditingController _multiplePregnancyHistoryCtrl;
  late final String _email;
  String? _nameError;
  String? _phoneError;
  String? _ageError;
  String? _parityError;
  String? _pregnancyIntervalError;
  String? _prematureHistoryError;
  String? _multiplePregnancyHistoryError;
  bool _saving = false;

  bool get _showParentFields =>
      AppScope.read(context).userProfile.role != 'Admin';

  @override
  void initState() {
    super.initState();
    final user = AppScope.read(context).userProfile;
    _nameCtrl = TextEditingController(text: user.name);
    _phoneCtrl = TextEditingController(text: user.phone);
    _ageCtrl = TextEditingController(text: user.age?.toString() ?? '');
    _email = user.email;
    _parityCtrl = TextEditingController(
      text: AppInfoNumberField.normalizeLegacyValue(
        user.parity,
        legacyMap: const {
          'Primipara (anak pertama)': '1',
          'Multipara (2-4 anak)': '2',
          'Grandemultipara (≥5 anak)': '5',
        },
      ),
    );
    _pregnancyIntervalCtrl = TextEditingController(
      text: AppInfoNumberField.normalizeLegacyValue(user.pregnancyInterval),
    );
    _prematureHistoryCtrl = TextEditingController(
      text: AppInfoNumberField.normalizeLegacyValue(
        user.prematureHistory,
        legacyMap: const {'Tidak pernah': '0', 'Pernah': '1'},
      ),
    );
    _multiplePregnancyHistoryCtrl = TextEditingController(
      text: AppInfoNumberField.normalizeLegacyValue(
        user.multiplePregnancyHistory,
        legacyMap: const {'Tidak pernah': '0', 'Pernah (kembar)': '1'},
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    _parityCtrl.dispose();
    _pregnancyIntervalCtrl.dispose();
    _prematureHistoryCtrl.dispose();
    _multiplePregnancyHistoryCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final currentUser = AppScope.read(context).userProfile;
    final nameErr = _nameCtrl.text.trim().isEmpty ? 'Nama harus diisi' : null;
    final phoneErr = _phoneCtrl.text.trim().isNotEmpty
        ? AppTextField.validatePhone(_phoneCtrl.text.trim())
        : null;
    final age = int.tryParse(_ageCtrl.text.trim());
    final ageErr = (age == null || age < 10 || age > 80)
        ? 'Usia harus diisi (10-80 tahun)'
        : null;
    final parityErr = _showParentFields
        ? AppInfoNumberField.validateOptionalWholeNumber(
            _parityCtrl.text,
            fieldLabel: 'Paritas',
            max: 20,
          )
        : null;
    final pregnancyIntervalErr = _showParentFields
        ? AppInfoNumberField.validateOptionalWholeNumber(
            _pregnancyIntervalCtrl.text,
            fieldLabel: 'Jarak kehamilan',
            max: 240,
          )
        : null;
    final prematureHistoryErr = _showParentFields
        ? AppInfoNumberField.validateOptionalWholeNumber(
            _prematureHistoryCtrl.text,
            fieldLabel: 'Riwayat prematur',
            max: 20,
          )
        : null;
    final multiplePregnancyHistoryErr = _showParentFields
        ? AppInfoNumberField.validateOptionalWholeNumber(
            _multiplePregnancyHistoryCtrl.text,
            fieldLabel: 'Riwayat kehamilan ganda',
            max: 20,
          )
        : null;
    setState(() {
      _nameError = nameErr;
      _phoneError = phoneErr;
      _ageError = ageErr;
      _parityError = parityErr;
      _pregnancyIntervalError = pregnancyIntervalErr;
      _prematureHistoryError = prematureHistoryErr;
      _multiplePregnancyHistoryError = multiplePregnancyHistoryErr;
    });
    if (nameErr != null ||
        phoneErr != null ||
        ageErr != null ||
        parityErr != null ||
        pregnancyIntervalErr != null ||
        prematureHistoryErr != null ||
        multiplePregnancyHistoryErr != null) {
      return;
    }

    setState(() => _saving = true);
    final result = await AppScope.read(context).updateUserProfile(
      currentUser.copyWith(
        name: _nameCtrl.text.trim(),
        email: _email,
        phone: _phoneCtrl.text.trim(),
        ageYears: age,
        ageRecordedAt: DateTime.now(),
        parity: _showParentFields
            ? _parityCtrl.text.trim()
            : currentUser.parity,
        pregnancyInterval: _showParentFields
            ? _pregnancyIntervalCtrl.text.trim()
            : currentUser.pregnancyInterval,
        prematureHistory: _showParentFields
            ? _prematureHistoryCtrl.text.trim()
            : currentUser.prematureHistory,
        multiplePregnancyHistory: _showParentFields
            ? _multiplePregnancyHistoryCtrl.text.trim()
            : currentUser.multiplePregnancyHistory,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop();
    if (result.isSuccess) {
      await AppFeedback.showSuccess(context, result.message);
    } else {
      await AppFeedback.showError(context, result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: viewInsets),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        constraints: BoxConstraints(maxHeight: screenHeight * 0.88),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Edit Profil',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _nameCtrl,
                  labelText: 'Nama Lengkap',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(left: 16, right: 12),
                    child: Icon(Icons.person_outline),
                  ),
                  errorText: _nameError,
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.email_outlined,
                        size: 20,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _email,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                      const Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _phoneCtrl,
                  labelText: 'No. HP',
                  type: AppTextFieldType.phone,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(left: 16, right: 12),
                    child: Icon(Icons.phone_outlined),
                  ),
                  errorText: _phoneError,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _ageCtrl,
                  labelText: 'Usia Ibu/Orang Tua (tahun)',
                  hintText: 'Contoh: 27',
                  keyboardType: TextInputType.number,
                  errorText: _ageError,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(left: 16, right: 12),
                    child: Icon(Icons.cake_outlined),
                  ),
                ),
                if (_showParentFields) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppInfoNumberField(
                    controller: _parityCtrl,
                    labelText: 'Paritas',
                    hintText: 'Contoh: 1',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 16, right: 12),
                      child: Icon(Icons.family_restroom_outlined),
                    ),
                    errorText: _parityError,
                    helperText:
                        'Opsional. Isi jumlah persalinan yang pernah dialami ibu bila datanya tersedia.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppInfoNumberField(
                    controller: _pregnancyIntervalCtrl,
                    labelText: 'Jarak kehamilan (bulan)',
                    hintText: 'Contoh: 24',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 16, right: 12),
                      child: Icon(Icons.timeline_outlined),
                    ),
                    errorText: _pregnancyIntervalError,
                    helperText:
                        'Opsional. Isi jarak dari kehamilan atau persalinan sebelumnya dalam bulan bila diketahui.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppInfoNumberField(
                    controller: _prematureHistoryCtrl,
                    labelText: 'Riwayat prematur (kali)',
                    hintText: 'Contoh: 0',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 16, right: 12),
                      child: Icon(Icons.baby_changing_station_outlined),
                    ),
                    errorText: _prematureHistoryError,
                    helperText:
                        'Opsional. Isi berapa kali pernah mengalami persalinan prematur. Nilai 0 berarti belum pernah.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppInfoNumberField(
                    controller: _multiplePregnancyHistoryCtrl,
                    labelText: 'Riwayat kehamilan ganda (kali)',
                    hintText: 'Contoh: 0',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 16, right: 12),
                      child: Icon(Icons.diversity_3_outlined),
                    ),
                    errorText: _multiplePregnancyHistoryError,
                    helperText:
                        'Opsional. Isi berapa kali pernah hamil kembar atau lebih dari satu janin. Nilai 0 berarti belum pernah.',
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text('Simpan Perubahan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
