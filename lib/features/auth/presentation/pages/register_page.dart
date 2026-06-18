import 'package:flutter/material.dart';
import '../../../../application/app_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../services/upload_notification_service.dart';
import '../../../shared/presentation/widgets/app_info_number_field.dart';
import '../../../shared/presentation/widgets/app_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _ageController = TextEditingController();
  final _parityController = TextEditingController();
  final _pregnancyIntervalController = TextEditingController();
  final _prematureHistoryController = TextEditingController();
  final _multiplePregnancyHistoryController = TextEditingController();
  bool _isLoading = false;
  String? _nameError;
  String? _usernameError;
  String? _passwordError;
  String? _ageError;
  String? _parityError;
  String? _pregnancyIntervalError;
  String? _prematureHistoryError;
  String? _multiplePregnancyHistoryError;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _ageController.dispose();
    _parityController.dispose();
    _pregnancyIntervalController.dispose();
    _prematureHistoryController.dispose();
    _multiplePregnancyHistoryController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    setState(() {
      _nameError = _nameController.text.trim().isEmpty
          ? 'Nama harus diisi'
          : null;
      
      final usernameText = _usernameController.text.trim();
      if (usernameText.isEmpty) {
        _usernameError = 'Username harus diisi';
      } else if (usernameText.length < 3) {
        _usernameError = 'Username minimal 3 karakter';
      } else if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(usernameText)) {
        _usernameError = 'Username hanya boleh huruf, angka, dan underscore (_)';
      } else {
        _usernameError = null;
      }

      _passwordError = AppPasswordField.validatePassword(
        _passwordController.text,
      );
      final age = int.tryParse(_ageController.text.trim());
      _ageError = (age == null || age < 10 || age > 80)
          ? 'Usia harus diisi (10-80 tahun)'
          : null;
      _parityError = AppInfoNumberField.validateOptionalWholeNumber(
        _parityController.text,
        fieldLabel: 'Paritas',
        max: 20,
      );
      _pregnancyIntervalError = AppInfoNumberField.validateOptionalWholeNumber(
        _pregnancyIntervalController.text,
        fieldLabel: 'Jarak kehamilan',
        max: 240,
      );
      _prematureHistoryError = AppInfoNumberField.validateOptionalWholeNumber(
        _prematureHistoryController.text,
        fieldLabel: 'Riwayat prematur',
        max: 20,
      );
      _multiplePregnancyHistoryError =
          AppInfoNumberField.validateOptionalWholeNumber(
            _multiplePregnancyHistoryController.text,
            fieldLabel: 'Riwayat kehamilan ganda',
            max: 20,
          );
    });
    if (_nameError != null ||
        _usernameError != null ||
        _passwordError != null ||
        _ageError != null ||
        _parityError != null ||
        _pregnancyIntervalError != null ||
        _prematureHistoryError != null ||
        _multiplePregnancyHistoryError != null) {
      return;
    }

    setState(() => _isLoading = true);

    final result = await AppScope.read(context).register(
      name: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      password: _passwordController.text,
      ageYears: int.parse(_ageController.text.trim()),
      parity: _parityController.text.trim(),
      pregnancyInterval: _pregnancyIntervalController.text.trim(),
      prematureHistory: _prematureHistoryController.text.trim(),
      multiplePregnancyHistory: _multiplePregnancyHistoryController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!result.isSuccess) {
      UploadNotificationService.instance.showError(result.message);
      return;
    }
    UploadNotificationService.instance.showSuccess('Registrasi berhasil. Selamat datang!');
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
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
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
                        controller: _usernameController,
                        labelText: 'Username',
                        hintText: 'Masukkan username (misal: bunda_aini)',
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(left: 16, right: 12),
                          child: Icon(Icons.person_outline),
                        ),
                        errorText: _usernameError,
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
                      AppInfoNumberField(
                        controller: _parityController,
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
                      const SizedBox(height: 16),
                      AppInfoNumberField(
                        controller: _pregnancyIntervalController,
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
                      const SizedBox(height: 16),
                      AppInfoNumberField(
                        controller: _prematureHistoryController,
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
                      const SizedBox(height: 16),
                      AppInfoNumberField(
                        controller: _multiplePregnancyHistoryController,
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
