import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/models/baby_profile.dart';
import '../../../../data/models/consultation_report.dart';
import '../../../../data/models/user_profile.dart';
import '../../../../services/cloudinary_cache_manager.dart';
import '../../../../data/repositories/consultation_repository.dart';
import 'consultation_form_page.dart';

const _kPhone = '6285794001748';
const _kDokter = 'Ns. Nanang Saprudin, S.Kep., M.Kep.';
const _kPhoneDisplay = '+62 857-9400-1748';

class ConsultationPage extends StatefulWidget {
  const ConsultationPage({super.key});

  @override
  State<ConsultationPage> createState() => _ConsultationPageState();
}

class _ConsultationPageState extends State<ConsultationPage> {
  final _repo = ConsultationRepository();

  // Snapshot data dari AppScope diambil sekali di didChangeDependencies
  BabyProfile? _baby;
  UserProfile _user = const UserProfile.empty();

  List<ConsultationReport> _reports = [];
  bool _loading = true;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ambil data dari AppScope sekali — tidak pakai watch agar tidak trigger
    // rebuild loop dari luar
    final ctrl = AppScope.read(context);
    _baby = ctrl.baby;
    _user = ctrl.userProfile;
  }

  @override
  void initState() {
    super.initState();
    // Load setelah frame pertama agar context sudah siap
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool force = false}) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _repo.getMine(forceRefresh: force);
      if (!mounted) return;
      setState(() {
        _reports = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _openWhatsApp() async {
    final namaBayi = (_baby?.name.isNotEmpty ?? false) ? _baby!.name : '-';
    final namaOrtu = _user.name.isNotEmpty ? _user.name : '-';
    final usia = _user.age != null ? '${_user.age} tahun' : '-';
    final noHp = _user.phone.isNotEmpty ? _user.phone : '-';
    final text = Uri.encodeComponent(
      'Halo, saya ingin berkonsultasi mengenai kondisi bayi saya.\n\n'
      '*Identitas Orang Tua*\n'
      'Nama  : $namaOrtu\n'
      'Usia    : $usia\n'
      'No. HP : $noHp\n\n'
      '*Data Bayi*\n'
      'Nama Bayi : $namaBayi\n\n'
      'Mohon bantuannya. Terima kasih 🙏',
    );
    final uri = Uri.parse('https://wa.me/$_kPhone?text=$text');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _openForm() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ConsultationFormPage(repo: _repo),
    ).then((_) => _load(force: true));
  }

  @override
  Widget build(BuildContext context) {
    final hasBaby = _baby != null && _baby!.name.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Konsultasi'),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _load(force: true),
          ),
        ],
      ),
      floatingActionButton: hasBaby
          ? FloatingActionButton.extended(
              onPressed: _openForm,
              backgroundColor: AppColors.primary500,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Laporan'),
            )
          : null,
      body: _buildBody(hasBaby),
    );
  }

  Widget _buildBody(bool hasBaby) {
    // Belum punya bayi
    if (!hasBaby) {
      return _EmptyView(
        title: 'Data bayi belum ada',
        description:
            'Lengkapi data bayi terlebih dahulu sebelum melakukan konsultasi.',
        actionLabel: 'Lengkapi Data Bayi',
        onAction: () => Navigator.of(context).pop(),
      );
    }

    // Loading
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 56,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 16),
              const Text(
                'Gagal memuat data',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _error!,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => _load(force: true),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    // Konten utama
    return RefreshIndicator(
      onRefresh: () => _load(force: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // Kartu WhatsApp
          _WhatsAppCard(onTap: _openWhatsApp),
          const SizedBox(height: 24),

          // Header riwayat
          Row(
            children: [
              Expanded(
                child: Text(
                  'Riwayat Laporan',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary100,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  '${_reports.length} laporan',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.primary700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Empty state atau list
          if (_reports.isEmpty)
            _EmptyView(
              title: 'Belum ada laporan',
              description:
                  'Tambahkan laporan konsultasi setelah berkonsultasi dengan tenaga kesehatan.',
            )
          else
            ...List.generate(
              _reports.length,
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ReportCard(report: _reports[i]),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyView extends StatelessWidget {
  const _EmptyView({
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/img/empty-state-ui.png',
            height: 160,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.inbox_rounded,
              size: 80,
              color: AppColors.primary100,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── WhatsApp Card ─────────────────────────────────────────────────────────────

class _WhatsAppCard extends StatelessWidget {
  const _WhatsAppCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF25D366),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.chat_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Konsultasi via WhatsApp',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      _kDokter,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 1),
                    Text(
                      _kPhoneDisplay,
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white70,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Report Card ───────────────────────────────────────────────────────────────

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});
  final ConsultationReport report;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                DateFormat('dd MMMM yyyy', 'id').format(report.consultDate),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              const Spacer(),
              if (report.photoUrls.isNotEmpty)
                Row(
                  children: [
                    const Icon(
                      Icons.photo_outlined,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${report.photoUrls.length}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            report.topic,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          if (report.notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              report.notes,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (report.photoUrls.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: report.photoUrls.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: report.photoUrls[i],
                    cacheManager: CloudinaryCacheManager.instance,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      width: 64,
                      height: 64,
                      color: AppColors.primary50,
                    ),
                    errorWidget: (_, __, ___) => Container(
                      width: 64,
                      height: 64,
                      color: AppColors.border,
                      child: const Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
