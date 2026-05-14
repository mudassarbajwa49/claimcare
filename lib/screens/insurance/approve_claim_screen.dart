// lib/screens/insurance/approve_claim_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/utils/snackbar_helper.dart';

class ApproveClaimScreen extends StatefulWidget {
  const ApproveClaimScreen({super.key});

  @override
  State<ApproveClaimScreen> createState() => _ApproveClaimScreenState();
}

class _ApproveClaimScreenState extends State<ApproveClaimScreen> {
  final _amountController = TextEditingController();
  final _remarksController = TextEditingController();

  late ClaimModel _claim;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _claim = ModalRoute.of(context)!.settings.arguments as ClaimModel;
    _amountController.text = _claim.claimAmount.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _approve() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      SnackbarHelper.showError(context, 'Please enter a valid approved amount.');
      return;
    }

    final claimProvider = context.read<ClaimProvider>();
    final user = context.read<AuthProvider>().currentUser!;

    try {
      await claimProvider.insuranceApprove(
        docId: _claim.id,
        claimId: _claim.claimId,
        insuranceUserId: user.uid,
        patientUserId: _claim.patientUserId,
        approvedAmount: amount,
        remarks: _remarksController.text.trim(),
      );
      if (mounted) {
        SnackbarHelper.showSuccess(context, 'Claim approved successfully.');
        Navigator.pop(context); // close approve screen
        Navigator.pop(context); // back to claims list
      }
    } catch (e) {
      if (mounted) {
        SnackbarHelper.showError(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<ClaimProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Approve Claim'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Claim: ${_claim.claimId}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Requested Amount: PKR ${_claim.claimAmount.toStringAsFixed(0)}'),
            const SizedBox(height: 24),
            CustomTextField(
              label: 'Approved Amount (PKR)',
              controller: _amountController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Remarks (Optional)',
              controller: _remarksController,
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Confirm Approval',
              onPressed: isLoading ? null : _approve,
              isLoading: isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
