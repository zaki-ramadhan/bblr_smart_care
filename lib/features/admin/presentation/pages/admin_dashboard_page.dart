import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../application/app_scope.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _totalUsers = 0;
  int _totalAdmins = 0;
  int _totalParents = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final snap = await FirebaseFirestore.instance.collection('users').get();
      int admins = 0, parents = 0;
      for (final doc in snap.docs) {
        final role = doc.data()['role'] as String? ?? 'Orang Tua';
        if (role == 'Admin') admins++; else parents++;
      }
      if (mounted) setState(() {
        _totalUsers = snap.size;
        _totalAdmins = admins;
        _totalParents = parents;
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.watch(context);
    final name = controller.userProfile.name;

    return AppShellScaffold(
      currentTab: AppTab.profile,
      title: 'Dashboard',
      subtitle: 'Selamat datang, ${name.split(' ').first}.',
      appBarAction: IconButton(
        icon: const Icon(Icons.refresh_rounded),
        onPressed: _load,
        tooltip: 'Muat ulang',
      ),
      body: _loading
          ? const Center(
              heightFactor: 6,
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Statistik Pengguna',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  AppSurfaceCard(
                    child: Column(
                      children: [
                        _StatRow(
                          icon: Icons.people_rounded,
                          label: 'Total Pengguna',
                          value: '$_totalUsers',
                          color: AppColors.primary600,
                        ),
                        const Divider(height: 24),
                        _StatRow(
                          icon: Icons.family_restroom_rounded,
                          label: 'Orang Tua',
                          value: '$_totalParents',
                          color: AppColors.success,
                        ),
                        const Divider(height: 24),
                        _StatRow(
                          icon: Icons.admin_panel_settings_rounded,
                          label: 'Admin',
                          value: '$_totalAdmins',
                          color: AppColors.info,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Kelola Konten',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  AppSurfaceCard(
                    child: Column(
                      children: [
                        _NavTile(
                          icon: Icons.video_library_rounded,
                          label: 'Manajemen Edukasi Digital',
                          onTap: () => Navigator.of(context)
                              .pushNamed('/admin/education'),
                        ),
                        const Divider(height: 1),
                        _NavTile(
                          icon: Icons.people_alt_rounded,
                          label: 'Daftar Pengguna',
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label, value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  )),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary700, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      )),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
