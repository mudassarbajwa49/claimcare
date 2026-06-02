// lib/models/fraud_risk_model.dart

/// Risk level constants to avoid magic strings throughout the app.
class FraudRiskLevel {
  static const String low = 'Low';
  static const String medium = 'Medium';
  static const String high = 'High';
}

/// Represents the result of a fraud risk analysis on a claim.
/// Contains both rules-based triggers and an optional AI semantic summary.
class FraudRiskModel {
  /// 'Low', 'Medium', or 'High'
  final String riskLevel;

  /// A score from 0.0 (no risk) to 100.0 (maximum risk)
  final double riskScore;

  /// List of human-readable rule violations that were triggered
  final List<String> triggeredRules;

  /// Optional AI-generated semantic assessment text
  final String? aiSummary;

  /// Whether the AI was able to run (API key present and call succeeded)
  final bool aiChecked;

  const FraudRiskModel({
    required this.riskLevel,
    required this.riskScore,
    required this.triggeredRules,
    this.aiSummary,
    this.aiChecked = false,
  });

  bool get isHighRisk => riskLevel == FraudRiskLevel.high;
  bool get isMediumRisk => riskLevel == FraudRiskLevel.medium;
  bool get isLowRisk => riskLevel == FraudRiskLevel.low;
  bool get hasTriggeredRules => triggeredRules.isNotEmpty;

  /// A clean model representing no risk (used as a default/placeholder).
  static FraudRiskModel get noRisk => const FraudRiskModel(
        riskLevel: FraudRiskLevel.low,
        riskScore: 0.0,
        triggeredRules: [],
        aiChecked: false,
      );
}
