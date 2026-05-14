// lib/screens/insurance/reject_claim_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/utils/snackbar_helper.dart';

class RejectClaimScreen extends StatefulWidget {
  final ClaimModel claim;

  const RejectClaimScreen({super.key, required this.claim});

  @override
  State<RejectClaimScreen> createState() => _RejectClaimScreenState();
}

class _RejectClaimScreenState extends State<RejectClaimScreen> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _reject() async {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      SnackbarHelper.showError(context, 'Please enter a reason for rejection.');
      return;
    }

    final claimProvider = context.read<ClaimProvider>();
    final user = context.read<AuthProvider>().currentUser!;

    try {
      await claimProvider.insuranceReject(
        docId: widget.claim.id,
        claimId: widget.claim.claimId,
        insuranceUserId: user.uid,
        patientUserId: widget.claim.patientUserId,
        reason: reason,
      );
      if (mounted) {
        SnackbarHelper.showSuccess(context, 'Claim rejected successfully.');
        Navigator.pop(context); // close reject screen
        Navigator.pop(context); // back to claims list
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
        title: const Text('Reject Claim'),
        backgroundColor: AppColors.error,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Claim: ${widget.claim.claimId}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            CustomTextField(
              label: 'Reason for Rejection (Required)',
              controller: _reasonController,
              maxLines: 4,
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Confirm Rejection',
              // color: AppColors.error,
              onPressed: isLoading ? null : _reject,
              isLoading: isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
