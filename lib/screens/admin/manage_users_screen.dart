// lib/screens/admin/manage_users_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/admin_provider.dart';
import '../../models/user_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_status.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../core/utils/dialog_helper.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});
  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  String _searchQuery = '';
  String _filterRole = 'all';
  String _filterStatus = 'all';
  List<UserModel> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _loading = true);
    await context.read<AdminProvider>().loadAllUsers();
    if (mounted) {
      setState(() {
        _users = context.read<AdminProvider>().users;
        _loading = false;
      });
    }
  }

  List<UserModel> get _filtered {
    return _users.where((u) {
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          u.fullName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.phone.contains(q);
      final matchRole = _filterRole == 'all' || u.role == _filterRole;
      final matchStatus = _filterStatus == 'all' || u.status == _filterStatus;
      return matchSearch && matchRole && matchStatus;
    }).toList();
  }

  Future<void> _toggleBlock(UserModel user) async {
    final adminId = context.read<AuthProvider>().currentUser?.uid ?? '';
    final adminProvider = context.read<AdminProvider>();
    final isBlock = user.isActive;
    final confirmed = await DialogHelper.showConfirmation(
      context,
      title: isBlock ? 'Block User' : 'Activate User',
      message: isBlock
          ? 'Are you sure you want to block ${user.fullName}?'
          : 'Activate ${user.fullName}?',
      confirmText: isBlock ? 'Block' : 'Activate',
      isDangerous: isBlock,
    );
    if (confirmed == true) {
      if (isBlock) {
        await adminProvider.blockUser(adminId, user.uid, user.fullName);
        if (!mounted) return;
        SnackbarHelper.showSuccess(context, '${user.fullName} has been blocked.');
      } else {
        await adminProvider.activateUser(adminId, user.uid, user.fullName);
        if (!mounted) return;
        SnackbarHelper.showSuccess(context, '${user.fullName} has been activated.');
      }
      _loadUsers();
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active': return AppColors.success;
      case 'blocked': return AppColors.error;
      default: return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manage Users'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadUsers),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by name, email, or phone...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true, fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _filterRole,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true, fillColor: AppColors.background,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Roles')),
                          DropdownMenuItem(value: 'patient', child: Text('Patient')),
                          DropdownMenuItem(value: 'hospital', child: Text('Hospital')),
                          DropdownMenuItem(value: 'insurance', child: Text('Insurance')),
                          DropdownMenuItem(value: 'admin', child: Text('Admin')),
                        ],
                        onChanged: (v) => setState(() => _filterRole = v ?? 'all'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _filterStatus,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          filled: true, fillColor: AppColors.background,
                        ),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Status')),
                          DropdownMenuItem(value: 'active', child: Text('Active')),
                          DropdownMenuItem(value: 'pending', child: Text('Pending')),
                          DropdownMenuItem(value: 'blocked', child: Text('Blocked')),
                        ],
                        onChanged: (v) => setState(() => _filterStatus = v ?? 'all'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const LoadingWidget(message: 'Loading users...')
                : _filtered.isEmpty
                    ? const EmptyStateWidget(message: 'No users found.', icon: Icons.people_outline)
                    : RefreshIndicator(
                        onRefresh: _loadUsers,
                        color: AppColors.primary,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => _UserTile(
                            user: _filtered[i],
                            onToggleBlock: () => _toggleBlock(_filtered[i]),
                            statusColor: _statusColor(_filtered[i].status),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final UserModel user;
  final VoidCallback onToggleBlock;
  final Color statusColor;

  const _UserTile({required this.user, required this.onToggleBlock, required this.statusColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primarySurface,
          child: Text(
            user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        title: Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(UserRole.getDisplayName(user.role),
                      style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(user.status,
                      style: TextStyle(fontSize: 10, color: statusColor, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
          itemBuilder: (_) => [
            PopupMenuItem(
              onTap: onToggleBlock,
              child: Row(
                children: [
                  Icon(user.isActive ? Icons.block : Icons.check_circle_outline,
                      color: user.isActive ? AppColors.error : AppColors.success, size: 18),
                  const SizedBox(width: 8),
                  Text(user.isActive ? 'Block User' : 'Activate User'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
