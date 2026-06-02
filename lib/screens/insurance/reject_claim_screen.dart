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
import '../../services/gemini_service.dart';

class RejectClaimScreen extends StatefulWidget {
  final ClaimModel claim;

  const RejectClaimScreen({super.key, required this.claim});

  @override
  State<RejectClaimScreen> createState() => _RejectClaimScreenState();
}

class _RejectClaimScreenState extends State<RejectClaimScreen> {
  final _reasonController = TextEditingController();
  final GeminiService _geminiService = GeminiService();
  bool _generatingLetter = false;
  bool _hasApiKey = false;

  @override
  void initState() {
    super.initState();
    _checkApiKey();
  }

  Future<void> _checkApiKey() async {
    final hasKey = await _geminiService.hasApiKey();
    if (mounted) setState(() => _hasApiKey = hasKey);
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _generateAIRejectionLetter() async {
    if (!_hasApiKey) {
      SnackbarHelper.showError(context, 'Please set Gemini API Key in lib/core/constants/api_keys.dart.');
      return;
    }
    setState(() => _generatingLetter = true);
    
    final prompt = '''
Draft a formal and professional claim rejection letter to a patient.
Claim ID: ${widget.claim.claimId}
Patient: ${widget.claim.patientName}
Diagnosis: ${widget.claim.diagnosis}
Amount: PKR ${widget.claim.claimAmount}

Include:
1. Clear statement of rejection.
2. Placeholder for the specific reason (e.g., "[Insert specific medical or policy reason here]").
3. Standard appeal instructions (e.g., "You may appeal this decision within 30 days by submitting additional documentation...").
4. Contact details for the insurance support team.

Keep it concise, empathetic but firm, and format it nicely.
''';

    final result = await _geminiService.prompt(
      instruction: 'Draft a formal and professional claim rejection letter to a patient.',
      userContent: prompt,
    );
    
    if (mounted) {
      setState(() => _generatingLetter = false);
      if (result != null) {
        _reasonController.text = result;
      } else {
        SnackbarHelper.showError(context, 'Failed to generate letter. Please try again.');
      }
    }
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
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.infoLight,
                      foregroundColor: AppColors.info,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: AppColors.info.withValues(alpha: 0.3)),
                      ),
                    ),
                    onPressed: _generatingLetter ? null : _generateAIRejectionLetter,
                    icon: _generatingLetter
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.auto_awesome, size: 18),
                    label: Text(_generatingLetter ? 'Generating...' : '✨ Generate AI Letter'),
                  ),
                ),
                if (!_hasApiKey) ...[
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Requires Gemini API Key in api_keys.dart',
                    child: Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 20),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Reason for Rejection (Required)',
              controller: _reasonController,
              maxLines: 8,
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
