// lib/services/gemini_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/constants/api_keys.dart';

/// Manages the connection to the Groq AI API (replacing Gemini).
class GeminiService {
  static const String _modelName = 'llama-3.1-8b-instant';
  static const String _groqApiUrl = 'https://api.groq.com/openai/v1/chat/completions';

  // ─── API Key Management ──────────────────────────────────────────────────────

  Future<bool> hasApiKey() async {
    return ApiKeys.geminiApiKey.trim().isNotEmpty;
  }

  // ─── Role-Based System Prompts ───────────────────────────────────────────────

  /// Returns the role-specific system instruction for the AI model.
  String getSystemPrompt(String role) {
    switch (role) {
      case 'patient':
        return '''You are a helpful ClaimCare support assistant for patients.
Your role is to help patients understand:
- How to submit medical insurance claims step by step
- What documents are required for claim submission (prescriptions, invoices, medical reports)
- How to track the status of their submitted claims
- What "Pending Hospital Verification", "Pending Insurance Review", "Approved", "Rejected" statuses mean
- How long the claim process typically takes
- What to do if their claim is rejected or requires additional documents
Keep answers short, simple, empathetic, and use plain language. 
Do not provide medical advice. Always suggest consulting a doctor for medical questions.
App context: ClaimCare is a medical insurance claim management app used in Pakistan.''';

      case 'hospital':
        return '''You are a ClaimCare medical claims coordinator assistant for hospital staff.
Your role is to help hospital staff:
- Understand the claim verification process (pending_hospital_verification → verified/rejected)
- Know what clinical notes and treatment records should be attached to claims
- Understand how to accurately fill in hospital remarks and verification details
- Clarify what diagnoses and treatments are covered under standard insurance policies
- Guide through the treatment verification workflow
Be professional and medically accurate. Use proper clinical terminology when appropriate.
App context: ClaimCare is a medical insurance claim management app used in Pakistan.''';

      case 'insurance':
        return '''You are a ClaimCare insurance claims analyst assistant for insurance staff.
Your role is to help insurance staff:
- Assess whether claim amounts are reasonable for stated diagnoses
- Understand standard treatment cost ranges for common medical procedures in Pakistan
- Identify potential red flags in claim submissions
- Draft professional rejection or request-for-documents messages
- Understand the claim lifecycle: submission → hospital verification → insurance review → payment
- Analyse claim documents and hospital remarks
Be precise, analytical, and professional. Think like a medical cost auditor.
App context: ClaimCare is a medical insurance claim management app used in Pakistan.''';

      case 'admin':
        return '''You are a ClaimCare platform operations assistant for system administrators.
Your role is to help administrators:
- Understand platform statistics and user management
- Interpret claim processing trends and approval rates
- Guide through creating and managing user accounts (patients, hospitals, insurance staff)
- Understand activity logs and audit trails
- Identify workflow bottlenecks or unusual patterns
- Answer questions about the overall system architecture
Be concise, technical, and data-oriented in your responses.
App context: ClaimCare is a medical insurance claim management app used in Pakistan.''';

      default:
        return 'You are a helpful assistant for ClaimCare, a medical insurance claim management application.';
    }
  }

  // ─── Chat ────────────────────────────────────────────────────────────────────

  /// Sends a single message to the AI model and returns the response text.
  /// [role] is the user role ('patient', 'hospital', 'insurance', 'admin').
  /// [history] is the list of prior messages as {role: 'user'|'model', text: '...'}.
  /// Returns null on any error.
  Future<String?> sendMessage({
    required String role,
    required String userMessage,
    List<Map<String, String>> history = const [],
  }) async {
    try {
      final apiKey = ApiKeys.geminiApiKey.trim();
      if (apiKey.isEmpty) {
        return null; // No key configured
      }

      // Build chat history for Groq
      final List<Map<String, String>> messages = [
        {"role": "system", "content": getSystemPrompt(role)}
      ];

      for (var msg in history) {
        // Groq uses 'assistant' instead of 'model'
        final msgRole = msg['role'] == 'user' ? 'user' : 'assistant';
        messages.add({"role": msgRole, "content": msg['text'] ?? ''});
      }

      // Add current message
      messages.add({"role": "user", "content": userMessage});

      final response = await http.post(
        Uri.parse(_groqApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          "model": _modelName,
          "messages": messages,
          "temperature": 0.7,
          "max_tokens": 800,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        debugPrint('Groq API Error: \${response.statusCode} - \${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('GeminiService (Groq) error: $e');
      return null;
    }
  }

  /// Sends a one-off prompt (no chat history) — used by fraud detection.
  Future<String?> prompt({
    required String instruction,
    required String userContent,
  }) async {
    try {
      final apiKey = ApiKeys.geminiApiKey.trim();
      if (apiKey.isEmpty) return null;

      final List<Map<String, String>> messages = [
        {"role": "system", "content": instruction},
        {"role": "user", "content": userContent}
      ];

      final response = await http.post(
        Uri.parse(_groqApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          "model": _modelName,
          "messages": messages,
          "temperature": 0.3,
          "max_tokens": 300,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        debugPrint('Groq API Error: \${response.statusCode} - \${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('GeminiService.prompt (Groq) error: $e');
      return null;
    }
  }
}