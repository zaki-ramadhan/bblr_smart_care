import 'package:flutter/material.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../data/models/user_profile.dart';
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
  late final String _email;
  String _parity = UserProfile.parityOptions.first;
  String _pregnancyInterval = UserProfile.pregnancyIntervalOptions.first;
  String _prematureHistory = UserProfile.prematureHistoryOptions.first;
  String _multiplePregnancyHistory =
      UserProfile.multiplePregnancyHistoryOptions.first;
  String? _nameError;
  String? _phoneError;
  String? _ageError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = AppScope.read(context).userProfile;
    _nameCtrl = TextEditingController(text: user.name);
    _phoneCtrl = TextEditingController(text: user.phone);
    _ageCtrl = TextEditingController(text: user.age?.toString() ?? '');
    _email = user.email;
    _parity = user.parity.isNotEmpty
        ? user.parity
        : UserProfile.parityOptions.first;
    _pregnancyInterval = user.pregnancyInterval.isNotEmpty
        ? user.pregnancyInterval
        : UserProfile.pregnancyIntervalOptions.first;
    _prematureHistory = user.prematureHistory.isNotEmpty
        ? user.prematureHistory
        : UserProfile.prematureHistoryOptions.first;
    _multiplePregnancyHistory = user.multiplePregnancyHistory.isNotEmpty
        ? user.multiplePregnancyHistory
        : UserProfile.multiplePregnancyHistoryOptions.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final nameErr = _nameCtrl.text.trim().isEmpty ? 'Nama harus diisi' : null;
    final phoneErr = _phoneCtrl.text.trim().isNotEmpty
        ? AppTextField.validatePhone(_phoneCtrl.text.trim())
        : null;
    final age = int.tryParse(_ageCtrl.text.trim());
    final ageErr = (age == null || age < 10 || age > 80)
        ? 'Usia harus diisi (10-80 tahun)'
        : null;
    setState(() {
      _nameError = nameErr;
      _phoneError = phoneErr;
      _ageError = ageErr;
    });
    if (nameErr != null || phoneErr != null || ageErr != null) return;

    setState(() => _saving = true);
    final result = await AppScope.read(context).updateUserProfile(
      UserProfile(
        name: _nameCtrl.text.trim(),
        email: _email,
        phone: _phoneCtrl.text.trim(),
        ageYears: age,
        ageRecordedAt: DateTime.now(),
        parity: _parity,
        pregnancyInterval: _pregnancyInterval,
        prematureHistory: _prematureHistory,
        multiplePregnancyHistory: _multiplePregnancyHistory,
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
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
            Text('Edit Profil', style: Theme.of(context).textTheme.bodyMedium),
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
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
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
            const SizedBox(height: AppSpacing.md),
            _InfoDropdown(
              label: 'Paritas',
              description:
                  'Paritas = jumlah persalinan yang pernah dialami ibu.',
              value: _parity,
              options: UserProfile.parityOptions,
              onChanged: (value) => setState(() => _parity = value),
            ),
            const SizedBox(height: 10),
            _InfoDropdown(
              label: 'Jarak kehamilan',
              description:
                  'Rentang waktu dari kehamilan/persalinan sebelumnya.',
              value: _pregnancyInterval,
              options: UserProfile.pregnancyIntervalOptions,
              onChanged: (value) => setState(() => _pregnancyInterval = value),
            ),
            const SizedBox(height: 10),
            _InfoDropdown(
              label: 'Riwayat prematur',
              description: 'Pernah/tidak pernah melahirkan bayi prematur.',
              value: _prematureHistory,
              options: UserProfile.prematureHistoryOptions,
              onChanged: (value) => setState(() => _prematureHistory = value),
            ),
            const SizedBox(height: 10),
            _InfoDropdown(
              label: 'Riwayat kehamilan ganda',
              description:
                  'Pernah/tidak pernah hamil kembar (dua atau lebih janin).',
              value: _multiplePregnancyHistory,
              options: UserProfile.multiplePregnancyHistoryOptions,
              onChanged: (value) =>
                  setState(() => _multiplePregnancyHistory = value),
            ),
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
    );
  }
}

class _InfoDropdown extends StatelessWidget {
  const _InfoDropdown({
    required this.label,
    required this.description,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String description;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 6),
            Tooltip(
              message: description,
              child: const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
          items: options
              .map(
                (item) =>
                    DropdownMenuItem<String>(value: item, child: Text(item)),
              )
              .toList(),
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ],
    );
  }
}
