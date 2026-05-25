import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../../../../core/widgets/app_surface_card.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  List<_UserRow> _users = [];
  List<_UserRow> _filtered = [];
  bool _loading = true;
  String? _error;
  final _search = TextEditingController();
  String _filterRole = 'Semua';

  @override
  void initState() {
    super.initState();
    _load();
    _search.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .orderBy('createdAt', descending: true)
          .get();
      if (mounted) {
        _users = snap.docs.map((doc) {
          final d = doc.data();
          return _UserRow(
            uid: doc.id,
            name: d['name'] as String? ?? '-',
            email: d['email'] as String? ?? '-',
            phone: d['phone'] as String? ?? '',
            role: d['role'] as String? ?? 'Orang Tua',
          );
        }).toList();
        _applyFilter();
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Gagal memuat data pengguna.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilter() {
    final q = _search.text.toLowerCase();
    setState(() {
      _filtered = _users.where((u) {
        final matchRole = _filterRole == 'Semua' || u.role == _filterRole;
        final matchQ = q.isEmpty ||
            u.name.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q);
        return matchRole && matchQ;
      }).toList();
    });
  }

  void _setFilter(String role) {
    setState(() => _filterRole = role);
    _applyFilter();
  }

  @override
  Widget build(BuildContext context) {
    return AppShellScaffold(
      currentTab: AppTab.profile,
      title: 'Pengguna',
      subtitle: 'Daftar semua akun yang terdaftar.',
      appBarAction: IconButton(
        icon: const Icon(Icons.refresh_rounded),
        onPressed: _load,
        tooltip: 'Muat ulang',
      ),
      body: _loading
          ? const Center(heightFactor: 6, child: CircularProgressIndicator())
          : _error != null
              ? _ErrorState(message: _error!, onRetry: _load)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SearchField(controller: _search),
                    const SizedBox(height: AppSpacing.sm),
                    _FilterRow(selected: _filterRole, onSelect: _setFilter),
                    const SizedBox(height: AppSpacing.md),
                    if (_filtered.isEmpty)
                      const _EmptyState()
                    else ...[
                      Text(
                        '${_filtered.length} pengguna',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppSurfaceCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (int i = 0; i < _filtered.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              _UserTile(user: _filtered[i]),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: 'Cari nama atau email...',
        hintStyle:
            const TextStyle(color: AppColors.textMuted, fontSize: 14),
        prefixIcon: const Icon(Icons.search_rounded,
            color: AppColors.textMuted, size: 20),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.primary500, width: 1.5),
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.selected, required this.onSelect});
  final String selected;
  final ValueChanged<String> onSelect;

  static const _options = ['Semua', 'Orang Tua', 'Admin'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _options.map((opt) {
        final active = selected == opt;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: GestureDetector(
            onTap: () => onSelect(opt),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: active ? AppColors.primary500 : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? AppColors.primary500 : AppColors.border,
                ),
              ),
              child: Text(
                opt,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({required this.user});
  final _UserRow user;

  @override
  Widget build(BuildContext context) {
    final isAdmin = user.role == 'Admin';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: AppColors.primary700,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        )),
                const SizedBox(height: 2),
                Text(user.email,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        )),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isAdmin
                  ? const Color(0xFFEEF3FE)
                  : AppColors.primary100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              user.role,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isAdmin ? AppColors.info : AppColors.primary700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary50,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_search_rounded,
                size: 36, color: AppColors.primary500),
          ),
          const SizedBox(height: 12),
          const Text('Tidak ada pengguna ditemukan.',
              style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded,
              size: 48, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(message,
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Coba Lagi')),
        ],
      ),
    );
  }
}

class _UserRow {
  const _UserRow({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  final String uid, name, email, phone, role;
}
