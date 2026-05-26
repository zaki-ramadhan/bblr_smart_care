import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key, this.onNavigateToUsers});

  final VoidCallback? onNavigateToUsers;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  // Static cache survives tab switches
  static int? _cachedParents;
  static int? _cachedVideos;

  int _totalParents = 0;
  int _totalVideos = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (_cachedParents != null && _cachedVideos != null) {
      _totalParents = _cachedParents!;
      _totalVideos = _cachedVideos!;
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        FirebaseFirestore.instance.collection('users').get(),
        FirebaseFirestore.instance.collection('education_videos').get(),
      ]);
      int parents = 0;
      for (final doc in results[0].docs) {
        final role = doc.data()['role'] as String? ?? 'Orang Tua';
        if (role != 'Admin') parents++;
      }
      _cachedParents = parents;
      _cachedVideos = results[1].size;
      if (mounted) setState(() {
        _totalParents = parents;
        _totalVideos = results[1].size;
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = AppScope.watch(context).userProfile.name;
    final firstName = name.split(' ').first;

    return AppShellScaffold(
      currentTab: AppTab.home,
      title: 'Dashboard',
      subtitle: 'Selamat datang, $firstName. Kelola konten dan pantau pengguna.',
      showAlertAction: false,
      appBarAction: _loading
          ? const Padding(
              padding: EdgeInsets.only(right: 10),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _load,
              tooltip: 'Muat ulang',
            ),
      body: _loading
          ? const Center(heightFactor: 6, child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.family_restroom_rounded,
                        label: 'Orang\nTua',
                        value: '$_totalParents',
                        iconColor: AppColors.success,
                        iconBg: const Color(0xFFEAF7F0),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.video_library_rounded,
                        label: 'Video\nEdukasi',
                        value: '$_totalVideos',
                        iconColor: AppColors.primary600,
                        iconBg: AppColors.primary50,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Kelola Konten',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                _ActionTile(
                  icon: Icons.video_library_rounded,
                  iconColor: AppColors.primary600,
                  iconBg: AppColors.primary50,
                  title: 'Manajemen Edukasi Digital',
                  subtitle: 'Tambah, edit, dan hapus video edukasi.',
                  onTap: () =>
                      Navigator.of(context).pushNamed('/admin/education'),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ActionTile(
                  icon: Icons.people_alt_rounded,
                  iconColor: AppColors.info,
                  iconBg: const Color(0xFFEEF3FE),
                  title: 'Daftar Pengguna',
                  subtitle: 'Pantau semua akun orang tua yang terdaftar.',
                  onTap: widget.onNavigateToUsers ?? () {},
                ),
              ],
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    required this.iconBg,
  });

  final IconData icon;
  final String label, value;
  final Color iconColor, iconBg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(value,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AppColors.textPrimary,
                  )),
          const SizedBox(height: 2),
          Text(label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                    height: 1.3,
                  )),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor, iconBg;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            )),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            )),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
