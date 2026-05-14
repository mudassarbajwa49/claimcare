// lib/core/constants/app_strings.dart

class AppStrings {
  // App Info
  static const String appName = 'ClaimCare';
  static const String appTagline = 'Smart Medical Claim Management';

  // Auth
  static const String login = 'Login';
  static const String logout = 'Logout';
  static const String forgotPassword = 'Forgot Password?';
  static const String emailLabel = 'Email Address';
  static const String passwordLabel = 'Password';
  static const String resetPassword = 'Reset Password';
  static const String sendResetEmail = 'Send Reset Email';

  // Dashboard titles
  static const String adminDashboard = 'Admin Dashboard';
  static const String patientDashboard = 'My Dashboard';
  static const String hospitalDashboard = 'Hospital Dashboard';
  static const String insuranceDashboard = 'Insurance Dashboard';

  // Navigation
  static const String dashboard = 'Dashboard';
  static const String claims = 'Claims';
  static const String notifications = 'Notifications';
  static const String profile = 'Profile';
  static const String reports = 'Reports';
  static const String settings = 'Settings';
  static const String activityLogs = 'Activity Logs';
  static const String manageUsers = 'Manage Users';
  static const String createUser = 'Create User Account';
  static const String allClaims = 'All Claims';
  static const String help = 'Help & FAQ';

  // Claim Actions
  static const String submitClaim = 'Submit New Claim';
  static const String claimHistory = 'Claim History';
  static const String verifyClaim = 'Verify Treatment';
  static const String approveClaim = 'Approve Claim';
  static const String rejectClaim = 'Reject Claim';
  static const String requestDocuments = 'Request Additional Documents';
  static const String markPaid = 'Mark as Paid';
  static const String markProcessing = 'Mark Payment Processing';

  // Roles
  static const String roleAdmin = 'admin';
  static const String rolePatient = 'patient';
  static const String roleHospital = 'hospital';
  static const String roleInsurance = 'insurance';

  static const String roleAdminDisplay = 'Admin';
  static const String rolePatientDisplay = 'Patient';
  static const String roleHospitalDisplay = 'Hospital/Doctor';
  static const String roleInsuranceDisplay = 'Insurance Staff';

  // Status
  static const String statusActive = 'active';
  static const String statusPending = 'pending';
  static const String statusBlocked = 'blocked';

  // Success Messages
  static const String loginSuccess = 'Login successful. Welcome to your dashboard.';
  static const String claimSubmitted = 'Claim submitted successfully.';
  static const String userCreated = 'User account created successfully.';
  static const String recordUpdated = 'Record updated successfully.';
  static const String paymentProcessed = 'Payment marked as processed successfully.';
  static const String passwordResetSent = 'Password reset email sent. Please check your inbox.';
  static const String profileUpdated = 'Profile updated successfully.';
  static const String claimVerified = 'Claim verified successfully.';
  static const String claimApproved = 'Claim approved successfully.';
  static const String claimRejected = 'Claim has been rejected.';
  static const String documentUploaded = 'Document uploaded successfully.';

  // Error Messages
  static const String invalidCredentials = 'Invalid email or password. Please try again.';
  static const String accountBlocked = 'This account has been blocked. Please contact Admin.';
  static const String noUserProfile = 'No user profile found. Please contact Admin.';
  static const String networkError = 'Network error. Please check your internet connection.';
  static const String fillRequired = 'Please fill out all required fields before submitting.';
  static const String unsupportedFile = 'Unsupported file format. Please upload PDF, JPG, JPEG, or PNG files only.';
  static const String imageTooLarge = 'Image is too large. Please upload a smaller image.';
  static const String claimSubmitError = 'Claim submission failed. Please check your internet connection and try again.';
  static const String accessDenied = 'Access denied. You do not have permission to view this page.';
  static const String adminOnlyCreate = 'Access denied. Only admin can create user accounts.';
  static const String negativeAmount = 'Claim amount must be greater than zero.';
  static const String passwordMismatch = 'Passwords do not match.';
  static const String passwordTooShort = 'Password must be at least 6 characters.';
  static const String rejectionReasonRequired = 'Please provide a rejection reason.';
  static const String amountRequired = 'Please enter the approved amount.';

  // Document Types
  static const String docMedicalBill = 'Medical Bill';
  static const String docPrescription = 'Prescription';
  static const String docDischargeSummary = 'Discharge Summary';
  static const String docLabReport = 'Lab Report';
  static const String docMedicalCertificate = 'Medical Certificate';
  static const String docTreatmentCertificate = 'Treatment Certificate';
  static const String docHospitalInvoice = 'Hospital Invoice';
  static const String docDischargeRecord = 'Discharge Record';
  static const String docAdditional = 'Additional Document';

  // Generic
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String save = 'Save';
  static const String submit = 'Submit';
  static const String update = 'Update';
  static const String delete = 'Delete';
  static const String view = 'View';
  static const String search = 'Search...';
  static const String filter = 'Filter';
  static const String noData = 'No data found.';
  static const String loading = 'Loading...';
  static const String retry = 'Retry';
  static const String close = 'Close';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String viewAll = 'View All';
  static const String back = 'Back';
  static const String next = 'Next';
  static const String done = 'Done';
  static const String selectDate = 'Select Date';
  static const String optional = '(Optional)';
  static const String required = '*';
}
