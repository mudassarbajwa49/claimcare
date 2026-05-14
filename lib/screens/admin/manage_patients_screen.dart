// lib/screens/admin/manage_patients_screen.dart
import 'package:flutter/material.dart';
import '../../services/user_service.dart';
import '../../models/patient_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/loading_widget.dart';

class ManagePatientsScreen extends StatefulWidget {
  const ManagePatientsScreen({super.key});
  @override
  State<ManagePatientsScreen> createState() => _ManagePatientsScreenState();
}

class _ManagePatientsScreenState extends State<ManagePatientsScreen> {
  final UserService _userService = UserService();
  List<PatientModel> _patients = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPatients();
  }

  Future<void> _loadPatients() async {
    setState(() => _loading = true);
    final pts = await _userService.getAllPatients();
    if (mounted) {
      setState(() {
        _patients = pts;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manage Patients'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const LoadingWidget(message: 'Loading patients...')
          : _patients.isEmpty
              ? const EmptyStateWidget(message: 'No patients found', icon: Icons.person_off)
              : RefreshIndicator(
                  onRefresh: _loadPatients,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _patients.length,
                    itemBuilder: (context, index) {
                      final pt = _patients[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.primarySurface,
                            child: Icon(Icons.person, color: AppColors.primary),
                          ),
                          title: Text(pt.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(pt.email),
                              Text('CNIC: ${pt.cnic} | Phone: ${pt.phone}', style: const TextStyle(fontSize: 12)),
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
