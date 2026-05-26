import 'package:flutter/material.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../data/models/baby_profile.dart';
import '../../../shared/presentation/widgets/app_text_field.dart';

class EditBabySheet extends StatefulWidget {
  const EditBabySheet({super.key, this.existing});

  final BabyProfile? existing;

  @override
  State<EditBabySheet> createState() => _EditBabySheetState();
}

class _EditBabySheetState extends State<EditBabySheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ageDaysCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _minGainCtrl;
  late final TextEditingController _maxGainCtrl;

  String? _nameError;
  String? _ageDaysError;
  String? _weightError;
  bool _saving = false;

  bool get _isNew => widget.existing?.hasIdentity != true;

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    _nameCtrl = TextEditingController(text: b?.name ?? '');
    _ageDaysCtrl = TextEditingController(text: b != null && b.ageDays > 0 ? '${b.ageDays}' : '');
    _weightCtrl = TextEditingController();
    _minGainCtrl = TextEditingController(
      text: b != null && b.targetMinGainGram > 0 ? '${b.targetMinGainGram}' : '20',
    );
    _maxGainCtrl = TextEditingController(
      text: b != null && b.targetMaxGainGram > 0 ? '${b.targetMaxGainGram}' : '30',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageDaysCtrl.dispose();
    _weightCtrl.dispose();
    _minGainCtrl.dispose();
    _maxGainCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final nameErr = _nameCtrl.text.trim().isEmpty ? 'Nama bayi harus diisi' : null;
    final ageDaysErr = int.tryParse(_ageDaysCtrl.text.trim()) == null ? 'Usia harus berupa angka' : null;
    final weightErr = _isNew
        ? (int.tryParse(_weightCtrl.text.trim()) == null ? 'Berat badan harus berupa angka' : null)
        : null;

    setState(() {
      _nameError = nameErr;
      _ageDaysError = ageDaysErr;
      _weightError = weightErr;
    });
    if (nameErr != null || ageDaysErr != null || weightErr != null) return;

    final profile = BabyProfile(
      id: widget.existing?.id ?? '',
      name: _nameCtrl.text.trim(),
      ageDays: int.parse(_ageDaysCtrl.text.trim()),
      categoryLabel: 'BBLR',
      targetMinGainGram: int.tryParse(_minGainCtrl.text.trim()) ?? 20,
      targetMaxGainGram: int.tryParse(_maxGainCtrl.text.trim()) ?? 30,
    );

    setState(() => _saving = true);

    final controller = AppScope.read(context);
    final result = _isNew
        ? await controller.setupBaby(
            profile: profile,
            initialWeightGram: int.parse(_weightCtrl.text.trim()),
          )
        : await controller.saveBabyProfile(profile);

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
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              _isNew ? 'Tambah Data Bayi' : 'Edit Data Bayi',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _nameCtrl,
              labelText: 'Nama Bayi',
              prefixIcon: const Padding(
                padding: EdgeInsets.only(left: 16, right: 12),
                child: Icon(Icons.child_care_outlined),
              ),
              errorText: _nameError,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _ageDaysCtrl,
              labelText: 'Usia (hari)',
              prefixIcon: const Padding(
                padding: EdgeInsets.only(left: 16, right: 12),
                child: Icon(Icons.calendar_today_outlined),
              ),
              errorText: _ageDaysError,
            ),
            if (_isNew) ...[
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _weightCtrl,
                labelText: 'Berat Badan Saat Ini (gram)',
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(left: 16, right: 12),
                  child: Icon(Icons.monitor_weight_outlined),
                ),
                errorText: _weightError,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _minGainCtrl,
                    labelText: 'Target Min (gram/minggu)',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppTextField(
                    controller: _maxGainCtrl,
                    labelText: 'Target Max (gram/minggu)',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                    : const Text('Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
