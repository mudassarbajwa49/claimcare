// lib/screens/patient/submit_claim_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claim_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../core/utils/file_picker_helper.dart';

class SubmitClaimScreen extends StatefulWidget {
  const SubmitClaimScreen({super.key});

  @override
  State<SubmitClaimScreen> createState() => _SubmitClaimScreenState();
}

class _SubmitClaimScreenState extends State<SubmitClaimScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _policyController = TextEditingController();
  final _hospitalNameController = TextEditingController();
  final _diagnosisController = TextEditingController();
  final _treatmentController = TextEditingController();
  final _amountController = TextEditingController();
  
  File? _selectedFile;
  String? _selectedFileName;
  String? _selectedFileExt;

  @override
  void dispose() {
    _policyController.dispose();
    _hospitalNameController.dispose();
    _diagnosisController.dispose();
    _treatmentController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePickerHelper.pickAnyFile();
    if (result != null) {
      setState(() {
        _selectedFile = result['file'] as File;
        _selectedFileName = result['name'] as String;
        _selectedFileExt = result['extension'] as String;
      });
    }
  }

  Future<void> _pickImage(bool fromCamera) async {
    final file = fromCamera 
        ? await FilePickerHelper.pickImageFromCamera()
        : await FilePickerHelper.pickImageFromGallery();
        
    if (file != null) {
      setState(() {
        _selectedFile = file;
        _selectedFileName = fromCamera ? 'camera_photo.jpg' : 'gallery_image.jpg';
        _selectedFileExt = 'jpg';
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFile == null) {
      SnackbarHelper.showError(context, 'Please upload supporting documents (PDF or Image)');
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final claimProvider = context.read<ClaimProvider>();
    final user = authProvider.currentUser!;

    final amount = double.tryParse(_amountController.text) ?? 0.0;

    final claimData = {
      'patientId': user.uid,
      'patientUserId': user.uid,
      'patientName': user.fullName,
      'policyId': _policyController.text.trim(),
      'hospitalName': _hospitalNameController.text.trim(),
      'diagnosis': _diagnosisController.text.trim(),
      'treatmentDescription': _treatmentController.text.trim(),
      'claimAmount': amount,
    };

    try {
      final res = await claimProvider.submitClaim(
        claimData: claimData,
        patientUserId: user.uid,
        patientName: user.fullName,
        file: _selectedFile,
        fileName: _selectedFileName ?? 'document',
        fileExtension: _selectedFileExt ?? 'pdf',
      );
      if (res['success'] == true && mounted) {
        SnackbarHelper.showSuccess(context, 'Claim submitted successfully');
        Navigator.pop(context);
      } else if (mounted) {
        SnackbarHelper.showError(context, 'Failed to submit claim');
      }
    } catch (e) {
      if (mounted) SnackbarHelper.showError(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final claimProvider = context.watch<ClaimProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Submit Claim'),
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
              CustomTextField(
                label: 'Policy Number',
                controller: _policyController,
                prefixIcon: Icons.policy,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Hospital Name',
                controller: _hospitalNameController,
                prefixIcon: Icons.local_hospital,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Diagnosis',
                controller: _diagnosisController,
                prefixIcon: Icons.medical_information,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Treatment Details',
                controller: _treatmentController,
                prefixIcon: Icons.healing,
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Total Amount Requested',
                controller: _amountController,
                prefixIcon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 24),
              const Text('Supporting Documents', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    if (_selectedFile != null) ...[
                      Row(
                        children: [
                          Icon(
                            _selectedFileExt == 'pdf' ? Icons.picture_as_pdf : Icons.image,
                            color: _selectedFileExt == 'pdf' ? Colors.red : Colors.blue,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _selectedFileName ?? 'File selected',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: AppColors.error),
                            onPressed: () => setState(() {
                              _selectedFile = null;
                              _selectedFileName = null;
                              _selectedFileExt = null;
                            }),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildUploadOption(
                          icon: Icons.photo_library,
                          label: 'Gallery',
                          onTap: () => _pickImage(false),
                        ),
                        _buildUploadOption(
                          icon: Icons.camera_alt,
                          label: 'Camera',
                          onTap: () => _pickImage(true),
                        ),
                        _buildUploadOption(
                          icon: Icons.file_present,
                          label: 'Files/PDF',
                          onTap: _pickFile,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Submit Claim Request',
                onPressed: _submit,
                isLoading: claimProvider.isLoading,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUploadOption({required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
