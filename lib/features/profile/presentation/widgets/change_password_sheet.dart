import 'package:flutter/material.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../shared/presentation/widgets/app_text_field.dart';

class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({super.key});

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  String? _newPassError;
  String? _confirmPassError;
  bool _saving = false;

  @override
  void dispose() {
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final newErr = AppPasswordField.validatePassword(_newPassCtrl.text);
    final confirmErr = _confirmPassCtrl.text != _newPassCtrl.text
        ? 'Konfirmasi password tidak cocok'
        : null;
    setState(() {
      _newPassError = newErr;
      _confirmPassError = confirmErr;
    });
    if (newErr != null || confirmErr != null) return;

    setState(() => _saving = true);
    final result = await AppScope.read(context).updatePassword(
      newPassword: _newPassCtrl.text,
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
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Ganti Password', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            AppPasswordField(
              controller: _newPassCtrl,
              labelText: 'Password Baru',
              errorText: _newPassError,
            ),
            const SizedBox(height: AppSpacing.md),
            AppPasswordField(
              controller: _confirmPassCtrl,
              labelText: 'Konfirmasi Password Baru',
              errorText: _confirmPassError,
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                    : const Text('Ganti Password'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
