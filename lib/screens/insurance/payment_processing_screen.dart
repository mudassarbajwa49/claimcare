// lib/screens/insurance/payment_processing_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/utils/snackbar_helper.dart';

class PaymentProcessingScreen extends StatefulWidget {
  final ClaimModel claim;

  const PaymentProcessingScreen({super.key, required this.claim});

  @override
  State<PaymentProcessingScreen> createState() => _PaymentProcessingScreenState();
}

class _PaymentProcessingScreenState extends State<PaymentProcessingScreen> {
  Future<void> _processPayment(bool markAsPaid) async {
    final claimProvider = context.read<ClaimProvider>();
    final user = context.read<AuthProvider>().currentUser!;

    try {
      if (markAsPaid) {
        await claimProvider.markPaid(
          docId: widget.claim.id,
          claimId: widget.claim.claimId,
          insuranceUserId: user.uid,
          patientUserId: widget.claim.patientUserId,
        );
        if (mounted) {
          SnackbarHelper.showSuccess(context, 'Claim marked as paid.');
          Navigator.pop(context);
          Navigator.pop(context);
        }
      } else {
        await claimProvider.markPaymentProcessing(
          docId: widget.claim.id,
          claimId: widget.claim.claimId,
          insuranceUserId: user.uid,
          patientUserId: widget.claim.patientUserId,
        );
        if (mounted) {
          SnackbarHelper.showSuccess(context, 'Claim moved to processing.');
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
    final isApproved = widget.claim.status == 'approved';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Payment Processing'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Claim: ${widget.claim.claimId}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Approved Amount: PKR ${widget.claim.approvedAmount?.toStringAsFixed(0) ?? '0'}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 32),
            if (isApproved)
              CustomButton(
                text: 'Mark as Processing Payment',
                onPressed: isLoading ? null : () => _processPayment(false),
                isOutlined: true,
              ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'Mark as Paid / Completed',
              onPressed: isLoading ? null : () => _processPayment(true),
            ),
          ],
        ),
      ),
    );
  }
}
