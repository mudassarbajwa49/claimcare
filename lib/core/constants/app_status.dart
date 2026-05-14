// lib/core/constants/app_status.dart

class ClaimStatus {
  static const String draft = 'draft';
  static const String submitted = 'submitted';
  static const String pendingHospitalVerification = 'pending_hospital_verification';
  static const String hospitalVerified = 'hospital_verified';
  static const String hospitalRejected = 'hospital_rejected';
  static const String pendingInsuranceReview = 'pending_insurance_review';
  static const String additionalDocumentsRequired = 'additional_documents_required';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
  static const String paymentProcessing = 'payment_processing';
  static const String paid = 'paid';
  static const String completed = 'completed';

  static String getLabel(String status) {
    switch (status) {
      case draft:
        return 'Draft';
      case submitted:
        return 'Submitted';
      case pendingHospitalVerification:
        return 'Pending Hospital Verification';
      case hospitalVerified:
        return 'Hospital Verified';
      case hospitalRejected:
        return 'Hospital Rejected';
      case pendingInsuranceReview:
        return 'Pending Insurance Review';
      case additionalDocumentsRequired:
        return 'Additional Documents Required';
      case approved:
        return 'Approved';
      case rejected:
        return 'Rejected';
      case paymentProcessing:
        return 'Payment Processing';
      case paid:
        return 'Paid';
      case completed:
        return 'Completed';
      default:
        return status;
    }
  }
}

class HospitalVerificationStatus {
  static const String pending = 'pending';
  static const String verified = 'verified';
  static const String rejected = 'rejected';
}

class InsuranceReviewStatus {
  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
  static const String additionalRequired = 'additional_required';
}

class PaymentStatus {
  static const String pending = 'pending';
  static const String processing = 'processing';
  static const String paid = 'paid';
}

class UserStatus {
  static const String active = 'active';
  static const String pending = 'pending';
  static const String blocked = 'blocked';
}

class UserRole {
  static const String admin = 'admin';
  static const String patient = 'patient';
  static const String hospital = 'hospital';
  static const String insurance = 'insurance';

  static String getDisplayName(String role) {
    switch (role) {
      case admin:
        return 'Admin';
      case patient:
        return 'Patient';
      case hospital:
        return 'Hospital/Doctor';
      case insurance:
        return 'Insurance Staff';
      default:
        return role;
    }
  }
}

class NotificationType {
  static const String claimSubmitted = 'claim_submitted';
  static const String claimUpdated = 'claim_updated';
  static const String claimVerified = 'claim_verified';
  static const String claimRejectedHospital = 'claim_rejected_hospital';
  static const String claimApproved = 'claim_approved';
  static const String claimRejectedInsurance = 'claim_rejected_insurance';
  static const String additionalDocsRequired = 'additional_docs_required';
  static const String paymentProcessing = 'payment_processing';
  static const String paymentPaid = 'payment_paid';
  static const String accountCreated = 'account_created';
  static const String accountBlocked = 'account_blocked';
  static const String accountActivated = 'account_activated';
  static const String profileUpdated = 'profile_updated';
  static const String documentUploaded = 'document_uploaded';
}

class ActivityAction {
  static const String adminCreatedUser = 'admin_created_user';
  static const String userLoggedIn = 'user_logged_in';
  static const String claimSubmitted = 'claim_submitted';
  static const String claimUpdated = 'claim_updated';
  static const String documentUploaded = 'document_uploaded';
  static const String hospitalVerifiedClaim = 'hospital_verified_claim';
  static const String hospitalRejectedClaim = 'hospital_rejected_claim';
  static const String insuranceApprovedClaim = 'insurance_approved_claim';
  static const String insuranceRejectedClaim = 'insurance_rejected_claim';
  static const String insuranceRequestedDocuments = 'insurance_requested_documents';
  static const String paymentProcessed = 'payment_processed';
  static const String adminBlockedUser = 'admin_blocked_user';
  static const String adminActivatedUser = 'admin_activated_user';
  static const String profileUpdated = 'profile_updated';
  static const String statusOverridden = 'status_overridden';
}
