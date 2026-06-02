import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/claim_model.dart';
import '../../models/document_model.dart';
import '../../models/fraud_risk_model.dart';
import '../../providers/claim_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/claim_status_chip.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/utils/base64_image_helper.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/claim_timeline_widget.dart';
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
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'Messages',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.claimMessages, arguments: claim),
          ),
        ],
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
            ClaimTimelineWidget(claim: claim),

            const SizedBox(height: 20),
            // ── Fraud Risk Analysis Card (for pending claims) ─────────────────
            if (claim.status == 'pending_insurance_review' ||
                claim.status == 'additional_documents_required')
              _FraudRiskCard(claim: claim),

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

// ─── Fraud Risk Analysis Card ────────────────────────────────────────────────

/// A self-contained card that displays the fraud risk analysis for a claim.
/// It fetches the analysis from [ClaimProvider.runFraudCheck] and renders
/// a risk badge, triggered rules, and an optional AI summary.
class _FraudRiskCard extends StatefulWidget {
  final ClaimModel claim;
  const _FraudRiskCard({required this.claim});

  @override
  State<_FraudRiskCard> createState() => _FraudRiskCardState();
}

class _FraudRiskCardState extends State<_FraudRiskCard> {
  FraudRiskModel? _result;
  bool _loading = false;
  bool _expanded = false;

  Color _riskColor(String level) {
    switch (level) {
      case FraudRiskLevel.high:
        return AppColors.error;
      case FraudRiskLevel.medium:
        return AppColors.warning;
      default:
        return AppColors.success;
    }
  }

  IconData _riskIcon(String level) {
    switch (level) {
      case FraudRiskLevel.high:
        return Icons.dangerous_outlined;
      case FraudRiskLevel.medium:
        return Icons.warning_amber_rounded;
      default:
        return Icons.shield_outlined;
    }
  }

  Future<void> _runCheck() async {
    setState(() => _loading = true);
    final result = await context.read<ClaimProvider>().runFraudCheck(widget.claim);
    if (mounted) {
      setState(() {
        _result = result;
        _loading = false;
        _expanded = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _result != null
              ? _riskColor(_result!.riskLevel).withValues(alpha: 0.4)
              : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(color: AppColors.shadow, blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          // Header Row
          InkWell(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12), topRight: Radius.circular(12),
            ),
            onTap: _result != null ? () => setState(() => _expanded = !_expanded) : null,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (_result != null
                              ? _riskColor(_result!.riskLevel)
                              : AppColors.primary)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _result != null ? _riskIcon(_result!.riskLevel) : Icons.policy_outlined,
                      color: _result != null
                          ? _riskColor(_result!.riskLevel)
                          : AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fraud Risk Analysis',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        if (_result != null)
                          Text(
                            '${_result!.riskLevel} Risk · Score: ${_result!.riskScore.toStringAsFixed(0)}/100',
                            style: TextStyle(
                              fontSize: 12,
                              color: _riskColor(_result!.riskLevel),
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else
                          const Text(
                            'AI + Rules-Based Detection',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                      ],
                    ),
                  ),
                  if (_result != null) ...[
                    // Risk Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _riskColor(_result!.riskLevel).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _result!.riskLevel.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _riskColor(_result!.riskLevel),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Run Button (before analysis)
          if (_result == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  onPressed: _loading ? null : _runCheck,
                  icon: _loading
                      ? const SizedBox(width: 18, height: 18,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.search, size: 18),
                  label: Text(
                    _loading ? 'Analysing...' : 'Run Fraud Check',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),

          // Results (expandable)
          if (_result != null && _expanded)
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 16),

                  // No triggers
                  if (_result!.triggeredRules.isEmpty && !_result!.aiChecked) ...[
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: AppColors.success, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'No risk factors detected by rules engine.',
                          style: TextStyle(color: AppColors.success, fontSize: 13),
                        ),
                      ],
                    ),
                  ],

                  if (_result!.triggeredRules.isEmpty && _result!.aiChecked && _result!.aiSummary == null) ...[
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: AppColors.success, size: 18),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'No risk factors detected. Claim appears consistent.',
                            style: TextStyle(color: AppColors.success, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],

                  // Triggered Rules
                  if (_result!.triggeredRules.isNotEmpty) ...[
                    const Text(
                      'Risk Factors Detected',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    ..._result!.triggeredRules.map((rule) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(rule, style: const TextStyle(fontSize: 13, height: 1.4)),
                      ),
                    )),
                  ],

                  // AI Summary
                  if (_result!.aiSummary != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.infoLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.auto_awesome, color: AppColors.info, size: 14),
                              SizedBox(width: 6),
                              Text('AI Assessment', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.info)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(_result!.aiSummary!, style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                  ] else if (_result!.aiChecked) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: AppColors.info, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          'AI Assessment: Claim is medically consistent.',
                          style: TextStyle(fontSize: 12, color: AppColors.success.withValues(alpha: 0.9)),
                        ),
                      ],
                    ),
                  ] else ...[
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/settings'),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_awesome, color: AppColors.textSecondary, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            'Add Gemini API key for AI assessment',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Re-run button
                  const SizedBox(height: 12),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: _loading ? null : _runCheck,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Re-run Analysis', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

