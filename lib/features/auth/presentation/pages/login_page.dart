import 'package:flutter/material.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../services/upload_notification_service.dart';
import '../../../shared/presentation/widgets/app_text_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() {
      _emailError = AppTextField.validateEmail(_emailController.text.trim());
      _passwordError = AppPasswordField.validatePassword(
        _passwordController.text,
      );
    });
    if (_emailError != null || _passwordError != null) return;

    setState(() => _isLoading = true);

    final result = await AppScope.read(
      context,
    ).login(_emailController.text, _passwordController.text);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!result.isSuccess) {
      UploadNotificationService.instance.showError(result.message);
      return;
    }
    UploadNotificationService.instance.showSuccess('Berhasil masuk. Selamat datang!');
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                  child: Column(
                    children: [
                      const Spacer(flex: 2),
                      Image.asset(
                        'assets/img/app-logo.png',
                        width: 92,
                        height: 92,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Selamat Datang',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Masuk untuk memantau perkembangan bayi Anda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 48),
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
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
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
                            : const Text('Masuk'),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Belum punya akun?',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => Navigator.of(
                              context,
                            ).push(AppRouter.buildRegisterRoute()),
                            child: const Text(
                              'Daftar sekarang',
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
