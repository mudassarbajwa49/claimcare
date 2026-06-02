// lib/core/widgets/claim_timeline_widget.dart
import 'package:flutter/material.dart';
import '../../models/claim_model.dart';
import '../constants/app_colors.dart';
import '../utils/date_formatter.dart';

class ClaimTimelineWidget extends StatelessWidget {
  final ClaimModel claim;

  const ClaimTimelineWidget({super.key, required this.claim});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Icon(Icons.timeline, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Claim Timeline',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildTimelineStep(
                  title: 'Claim Submitted',
                  timestamp: claim.submittedAt,
                  icon: Icons.send,
                  isCompleted: claim.submittedAt != null,
                  isLast: false,
                ),
                _buildTimelineStep(
                  title: 'Hospital Verification',
                  timestamp: claim.verifiedAt,
                  icon: Icons.local_hospital,
                  isCompleted: claim.verifiedAt != null,
                  isLast: false,
                ),
                _buildTimelineStep(
                  title: 'Insurance Review',
                  timestamp: claim.reviewedAt,
                  icon: Icons.verified_user,
                  isCompleted: claim.reviewedAt != null,
                  isLast: false,
                ),
                if (claim.isRejected)
                  _buildTimelineStep(
                    title: 'Claim Rejected',
                    timestamp: claim.rejectedAt ?? claim.updatedAt,
                    icon: Icons.cancel,
                    isCompleted: true,
                    isError: true,
                    isLast: true,
                  )
                else ...[
                  _buildTimelineStep(
                    title: 'Claim Approved',
                    timestamp: claim.approvedAt,
                    icon: Icons.check_circle,
                    isCompleted: claim.approvedAt != null,
                    isLast: false,
                  ),
                  _buildTimelineStep(
                    title: 'Payment Complete',
                    timestamp: claim.paidAt,
                    icon: Icons.done_all,
                    isCompleted: claim.paidAt != null,
                    isLast: true,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep({
    required String title,
    required DateTime? timestamp,
    required IconData icon,
    required bool isCompleted,
    required bool isLast,
    bool isError = false,
  }) {
    final color = isError
        ? AppColors.error
        : (isCompleted ? AppColors.success : AppColors.border);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isCompleted ? color.withValues(alpha: 0.1) : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: color,
                  width: isCompleted ? 0 : 2,
                ),
              ),
              child: Icon(
                icon,
                size: 16,
                color: isCompleted ? color : AppColors.textHint,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 30,
                color: isCompleted ? color : AppColors.border,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(
                  fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                  color: isCompleted
                      ? (isError ? AppColors.error : AppColors.textPrimary)
                      : AppColors.textSecondary,
                ),
              ),
              if (timestamp != null)
                Text(
                  DateFormatter.formatDateTime(timestamp),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}
