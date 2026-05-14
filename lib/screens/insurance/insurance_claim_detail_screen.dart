import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/claim_model.dart';
import '../../models/document_model.dart';
import '../../providers/claim_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/claim_status_chip.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/utils/base64_image_helper.dart';
import '../../core/utils/date_formatter.dart';
import '../../app/routes.dart';

class InsuranceClaimDetailScreen extends StatelessWidget {
  const InsuranceClaimDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final claim = ModalRoute.of(context)!.settings.arguments as ClaimModel;
    final needsReview = claim.status == 'pending_insurance_review';
    final needsPayment = claim.status == 'approved' || claim.status == 'payment_processing';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Claim Review'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (needsReview) ...[
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Reject',
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.rejectClaim, arguments: claim),
                        isOutlined: true,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: CustomButton(
                        text: 'Approve',
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.approveClaim, arguments: claim),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CustomButton(
                  text: 'Request Additional Documents',
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.requestDocuments, arguments: claim),
                  isOutlined: true,
                ),
              ],
              if (needsPayment)
                CustomButton(
                  text: 'Process Payment',
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.paymentProcessing, arguments: claim),
                ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: const Offset(0, 2))],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          claim.claimId,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ClaimStatusChip(status: claim.status, compact: false),
                    ],
                  ),
                  const Divider(height: 24),
                  _buildDetailRow('Patient', claim.patientName),
                  _buildDetailRow('Policy No.', claim.policyId ?? 'N/A'),
                  _buildDetailRow('Hospital', claim.hospitalName ?? 'N/A'),
                  const SizedBox(height: 16),
                  _buildDetailRow('Diagnosis', claim.diagnosis),
                  _buildDetailRow('Treatment', claim.treatmentDescription),
                  _buildDetailRow('Total Amount', 'PKR ${claim.claimAmount.toStringAsFixed(0)}'),
                  if (claim.approvedAmount != null)
                    _buildDetailRow('Approved Amount', 'PKR ${claim.approvedAmount!.toStringAsFixed(0)}', valueColor: AppColors.success),
                  const Divider(height: 24),
                  if (claim.hospitalRemarks != null) ...[
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Hospital Verification Remarks', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(claim.hospitalRemarks!),
                    ),
                    const Divider(height: 24),
                  ],
                  _buildDetailRow('Submitted On', DateFormatter.formatDateTime(claim.submittedAt ?? DateTime.now())),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Documents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            StreamBuilder<List<DocumentModel>>(
              stream: context.read<ClaimProvider>().getClaimDocumentsStream(claim.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data ?? [];
                if (docs.isEmpty) {
                  return const Text('No documents uploaded', style: TextStyle(color: AppColors.textSecondary));
                }
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    return GestureDetector(
                      onTap: () => _showDocumentDialog(context, doc),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: doc.fileType == 'image'
                            ? Base64ImageHelper.imageFromBase64(doc.fileBase64)
                            : const Center(child: Icon(Icons.picture_as_pdf, color: Colors.red, size: 32)),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDocumentDialog(BuildContext context, DocumentModel doc) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(doc.fileName),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
              child: doc.fileType == 'image'
                  ? Base64ImageHelper.imageFromBase64(doc.fileBase64, fit: BoxFit.contain)
                  : const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.picture_as_pdf, size: 80, color: Colors.red),
                        SizedBox(height: 16),
                        Text('PDF Document', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('PDF viewing not implemented in this demo.'),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(color: AppColors.textSecondary))),
          Expanded(flex: 3, child: Text(value, style: TextStyle(fontWeight: FontWeight.w600, color: valueColor ?? AppColors.textPrimary))),
        ],
      ),
    );
  }
}
