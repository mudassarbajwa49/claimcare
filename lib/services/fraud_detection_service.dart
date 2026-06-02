// lib/services/fraud_detection_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/claim_model.dart';
import '../models/fraud_risk_model.dart';
import 'gemini_service.dart';

/// Performs hybrid fraud analysis on a claim:
/// 1. Rules-based engine — runs instantly using Firestore data (no API key needed)
/// 2. AI-assisted engine — uses Gemini to check semantic coherence (requires API key)
///
/// Architecture alignment:
///   Models  → FraudRiskModel (result data)
///   Services → FraudDetectionService (this file), GeminiService (AI calls)
///   Providers → ClaimProvider (calls runFraudCheck)
///   Screens  → InsuranceClaimDetailScreen (displays result card)
class FraudDetectionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GeminiService _geminiService = GeminiService();

  // ─── Diagnosis Cost Limits (PKR) ─────────────────────────────────────────────
  // Standard cost ceilings for common diagnoses in Pakistan.
  // If a claim amount exceeds the ceiling by 50%, it is flagged.
  static const Map<String, double> _diagnosisCostLimits = {
    'fever': 15000,
    'flu': 15000,
    'viral': 20000,
    'cold': 10000,
    'cough': 12000,
    'typhoid': 35000,
    'dengue': 60000,
    'malaria': 40000,
    'appendectomy': 120000,
    'appendix': 120000,
    'hernia': 150000,
    'gallbladder': 180000,
    'kidney stone': 200000,
    'fracture': 90000,
    'bone': 100000,
    'dental': 40000,
    'tooth': 40000,
    'eye': 60000,
    'cataract': 120000,
    'cardiac': 500000,
    'heart': 500000,
    'bypass': 800000,
    'diabetes': 30000,
    'hypertension': 25000,
    'blood pressure': 25000,
    'maternity': 80000,
    'delivery': 100000,
    'cesarean': 150000,
    'cancer': 700000,
    'chemotherapy': 600000,
    'dialysis': 80000,
    'kidney': 300000,
  };

  // ─── Public API ───────────────────────────────────────────────────────────────

  /// Main entry point — runs all checks and returns a combined [FraudRiskModel].
  Future<FraudRiskModel> runFraudCheck(ClaimModel claim) async {
    final List<String> triggers = [];
    double score = 0.0;

    // --- Run rules-based checks ---
    final duplicateResult = await _checkDuplicateClaims(claim);
    if (duplicateResult != null) {
      triggers.add(duplicateResult);
      score += 35;
    }

    final amountResult = _checkHighAmountLimit(claim);
    if (amountResult != null) {
      triggers.add(amountResult);
      score += 30;
    }

    final frequencyResult = await _checkRapidSubmissions(claim);
    if (frequencyResult != null) {
      triggers.add(frequencyResult);
      score += 20;
    }

    final sanityResult = _checkDataSanity(claim);
    if (sanityResult != null) {
      triggers.add(sanityResult);
      score += 25;
    }

    // Clamp score to max 90 before AI check
    score = score.clamp(0.0, 90.0);

    // --- Optional AI check ---
    String? aiSummary;
    bool aiChecked = false;
    final hasKey = await _geminiService.hasApiKey();
    if (hasKey) {
      aiSummary = await _runAiCheck(claim);
      aiChecked = true;
      // If AI detects a problem, add 10 more points
      if (aiSummary != null && _aiIndicatesRisk(aiSummary)) {
        triggers.add('🤖 AI Assessment: Potential inconsistency detected in claim description.');
        score = (score + 10).clamp(0.0, 100.0);
      }
    }

    // --- Compute risk level ---
    String riskLevel;
    if (score >= 55) {
      riskLevel = FraudRiskLevel.high;
    } else if (score >= 25) {
      riskLevel = FraudRiskLevel.medium;
    } else {
      riskLevel = FraudRiskLevel.low;
    }

    return FraudRiskModel(
      riskLevel: riskLevel,
      riskScore: score,
      triggeredRules: triggers,
      aiSummary: aiSummary,
      aiChecked: aiChecked,
    );
  }

  // ─── Rule 1: Duplicate Claim Detection ───────────────────────────────────────

  /// Checks if the same patient has already submitted a claim with the same
  /// diagnosis and a similar amount (within ±20%).
  Future<String?> _checkDuplicateClaims(ClaimModel claim) async {
    try {
      final snap = await _firestore
          .collection('claims')
          .where('patientUserId', isEqualTo: claim.patientUserId)
          .where('diagnosis', isEqualTo: claim.diagnosis)
          .get();

      for (final doc in snap.docs) {
        // Skip the claim itself
        if (doc.id == claim.id) continue;

        final existingData = doc.data();
        final existingAmount =
            (existingData['claimAmount'] as num?)?.toDouble() ?? 0.0;
        final existingStatus = existingData['status'] as String? ?? '';

        // Only flag against non-rejected claims
        if (existingStatus == 'rejected' || existingStatus == 'hospital_rejected') {
          continue;
        }

        // Check amount similarity (within ±20%)
        final diff = (existingAmount - claim.claimAmount).abs();
        final tolerance = claim.claimAmount * 0.20;
        if (diff <= tolerance) {
          final existingClaimId = existingData['claimId'] as String? ?? doc.id;
          return '🔴 Duplicate Claim: A similar claim ($existingClaimId) with the same diagnosis'
              ' and a close amount was already submitted by this patient.';
        }
      }
    } catch (_) {}
    return null;
  }

  // ─── Rule 2: Abnormal Amount Check ───────────────────────────────────────────

  /// Compares the claim amount against known typical cost ranges for the stated diagnosis.
  String? _checkHighAmountLimit(ClaimModel claim) {
    final diagnosis = claim.diagnosis.toLowerCase();
    final amount = claim.claimAmount;

    for (final entry in _diagnosisCostLimits.entries) {
      if (diagnosis.contains(entry.key)) {
        final limit = entry.value;
        // Flag if amount exceeds the limit by more than 50%
        if (amount > limit * 1.5) {
          final excessPercent =
              (((amount - limit) / limit) * 100).toStringAsFixed(0);
          return '🟠 High Amount: Claim amount (PKR ${amount.toStringAsFixed(0)}) is '
              '$excessPercent% above the typical range for "${entry.key}" treatment '
              '(PKR ${limit.toStringAsFixed(0)}).';
        }
        break;
      }
    }
    return null;
  }

  // ─── Rule 3: Rapid Submission Check ─────────────────────────────────────────

  /// Flags if the patient has submitted more than 3 claims within the last 7 days.
  Future<String?> _checkRapidSubmissions(ClaimModel claim) async {
    try {
      final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
      final snap = await _firestore
          .collection('claims')
          .where('patientUserId', isEqualTo: claim.patientUserId)
          .where('submittedAt', isGreaterThan: Timestamp.fromDate(sevenDaysAgo))
          .get();

      // Count claims excluding the current one
      final count = snap.docs.where((d) => d.id != claim.id).length;
      if (count >= 3) {
        return '🟠 Rapid Submissions: Patient has submitted $count other claims in the last 7 days.'
            ' This pattern may indicate unusual activity.';
      }
    } catch (_) {}
    return null;
  }

  // ─── Rule 4: Data Sanity Check ───────────────────────────────────────────────

  /// Validates date logic and empty critical fields.
  String? _checkDataSanity(ClaimModel claim) {
    // Check if discharge is before admission
    if (claim.admissionDate != null && claim.dischargeDate != null) {
      try {
        final admission = DateTime.parse(claim.admissionDate!);
        final discharge = DateTime.parse(claim.dischargeDate!);
        if (discharge.isBefore(admission)) {
          return '🔴 Date Error: Discharge date (${claim.dischargeDate}) is before'
              ' admission date (${claim.admissionDate}).';
        }
      } catch (_) {}
    }

    // Check for suspiciously short or generic descriptions
    if (claim.treatmentDescription.trim().length < 15) {
      return '🟡 Vague Description: Treatment description is very brief'
          ' (${claim.treatmentDescription.trim().length} characters). '
          'Proper clinical descriptions are typically more detailed.';
    }

    // Check for zero or negative claim amount
    if (claim.claimAmount <= 0) {
      return '🔴 Invalid Amount: Claim amount is zero or negative.';
    }

    return null;
  }

  // ─── AI Semantic Check ───────────────────────────────────────────────────────

  /// Uses Gemini to check if the diagnosis, treatment description, and amount
  /// are medically coherent and consistent with each other.
  Future<String?> _runAiCheck(ClaimModel claim) async {
    const instruction = '''You are a medical insurance fraud analyst. 
Analyse the following claim details and check:
1. Does the diagnosis match the treatment description?
2. Is the treatment description medically coherent?
3. Are there any obvious inconsistencies between diagnosis and treatment?

Respond in 2-3 sentences. Start your response with either:
- "CONSISTENT:" if the claim appears medically coherent.
- "INCONSISTENT:" if you detect a mismatch or issue.''';

    final content = '''
Claim ID: ${claim.claimId}
Diagnosis: ${claim.diagnosis}
Treatment Description: ${claim.treatmentDescription}
Claim Amount: PKR ${claim.claimAmount.toStringAsFixed(0)}
Hospital Remarks: ${claim.hospitalRemarks ?? 'None'}
Insurance Remarks: ${claim.insuranceRemarks ?? 'None'}
''';

    return await _geminiService.prompt(
      instruction: instruction,
      userContent: content,
    );
  }

  /// Checks if the AI response text indicates a potential risk.
  bool _aiIndicatesRisk(String aiResponse) {
    final lower = aiResponse.toLowerCase();
    return lower.startsWith('inconsistent') ||
        lower.contains('mismatch') ||
        lower.contains('inconsistency') ||
        lower.contains('suspicious') ||
        lower.contains('does not match') ||
        lower.contains('contradict');
  }
}
