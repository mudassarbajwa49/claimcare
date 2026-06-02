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
import '../../core/widgets/claim_timeline_widget.dart';
import '../../app/routes.dart';

class HospitalClaimDetailScreen extends StatelessWidget {
  const HospitalClaimDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final claim = ModalRoute.of(context)!.settings.arguments as ClaimModel;
    final needsVerification = claim.status == 'pending_hospital_verification';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Claim Details'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'Messages',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.claimMessages, arguments: claim),
          ),
        ],
      ),
      bottomNavigationBar: needsVerification
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: CustomButton(
                  text: 'Verify Treatment',
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.treatmentVerification, arguments: claim);
                  },
                ),
              ),
            )
          : null,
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
                  const SizedBox(height: 16),
                  _buildDetailRow('Diagnosis', claim.diagnosis),
                  _buildDetailRow('Treatment', claim.treatmentDescription),
                  _buildDetailRow('Total Amount', 'PKR ${claim.claimAmount.toStringAsFixed(0)}'),
                  const Divider(height: 24),
                  _buildDetailRow('Submitted On', DateFormatter.formatDateTime(claim.submittedAt ?? DateTime.now())),
                  if (claim.hospitalRemarks != null) ...[
                    const Divider(height: 24),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Verification Remarks', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(claim.hospitalRemarks!),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            ClaimTimelineWidget(claim: claim),
            const SizedBox(height: 20),
            const Text('Patient Documents', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            StreamBuilder<List<DocumentModel>>(
              stream: context.read<ClaimProvider>().getClaimDocumentsStream(claim.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data ?? [];
                if (docs.isEmpty) {
                  return const Text('No documents uploaded by patient', style: TextStyle(color: AppColors.textSecondary));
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: const TextStyle(color: AppColors.textSecondary))),
          Expanded(flex: 3, child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
        ],
      ),
    );
  }
}
