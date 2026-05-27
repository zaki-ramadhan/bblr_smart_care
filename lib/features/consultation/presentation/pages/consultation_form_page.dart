import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/consultation_report.dart';
import '../../../../data/repositories/consultation_repository.dart';
import '../../../../services/cloudinary_service.dart';
import '../../../../services/upload_notification_service.dart';

class ConsultationFormPage extends StatefulWidget {
  const ConsultationFormPage({super.key, required this.repo});

  final ConsultationRepository repo;

  @override
  State<ConsultationFormPage> createState() => _ConsultationFormPageState();
}

class _ConsultationFormPageState extends State<ConsultationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _topicCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _cloudinary = CloudinaryService();
  final _picker = ImagePicker();

  DateTime? _consultDate;
  final List<File> _photos = [];
  String? _dateError;

  @override
  void dispose() {
    _topicCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _consultDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Tanggal Konsultasi',
    );
    if (picked != null) setState(() { _consultDate = picked; _dateError = null; });
  }

  Future<void> _pickPhoto() async {
    if (_photos.length >= ConsultationReport.maxPhotos) return;
    final source = await _showSourceDialog();
    if (source == null) return;

    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;

    final file = File(picked.path);
    final filename = picked.name;

    if (!ConsultationReport.isValidImageExtension(filename)) {
      _showError('Format foto tidak didukung. Gunakan: ${ConsultationReport.allowedImageExtensions.join(', ')}.');
      return;
    }
    final size = await file.length();
    if (size > ConsultationReport.maxImageSizeBytes) {
      _showError('Ukuran foto melebihi 5 MB. Kompres foto terlebih dahulu.');
      return;
    }
    setState(() => _photos.add(file));
  }

  Future<ImageSource?> _showSourceDialog() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: AppColors.primary600),
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AppColors.primary600),
              title: const Text('Galeri'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final dateErr = _consultDate == null ? 'Tanggal konsultasi harus diisi.' : null;
    setState(() => _dateError = dateErr);
    if (!_formKey.currentState!.validate() || dateErr != null) return;

    final controller = AppScope.read(context);
    final user = controller.userProfile;
    final baby = controller.baby;

    if (baby == null || baby.name.isEmpty) {
      _showError('Data bayi belum tersedia.');
      return;
    }

    // Snapshot data sebelum async gap
    final topic = _topicCtrl.text.trim();
    final notes = _notesCtrl.text.trim();
    final consultDate = _consultDate!;
    final photos = List<File>.from(_photos);
    final repo = widget.repo;

    Navigator.of(context).pop();

    final notif = UploadNotificationService.instance;
    notif.showLoading(photos.isNotEmpty ? 'Mengupload foto dan menyimpan laporan...' : 'Menyimpan laporan...');

    try {
      // Upload semua foto dulu
      final photoUrls = <String>[];
      for (final photo in photos) {
        final url = await _cloudinary.uploadImage(photo);
        photoUrls.add(url);
      }

      final now = DateTime.now();
      final report = ConsultationReport(
        id: 'consult-${now.millisecondsSinceEpoch}',
        babyId: baby.id,
        userId: FirebaseAuth.instance.currentUser?.uid ?? user.email,
        userName: user.name,
        babyName: baby.name,
        consultDate: consultDate,
        topic: topic,
        notes: notes,
        photoUrls: photoUrls,
        createdAt: now,
      );

      await repo.add(report);
      notif.showSuccess('Laporan konsultasi berhasil disimpan.');
    } on ImageUploadException catch (e) {
      notif.showError(e.message);
    } catch (_) {
      notif.showError('Gagal menyimpan laporan. Periksa koneksi internet Anda.');
    }
  }

  void _showError(String msg) =>
      UploadNotificationService.instance.showError(msg);

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottom + 24),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            const SizedBox(height: 12),
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            // Header
            Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: AppColors.primary50, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.add_comment_rounded, size: 20, color: AppColors.primary600),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tambah Laporan Konsultasi', style: Theme.of(context).textTheme.titleMedium),
                      Text('Isi detail hasil konsultasi Anda.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted)),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.close_rounded, color: AppColors.textMuted), onPressed: () => Navigator.of(context).pop()),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Tanggal konsultasi
            const _Label('Tanggal Konsultasi'),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _dateError != null ? AppColors.danger : AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.textMuted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _consultDate != null
                            ? DateFormat('dd MMMM yyyy', 'id').format(_consultDate!)
                            : 'Pilih tanggal konsultasi',
                        style: TextStyle(color: _consultDate != null ? AppColors.textPrimary : AppColors.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_dateError != null) ...[
              const SizedBox(height: 4),
              Text(_dateError!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
            ],
            const SizedBox(height: AppSpacing.md),

            // Topik
            const _Label('Topik / Keluhan'),
            TextFormField(
              controller: _topicCtrl,
              maxLines: 2,
              decoration: _inputDeco('Contoh: Berat badan bayi tidak naik selama 2 minggu'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Topik tidak boleh kosong.';
                if (v.trim().length < ConsultationReport.minTopicLength) {
                  return 'Topik minimal ${ConsultationReport.minTopicLength} karakter.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Catatan
            const _Label('Catatan Hasil Konsultasi (opsional)'),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: _inputDeco('Tuliskan saran atau hasil dari konsultasi...'),
            ),
            const SizedBox(height: AppSpacing.md),

            // Foto bukti
            Row(
              children: [
                const Expanded(child: _Label('Foto Bukti (maks. 3)')),
                Text('${_photos.length}/${ConsultationReport.maxPhotos}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 90,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ..._photos.asMap().entries.map((e) => _PhotoThumb(
                    file: e.value,
                    onRemove: () => setState(() => _photos.removeAt(e.key)),
                  )),
                  if (_photos.length < ConsultationReport.maxPhotos)
                    _AddPhotoButton(onTap: _pickPhoto),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            ElevatedButton(
              onPressed: _submit,
              child: const Text('Simpan Laporan'),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: AppColors.background,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary500, width: 1.5)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.danger)),
    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.danger, width: 1.5)),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
  );
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.file, required this.onRemove});
  final File file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90, height: 90,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.file(file, fit: BoxFit.cover),
          Positioned(
            top: 4, right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 22, height: 22,
                decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPhotoButton extends StatelessWidget {
  const _AddPhotoButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 90, height: 90,
        decoration: BoxDecoration(
          color: AppColors.primary50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.primary500, style: BorderStyle.solid),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_rounded, color: AppColors.primary500, size: 28),
            SizedBox(height: 4),
            Text('Tambah', style: TextStyle(fontSize: 11, color: AppColors.primary600)),
          ],
        ),
      ),
    );
  }
}
