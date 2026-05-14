// lib/core/widgets/claim_status_chip.dart
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_status.dart';

class ClaimStatusChip extends StatelessWidget {
  final String status;
  final bool compact;

  const ClaimStatusChip({super.key, required this.status, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    final label = ClaimStatus.getLabel(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: compact ? 10 : 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Color _getColor() {
    switch (status) {
      case ClaimStatus.draft:
        return AppColors.statusDraft;
      case ClaimStatus.submitted:
        return AppColors.statusSubmitted;
      case ClaimStatus.pendingHospitalVerification:
        return AppColors.statusPendingHospital;
      case ClaimStatus.hospitalVerified:
        return AppColors.statusHospitalVerified;
      case ClaimStatus.hospitalRejected:
        return AppColors.statusHospitalRejected;
      case ClaimStatus.pendingInsuranceReview:
        return AppColors.statusPendingInsurance;
      case ClaimStatus.additionalDocumentsRequired:
        return AppColors.statusAdditionalDocs;
      case ClaimStatus.approved:
        return AppColors.statusApproved;
      case ClaimStatus.rejected:
        return AppColors.statusRejected;
      case ClaimStatus.paymentProcessing:
        return AppColors.statusPaymentProcessing;
      case ClaimStatus.paid:
      case ClaimStatus.completed:
        return AppColors.statusPaid;
      default:
        return AppColors.textSecondary;
    }
  }
}
