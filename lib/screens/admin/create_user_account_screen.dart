// lib/screens/admin/create_user_account_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/admin_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_status.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/custom_dropdown.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/snackbar_helper.dart';

class CreateUserAccountScreen extends StatefulWidget {
  const CreateUserAccountScreen({super.key});
  @override
  State<CreateUserAccountScreen> createState() => _CreateUserAccountScreenState();
}

class _CreateUserAccountScreenState extends State<CreateUserAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  // Patient fields
  final _cnicCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _policyIdCtrl = TextEditingController();
  final _insuranceCompanyCtrl = TextEditingController();
  final _emergencyCtrl = TextEditingController();
  // Hospital fields
  final _hospitalNameCtrl = TextEditingController();
  final _doctorNameCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController();
  final _departmentCtrl = TextEditingController();
  final _hospitalAddressCtrl = TextEditingController();
  // Insurance fields
  final _companyNameCtrl = TextEditingController();
  final _staffCodeCtrl = TextEditingController();
  final _officeAddressCtrl = TextEditingController();

  String _selectedRole = UserRole.patient;
  String _selectedStatus = UserStatus.active;
  String? _selectedGender;
  bool _isLoading = false;

  @override
  void dispose() {
    for (final c in [_nameCtrl, _emailCtrl, _phoneCtrl, _passCtrl, _confirmPassCtrl,
        _cnicCtrl, _dobCtrl, _addressCtrl, _policyIdCtrl, _insuranceCompanyCtrl,
        _emergencyCtrl, _hospitalNameCtrl, _doctorNameCtrl, _licenseCtrl,
        _departmentCtrl, _hospitalAddressCtrl, _companyNameCtrl, _staffCodeCtrl,
        _officeAddressCtrl]) { c.dispose(); }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      SnackbarHelper.showError(context, 'Please fix the errors in the form before submitting.');
      return;
    }

    final user = context.read<AuthProvider>().currentUser;
    if (user == null || !user.isAdmin) {
      SnackbarHelper.showError(context, 'Access denied. Only admin can create user accounts.');
      return;
    }

    setState(() => _isLoading = true);

    Map<String, dynamic>? roleData;
    if (_selectedRole == UserRole.patient) {
      roleData = {
        'cnic': _cnicCtrl.text.trim(),
        'dob': _dobCtrl.text.trim(),
        'gender': _selectedGender,
        'address': _addressCtrl.text.trim(),
        'insurancePolicyId': _policyIdCtrl.text.trim(),
        'insuranceCompanyName': _insuranceCompanyCtrl.text.trim(),
        'emergencyContact': _emergencyCtrl.text.trim(),
      };
    } else if (_selectedRole == UserRole.hospital) {
      roleData = {
        'hospitalName': _hospitalNameCtrl.text.trim(),
        'doctorOrStaffName': _doctorNameCtrl.text.trim(),
        'licenseNumber': _licenseCtrl.text.trim(),
        'department': _departmentCtrl.text.trim(),
        'address': _hospitalAddressCtrl.text.trim(),
      };
    } else if (_selectedRole == UserRole.insurance) {
      roleData = {
        'companyName': _companyNameCtrl.text.trim(),
        'staffCode': _staffCodeCtrl.text.trim(),
        'department': _departmentCtrl.text.trim(),
        'officeAddress': _officeAddressCtrl.text.trim(),
      };
    }

    final result = await context.read<AdminProvider>().createUser(
      adminId: user.uid,
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      password: _passCtrl.text.trim(),
      role: _selectedRole,
      status: _selectedStatus,
      roleSpecificData: roleData,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      SnackbarHelper.showSuccess(context, 'User account created successfully.');
      _resetForm();
    } else {
      SnackbarHelper.showError(context, result['message'] ?? 'Failed to create user.');
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    for (final c in [_nameCtrl, _emailCtrl, _phoneCtrl, _passCtrl, _confirmPassCtrl,
        _cnicCtrl, _dobCtrl, _addressCtrl, _policyIdCtrl, _insuranceCompanyCtrl,
        _emergencyCtrl, _hospitalNameCtrl, _doctorNameCtrl, _licenseCtrl,
        _departmentCtrl, _hospitalAddressCtrl, _companyNameCtrl, _staffCodeCtrl,
        _officeAddressCtrl]) { c.clear(); }
    setState(() { _selectedRole = UserRole.patient; _selectedStatus = UserStatus.active; _selectedGender = null; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Create User Account'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCard('Basic Information', Icons.person_outline, [
                CustomTextField(label: 'Full Name *', prefixIcon: Icons.person_outline,
                    controller: _nameCtrl, validator: Validators.name,
                    textCapitalization: TextCapitalization.words),
                const SizedBox(height: 12),
                CustomTextField(label: 'Email Address *', prefixIcon: Icons.email_outlined,
                    controller: _emailCtrl, validator: Validators.email,
                    keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 12),
                CustomTextField(label: 'Phone Number *', prefixIcon: Icons.phone_outlined,
                    controller: _phoneCtrl, validator: Validators.phone,
                    keyboardType: TextInputType.phone),
                const SizedBox(height: 12),
                CustomTextField(label: 'Temporary Password *', prefixIcon: Icons.lock_outline,
                    controller: _passCtrl, obscureText: true, validator: Validators.password),
                const SizedBox(height: 12),
                CustomTextField(label: 'Confirm Password *', prefixIcon: Icons.lock_outline,
                    controller: _confirmPassCtrl, obscureText: true,
                    validator: (v) => Validators.confirmPassword(v, _passCtrl.text)),
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Role *',
                  value: _selectedRole,
                  prefixIcon: Icons.badge_outlined,
                  items: const [
                    DropdownMenuItem(value: UserRole.patient, child: Text('Patient')),
                    DropdownMenuItem(value: UserRole.hospital, child: Text('Hospital/Doctor')),
                    DropdownMenuItem(value: UserRole.insurance, child: Text('Insurance Staff')),
                  ],
                  onChanged: (v) => setState(() => _selectedRole = v ?? UserRole.patient),
                ),
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Account Status *',
                  value: _selectedStatus,
                  prefixIcon: Icons.toggle_on_outlined,
                  items: const [
                    DropdownMenuItem(value: UserStatus.active, child: Text('Active')),
                    DropdownMenuItem(value: UserStatus.pending, child: Text('Pending')),
                    DropdownMenuItem(value: UserStatus.blocked, child: Text('Blocked')),
                  ],
                  onChanged: (v) => setState(() => _selectedStatus = v ?? UserStatus.active),
                ),
              ]),
              const SizedBox(height: 16),

              // Role-specific fields
              if (_selectedRole == UserRole.patient) _buildPatientFields(),
              if (_selectedRole == UserRole.hospital) _buildHospitalFields(),
              if (_selectedRole == UserRole.insurance) _buildInsuranceFields(),

              const SizedBox(height: 24),
              CustomButton(
                text: 'Create User Account',
                onPressed: _submit,
                isLoading: _isLoading,
                icon: Icons.person_add_rounded,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPatientFields() {
    return _buildCard('Patient Information', Icons.personal_injury_outlined, [
      CustomTextField(label: 'CNIC / National ID *', prefixIcon: Icons.credit_card_outlined,
          controller: _cnicCtrl, validator: Validators.cnic),
      const SizedBox(height: 12),
      CustomTextField(label: 'Date of Birth (Optional)', prefixIcon: Icons.calendar_today_outlined,
          controller: _dobCtrl, hint: 'YYYY-MM-DD'),
      const SizedBox(height: 12),
      CustomDropdown<String>(
        label: 'Gender (Optional)',
        value: _selectedGender,
        prefixIcon: Icons.wc_outlined,
        items: const [
          DropdownMenuItem(value: 'Male', child: Text('Male')),
          DropdownMenuItem(value: 'Female', child: Text('Female')),
          DropdownMenuItem(value: 'Other', child: Text('Other')),
        ],
        onChanged: (v) => setState(() => _selectedGender = v),
      ),
      const SizedBox(height: 12),
      CustomTextField(label: 'Address (Optional)', prefixIcon: Icons.location_on_outlined,
          controller: _addressCtrl, maxLines: 2),
      const SizedBox(height: 12),
      CustomTextField(label: 'Insurance Policy ID (Optional)', prefixIcon: Icons.policy_outlined,
          controller: _policyIdCtrl),
      const SizedBox(height: 12),
      CustomTextField(label: 'Insurance Company Name (Optional)', prefixIcon: Icons.business_outlined,
          controller: _insuranceCompanyCtrl),
      const SizedBox(height: 12),
      CustomTextField(label: 'Emergency Contact (Optional)', prefixIcon: Icons.emergency_outlined,
          controller: _emergencyCtrl, keyboardType: TextInputType.phone),
    ]);
  }

  Widget _buildHospitalFields() {
    return _buildCard('Hospital / Doctor Information', Icons.local_hospital_outlined, [
      CustomTextField(label: 'Hospital / Clinic Name *', prefixIcon: Icons.local_hospital_outlined,
          controller: _hospitalNameCtrl,
          validator: (v) => Validators.required(v, fieldName: 'Hospital name'),
          textCapitalization: TextCapitalization.words),
      const SizedBox(height: 12),
      CustomTextField(label: 'Doctor / Staff Name *', prefixIcon: Icons.person_outline,
          controller: _doctorNameCtrl,
          validator: (v) => Validators.required(v, fieldName: 'Doctor/staff name'),
          textCapitalization: TextCapitalization.words),
      const SizedBox(height: 12),
      CustomTextField(label: 'Registration / License Number *', prefixIcon: Icons.badge_outlined,
          controller: _licenseCtrl, validator: Validators.licenseNumber),
      const SizedBox(height: 12),
      CustomTextField(label: 'Department (Optional)', prefixIcon: Icons.category_outlined,
          controller: _departmentCtrl),
      const SizedBox(height: 12),
      CustomTextField(label: 'Hospital Address (Optional)', prefixIcon: Icons.location_on_outlined,
          controller: _hospitalAddressCtrl, maxLines: 2),
    ]);
  }

  Widget _buildInsuranceFields() {
    return _buildCard('Insurance Staff Information', Icons.verified_user_outlined, [
      CustomTextField(label: 'Insurance Company Name *', prefixIcon: Icons.business_outlined,
          controller: _companyNameCtrl,
          validator: (v) => Validators.required(v, fieldName: 'Company name'),
          textCapitalization: TextCapitalization.words),
      const SizedBox(height: 12),
      CustomTextField(label: 'Staff ID / Code *', prefixIcon: Icons.badge_outlined,
          controller: _staffCodeCtrl,
          validator: (v) => Validators.required(v, fieldName: 'Staff ID')),
      const SizedBox(height: 12),
      CustomTextField(label: 'Department (Optional)', prefixIcon: Icons.category_outlined,
          controller: _departmentCtrl),
      const SizedBox(height: 12),
      CustomTextField(label: 'Office Address (Optional)', prefixIcon: Icons.location_on_outlined,
          controller: _officeAddressCtrl, maxLines: 2),
    ]);
  }

  Widget _buildCard(String title, IconData icon, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          ]),
          const Divider(height: 20),
          ...children,
        ],
      ),
    );
  }
}
