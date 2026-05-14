// lib/screens/admin/manage_insurance_staff_screen.dart
import 'package:flutter/material.dart';
import '../../services/user_service.dart';
import '../../models/insurance_staff_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/loading_widget.dart';

class ManageInsuranceStaffScreen extends StatefulWidget {
  const ManageInsuranceStaffScreen({super.key});
  @override
  State<ManageInsuranceStaffScreen> createState() => _ManageInsuranceStaffScreenState();
}

class _ManageInsuranceStaffScreenState extends State<ManageInsuranceStaffScreen> {
  final UserService _userService = UserService();
  List<InsuranceStaffModel> _staff = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    setState(() => _loading = true);
    final sts = await _userService.getAllInsuranceStaff();
    if (mounted) {
      setState(() {
        _staff = sts;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manage Insurance Staff'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const LoadingWidget(message: 'Loading insurance staff...')
          : _staff.isEmpty
              ? const EmptyStateWidget(message: 'No insurance staff found', icon: Icons.badge_outlined)
              : RefreshIndicator(
                  onRefresh: _loadStaff,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _staff.length,
                    itemBuilder: (context, index) {
                      final s = _staff[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.primarySurface,
                            child: Icon(Icons.badge, color: AppColors.primary),
                          ),
                          title: Text(s.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.email),
                              Text('Department: ${s.department}', style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
