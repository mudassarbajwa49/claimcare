// lib/screens/insurance/request_documents_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/claim_provider.dart';
import '../../models/claim_model.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/utils/snackbar_helper.dart';

class RequestDocumentsScreen extends StatefulWidget {
  final ClaimModel claim;

  const RequestDocumentsScreen({super.key, required this.claim});

  @override
  State<RequestDocumentsScreen> createState() => _RequestDocumentsScreenState();
}

class _RequestDocumentsScreenState extends State<RequestDocumentsScreen> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    final msg = _messageController.text.trim();
    if (msg.isEmpty) {
      SnackbarHelper.showError(context, 'Please specify what documents are needed.');
      return;
    }

    final claimProvider = context.read<ClaimProvider>();
    final user = context.read<AuthProvider>().currentUser!;

    try {
      await claimProvider.requestAdditionalDocs(
        docId: widget.claim.id,
        claimId: widget.claim.claimId,
        insuranceUserId: user.uid,
        patientUserId: widget.claim.patientUserId,
        message: msg,
      );
      if (mounted) {
        SnackbarHelper.showSuccess(context, 'Document request sent to patient.');
        Navigator.pop(context); // close screen
        Navigator.pop(context); // back to list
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
        title: const Text('Request Documents'),
        backgroundColor: AppColors.warning,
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
              label: 'Specify Documents Needed',
              controller: _messageController,
              maxLines: 4,
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Send Request',
              onPressed: isLoading ? null : _request,
              isLoading: isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
