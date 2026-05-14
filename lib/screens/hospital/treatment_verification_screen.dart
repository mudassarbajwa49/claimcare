// lib/screens/hospital/treatment_verification_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/utils/snackbar_helper.dart';

class TreatmentVerificationScreen extends StatefulWidget {
  final ClaimModel claim;

  const TreatmentVerificationScreen({super.key, required this.claim});

  @override
  State<TreatmentVerificationScreen> createState() => _TreatmentVerificationScreenState();
}

class _TreatmentVerificationScreenState extends State<TreatmentVerificationScreen> {
  final _remarksController = TextEditingController();

  @override
  void dispose() {
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _verify(bool isApproved) async {
    final claimProvider = context.read<ClaimProvider>();
    final user = context.read<AuthProvider>().currentUser!;
    
    if (!isApproved && _remarksController.text.trim().isEmpty) {
      SnackbarHelper.showError(context, 'Please provide a reason for rejection in remarks.');
      return;
    }

    try {
      if (isApproved) {
        await claimProvider.hospitalVerify(
          docId: widget.claim.id,
          claimId: widget.claim.claimId,
          hospitalUserId: user.uid,
          patientUserId: widget.claim.patientUserId,
          remarks: _remarksController.text.trim().isEmpty ? 'Verified by Hospital' : _remarksController.text.trim(),
        );
        if (mounted) {
          SnackbarHelper.showSuccess(context, 'Claim verified successfully.');
          Navigator.pop(context); // back to detail
          Navigator.pop(context); // back to dashboard/list
        }
      } else {
        await claimProvider.hospitalReject(
          docId: widget.claim.id,
          claimId: widget.claim.claimId,
          hospitalUserId: user.uid,
          patientUserId: widget.claim.patientUserId,
          reason: _remarksController.text.trim(),
        );
        if (mounted) {
          SnackbarHelper.showSuccess(context, 'Claim rejected successfully.');
          Navigator.pop(context);
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) SnackbarHelper.showError(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<ClaimProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Verify Treatment'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Claim ID: ${widget.claim.claimId}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Please verify the patient details, diagnosis, and treatment provided before approving or rejecting this claim.'),
            const SizedBox(height: 24),
            CustomTextField(
              label: 'Verification Remarks (Required for rejection)',
              controller: _remarksController,
              maxLines: 4,
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Reject',
                    onPressed: isLoading ? null : () => _verify(false),
                    isOutlined: true,
                    // color: AppColors.error, 
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'Approve',
                    onPressed: isLoading ? null : () => _verify(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
