// lib/screens/admin/manage_hospitals_screen.dart
import 'package:flutter/material.dart';
import '../../services/user_service.dart';
import '../../models/hospital_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/loading_widget.dart';

class ManageHospitalsScreen extends StatefulWidget {
  const ManageHospitalsScreen({super.key});
  @override
  State<ManageHospitalsScreen> createState() => _ManageHospitalsScreenState();
}

class _ManageHospitalsScreenState extends State<ManageHospitalsScreen> {
  final UserService _userService = UserService();
  List<HospitalModel> _hospitals = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHospitals();
  }

  Future<void> _loadHospitals() async {
    setState(() => _loading = true);
    final hsps = await _userService.getAllHospitals();
    if (mounted) {
      setState(() {
        _hospitals = hsps;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manage Hospitals'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const LoadingWidget(message: 'Loading hospitals...')
          : _hospitals.isEmpty
              ? const EmptyStateWidget(message: 'No hospitals found', icon: Icons.local_hospital_outlined)
              : RefreshIndicator(
                  onRefresh: _loadHospitals,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _hospitals.length,
                    itemBuilder: (context, index) {
                      final hsp = _hospitals[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.primarySurface,
                            child: Icon(Icons.local_hospital, color: AppColors.primary),
                          ),
                          title: Text(hsp.hospitalName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(hsp.email),
                              Text('Address: ${hsp.address}', style: const TextStyle(fontSize: 12)),
                              Text('Doctor: ${hsp.doctorOrStaffName}', style: const TextStyle(fontSize: 12)),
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
