import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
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
  DateTime? _birthDate;
  bool _isLoading = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _birthDateError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1990),
      firstDate: DateTime(1940),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 17)),
      helpText: 'Pilih Tanggal Lahir',
    );
    if (picked != null) setState(() { _birthDate = picked; _birthDateError = null; });
  }

  Future<void> _handleRegister() async {
    setState(() {
      _nameError = _nameController.text.trim().isEmpty ? 'Nama harus diisi' : null;
      _emailError = AppTextField.validateEmail(_emailController.text.trim());
      _passwordError = AppPasswordField.validatePassword(_passwordController.text);
      _birthDateError = _birthDate == null ? 'Tanggal lahir harus diisi' : null;
    });
    if (_nameError != null || _emailError != null || _passwordError != null || _birthDateError != null) return;

    setState(() => _isLoading = true);

    final result = await AppScope.read(context).register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      birthDate: _birthDate,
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
                      Image.asset('assets/img/app-logo.png', width: 92, height: 92),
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
                      // Tanggal lahir picker
                      GestureDetector(
                        onTap: _pickBirthDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(
                              color: _birthDateError != null ? AppColors.danger : AppColors.border,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(right: 12),
                                child: Icon(Icons.cake_outlined, color: AppColors.textMuted),
                              ),
                              Expanded(
                                child: Text(
                                  _birthDate != null
                                      ? DateFormat('dd MMMM yyyy', 'id').format(_birthDate!)
                                      : 'Tanggal Lahir Orang Tua',
                                  style: TextStyle(
                                    color: _birthDate != null ? AppColors.textPrimary : AppColors.textMuted,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.textMuted),
                            ],
                          ),
                        ),
                      ),
                      if (_birthDateError != null) ...[
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: Text(_birthDateError!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                          ),
                        ),
                      ],
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _handleRegister,
                        child: _isLoading
                            ? const SizedBox(
                                height: 20, width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text('Daftar'),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Sudah punya akun?', style: TextStyle(color: AppColors.textSecondary)),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: const Text('Masuk', style: TextStyle(color: AppColors.primary500)),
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
