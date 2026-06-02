// lib/screens/admin/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/admin_provider.dart';
import '../../providers/claim_provider.dart';
import '../../providers/notification_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/dashboard_card.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/notification_badge.dart';
import '../../core/widgets/notification_listener_wrapper.dart';
import '../../app/routes.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, int> _userCounts = {};
  Map<String, int> _claimStats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final adminProvider = context.read<AdminProvider>();
    final claimProvider = context.read<ClaimProvider>();
    await Future.wait([
      adminProvider.loadDashboardCounts(),
      claimProvider.loadAdminStats(),
    ]);
    if (mounted) {
      setState(() {
        _userCounts = adminProvider.dashboardCounts;
        _claimStats = claimProvider.stats;
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.aiChat),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.auto_awesome, size: 20),
        label: const Text('AI Help', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 4,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: NotificationListenerWrapper(
        child: RefreshIndicator(
        onRefresh: _loadData,
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 160,
              pinned: true,
              backgroundColor: AppColors.primary,
              actions: [
                NotificationBadge(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.adminNotifications),
                ),
                IconButton(
                  icon: const Icon(Icons.account_circle, color: Colors.white),
                  tooltip: 'My Profile',
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.adminProfile),
                ),
                IconButton(
                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                  onPressed: _logout,
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.pushNamed(context, AppRoutes.adminProfile),
                                child: CircleAvatar(
                                  radius: 26,
                                  backgroundColor: Colors.white24,
                                  child: Text(
                                    (user?.fullName.isNotEmpty == true)
                                        ? user!.fullName[0].toUpperCase()
                                        : 'A',
                                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Admin Dashboard',
                                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                                  Text(user?.fullName ?? 'Admin',
                                      style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                                  const Text('Tap avatar to view profile',
                                      style: TextStyle(color: Colors.white38, fontSize: 10)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(DateFormatter.formatDate(DateTime.now()),
                              style: const TextStyle(color: Colors.white60, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _loading
                  ? const Padding(padding: EdgeInsets.only(top: 80), child: LoadingWidget(message: 'Loading dashboard...'))
                  : _buildBody(),
            ),
          ],
        ),
      ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, -4)),
            ],
          ),
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.createUser),
              icon: const Icon(Icons.person_add_rounded, color: Colors.white),
              label: const Text('Create New User',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Stats
          _sectionTitle('User Management', Icons.people_outline),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
            children: [
              DashboardCard(
                title: 'Total Users',
                value: '${_userCounts['totalUsers'] ?? 0}',
                icon: Icons.people_rounded,
                color: AppColors.primary,
                onTap: () => Navigator.pushNamed(context, AppRoutes.manageUsers),
              ),
              DashboardCard(
                title: 'Patients',
                value: '${_userCounts['patients'] ?? 0}',
                icon: Icons.personal_injury_outlined,
                color: AppColors.info,
                onTap: () => Navigator.pushNamed(context, AppRoutes.managePatients),
              ),
              DashboardCard(
                title: 'Hospitals',
                value: '${_userCounts['hospitals'] ?? 0}',
                icon: Icons.local_hospital_outlined,
                color: AppColors.success,
                onTap: () => Navigator.pushNamed(context, AppRoutes.manageHospitals),
              ),
              DashboardCard(
                title: 'Insurance Staff',
                value: '${_userCounts['insuranceStaff'] ?? 0}',
                icon: Icons.verified_user_outlined,
                color: AppColors.purple,
                onTap: () => Navigator.pushNamed(context, AppRoutes.manageInsuranceStaff),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Claim Stats
          _sectionTitle('Claims Overview', Icons.assignment_outlined),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
            children: [
              DashboardCard(
                title: 'Total Claims',
                value: '${_claimStats['total'] ?? 0}',
                icon: Icons.folder_outlined,
                color: AppColors.primary,
                onTap: () => Navigator.pushNamed(context, AppRoutes.allClaims),
              ),
              DashboardCard(
                title: 'Pending',
                value: '${_claimStats['pending'] ?? 0}',
                icon: Icons.hourglass_empty_rounded,
                color: AppColors.warning,
              ),
              DashboardCard(
                title: 'Approved',
                value: '${_claimStats['approved'] ?? 0}',
                icon: Icons.check_circle_outline,
                color: AppColors.success,
              ),
              DashboardCard(
                title: 'Paid',
                value: '${_claimStats['paid'] ?? 0}',
                icon: Icons.payments_outlined,
                color: AppColors.statusPaid,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Quick Actions
          _sectionTitle('Quick Actions', Icons.flash_on_outlined),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.9,
            children: [
              QuickActionCard(
                label: 'Create User',
                icon: Icons.person_add_outlined,
                color: AppColors.primary,
                onTap: () => Navigator.pushNamed(context, AppRoutes.createUser),
              ),
              QuickActionCard(
                label: 'All Claims',
                icon: Icons.list_alt_outlined,
                color: AppColors.info,
                onTap: () => Navigator.pushNamed(context, AppRoutes.allClaims),
              ),
              QuickActionCard(
                label: 'Reports',
                icon: Icons.bar_chart_outlined,
                color: AppColors.success,
                onTap: () => Navigator.pushNamed(context, AppRoutes.reports),
              ),
              QuickActionCard(
                label: 'Activity Logs',
                icon: Icons.history_outlined,
                color: AppColors.warning,
                onTap: () => Navigator.pushNamed(context, AppRoutes.activityLogs),
              ),
              QuickActionCard(
                label: 'Manage Users',
                icon: Icons.manage_accounts_outlined,
                color: AppColors.purple,
                onTap: () => Navigator.pushNamed(context, AppRoutes.manageUsers),
              ),
              QuickActionCard(
                label: 'My Profile',
                icon: Icons.person_outline,
                color: AppColors.primaryLight,
                onTap: () => Navigator.pushNamed(context, AppRoutes.adminProfile),
              ),
            ],
          ),
          const SizedBox(height: 100), // extra space so last card clears the bottom bar
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
      ],
    );
  }
}
