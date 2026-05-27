import 'package:flutter/material.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../data/models/user_profile.dart';
import '../../../shared/presentation/widgets/app_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _ageController = TextEditingController();
  String _parity = UserProfile.parityOptions.first;
  String _pregnancyInterval = UserProfile.pregnancyIntervalOptions.first;
  String _prematureHistory = UserProfile.prematureHistoryOptions.first;
  String _multiplePregnancyHistory =
      UserProfile.multiplePregnancyHistoryOptions.first;
  bool _isLoading = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _ageError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    setState(() {
      _nameError = _nameController.text.trim().isEmpty
          ? 'Nama harus diisi'
          : null;
      _emailError = AppTextField.validateEmail(_emailController.text.trim());
      _passwordError = AppPasswordField.validatePassword(
        _passwordController.text,
      );
      final age = int.tryParse(_ageController.text.trim());
      _ageError = (age == null || age < 10 || age > 80)
          ? 'Usia harus diisi (10-80 tahun)'
          : null;
    });
    if (_nameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _ageError != null) {
      return;
    }

    setState(() => _isLoading = true);

    final result = await AppScope.read(context).register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      ageYears: int.parse(_ageController.text.trim()),
      parity: _parity,
      pregnancyInterval: _pregnancyInterval,
      prematureHistory: _prematureHistory,
      multiplePregnancyHistory: _multiplePregnancyHistory,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!result.isSuccess) {
      await AppFeedback.showError(context, result.message);
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Akun'),
        leading: const BackButton(),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFEAF7F5)],
          ),
        ),
        child: SafeArea(
          top: false,
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const Spacer(flex: 1),
                      Image.asset(
                        'assets/img/app-logo.png',
                        width: 92,
                        height: 92,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Buat Akun Baru',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Daftarkan diri Anda untuk mulai memantau perkembangan bayi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 48),
                      AppTextField(
                        controller: _nameController,
                        labelText: 'Nama Lengkap',
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(left: 16, right: 12),
                          child: Icon(Icons.person_outline),
                        ),
                        errorText: _nameError,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _emailController,
                        labelText: 'Email',
                        hintText: 'contoh@email.com',
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(left: 16, right: 12),
                          child: Icon(Icons.email_outlined),
                        ),
                        type: AppTextFieldType.email,
                        errorText: _emailError,
                      ),
                      const SizedBox(height: 16),
                      AppPasswordField(
                        controller: _passwordController,
                        labelText: 'Password',
                        errorText: _passwordError,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _ageController,
                        labelText: 'Usia Ibu/Orang Tua (tahun)',
                        hintText: 'Contoh: 27',
                        keyboardType: TextInputType.number,
                        errorText: _ageError,
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(left: 16, right: 12),
                          child: Icon(Icons.cake_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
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
                        onChanged: (value) =>
                            setState(() => _pregnancyInterval = value),
                      ),
                      const SizedBox(height: 10),
                      _InfoDropdown(
                        label: 'Riwayat prematur',
                        description:
                            'Pernah/tidak pernah melahirkan bayi prematur.',
                        value: _prematureHistory,
                        options: UserProfile.prematureHistoryOptions,
                        onChanged: (value) =>
                            setState(() => _prematureHistory = value),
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
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _handleRegister,
                        child: _isLoading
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
                            : const Text('Daftar'),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Sudah punya akun?',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: const Text(
                              'Masuk',
                              style: TextStyle(color: AppColors.primary500),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(flex: 3),
                    ],
                  ),
                ),
              ),
            ],
          ),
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
