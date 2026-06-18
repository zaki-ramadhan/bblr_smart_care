import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/navigation/app_tab.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell_scaffold.dart';
import '../widgets/admin_users_widgets.dart';
import 'admin_baby_detail_page.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  static List<_UserRow>? _cachedUsers;

  List<_UserRow> _users = [];
  List<_UserRow> _filtered = [];
  bool _loading = true;
  bool _searching = false;
  String? _error;
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _search.addListener(_onSearchChanged);
    if (_cachedUsers != null) {
      _users = _cachedUsers!;
      _loading = false;
      _applyFilter();
    } else {
      _load();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (!_searching) setState(() => _searching = true);

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _applyFilter();
      if (mounted) setState(() => _searching = false);
    });
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .orderBy('createdAt', descending: true)
          .get();
      if (mounted) {
        _users = snap.docs
            .map((doc) {
              final d = doc.data();
              return _UserRow(
                uid: doc.id,
                name: d['name'] as String? ?? '-',
                email: d['email'] as String? ?? '',
                username: d['username'] as String? ?? '',
                phone: d['phone'] as String? ?? '',
                role: d['role'] as String? ?? 'Orang Tua',
                createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
              );
            })
            .where((u) => u.role != 'Admin')
            .toList();
        _cachedUsers = _users;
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
      _filtered = q.isEmpty
          ? List.of(_users)
          : _users.where((u) {
              return u.name.toLowerCase().contains(q) ||
                  u.email.toLowerCase().contains(q) ||
                  u.username.toLowerCase().contains(q);
            }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppShellScaffold(
      currentTab: AppTab.home,
      title: 'Pengguna',
      subtitle: 'Daftar semua akun orang tua yang terdaftar.',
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
      body: _error != null
          ? UsersErrorState(message: _error!, onRetry: _load)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _search,
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau email...',
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppColors.textMuted, size: 20),
                    suffixIcon: _searching
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary500,
                              ),
                            ),
                          )
                        : _search.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded,
                                    size: 18, color: AppColors.textMuted),
                                onPressed: () => _search.clear(),
                              )
                            : null,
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
                      borderSide: const BorderSide(
                          color: AppColors.primary500, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                if (_loading)
                  const Center(
                    heightFactor: 4,
                    child: CircularProgressIndicator(),
                  )
                else if (_filtered.isEmpty)
                  const UsersEmptyState()
                else
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < _filtered.length; i++) ...[
                          if (i > 0) const Divider(height: 1, indent: 66),
                          UserTile(
                            name: _filtered[i].name,
                            email: _filtered[i].email.isNotEmpty
                                ? _filtered[i].email
                                : (_filtered[i].username.isNotEmpty ? '@${_filtered[i].username}' : '-'),
                            registeredAt: _filtered[i].createdAt,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => AdminBabyDetailPage(
                                    uid: _filtered[i].uid,
                                    userName: _filtered[i].name,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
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
    required this.username,
    required this.phone,
    required this.role,
    required this.createdAt,
  });
  final String uid, name, email, username, phone, role;
  final DateTime createdAt;
}
