// lib/app/routes.dart
import 'package:flutter/material.dart';

// Auth
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/forgot_password_screen.dart';

// Admin
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/create_user_account_screen.dart';
import '../screens/admin/manage_users_screen.dart';
import '../screens/admin/manage_patients_screen.dart';
import '../screens/admin/manage_hospitals_screen.dart';
import '../screens/admin/manage_insurance_staff_screen.dart';
import '../screens/admin/all_claims_screen.dart';
import '../screens/admin/admin_claim_detail_screen.dart';
import '../screens/admin/reports_screen.dart';
import '../screens/admin/activity_logs_screen.dart';
import '../screens/admin/admin_notifications_screen.dart';
import '../screens/admin/admin_profile_screen.dart';

// Patient
import '../screens/patient/patient_dashboard_screen.dart';
import '../screens/patient/submit_claim_screen.dart';
import '../screens/patient/claim_history_screen.dart';
import '../screens/patient/patient_claim_detail_screen.dart';
import '../screens/patient/patient_notifications_screen.dart';
import '../screens/patient/patient_profile_screen.dart';
import '../screens/patient/patient_help_screen.dart';

// Hospital
import '../screens/hospital/hospital_dashboard_screen.dart';
import '../screens/hospital/assigned_claims_screen.dart';
import '../screens/hospital/hospital_claim_detail_screen.dart';
import '../screens/hospital/treatment_verification_screen.dart';
import '../models/claim_model.dart';
import '../screens/hospital/upload_treatment_record_screen.dart';
import '../screens/hospital/hospital_notifications_screen.dart';
import '../screens/hospital/hospital_profile_screen.dart';

// Insurance
import '../screens/insurance/insurance_dashboard_screen.dart';
import '../screens/insurance/insurance_claims_screen.dart';
import '../screens/insurance/insurance_claim_detail_screen.dart';
import '../screens/insurance/approve_claim_screen.dart';
import '../screens/insurance/reject_claim_screen.dart';
import '../screens/insurance/request_documents_screen.dart';
import '../screens/insurance/payment_processing_screen.dart';
import '../screens/insurance/insurance_reports_screen.dart';
import '../screens/insurance/insurance_notifications_screen.dart';
import '../screens/insurance/insurance_profile_screen.dart';

// Shared
import '../screens/shared/access_denied_screen.dart';
import '../screens/shared/settings_screen.dart';
import '../screens/shared/ai_chat_screen.dart';
import '../screens/shared/claim_messages_screen.dart';

class AppRoutes {
  // Auth
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';

  // Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String createUser = '/admin/create-user';
  static const String manageUsers = '/admin/manage-users';
  static const String managePatients = '/admin/manage-patients';
  static const String manageHospitals = '/admin/manage-hospitals';
  static const String manageInsuranceStaff = '/admin/manage-insurance-staff';
  static const String allClaims = '/admin/all-claims';
  static const String adminClaimDetail = '/admin/claim-detail';
  static const String reports = '/admin/reports';
  static const String activityLogs = '/admin/activity-logs';
  static const String adminNotifications = '/admin/notifications';
  static const String adminProfile = '/admin/profile';

  // Patient
  static const String patientDashboard = '/patient/dashboard';
  static const String submitClaim = '/patient/submit-claim';
  static const String claimHistory = '/patient/claim-history';
  static const String patientClaimDetail = '/patient/claim-detail';
  static const String patientNotifications = '/patient/notifications';
  static const String patientProfile = '/patient/profile';
  static const String patientHelp = '/patient/help';

  // Hospital
  static const String hospitalDashboard = '/hospital/dashboard';
  static const String assignedClaims = '/hospital/assigned-claims';
  static const String hospitalClaimDetail = '/hospital/claim-detail';
  static const String treatmentVerification = '/hospital/treatment-verification';
  static const String uploadTreatmentRecord = '/hospital/upload-treatment-record';
  static const String hospitalNotifications = '/hospital/notifications';
  static const String hospitalProfile = '/hospital/profile';

  // Insurance
  static const String insuranceDashboard = '/insurance/dashboard';
  static const String insuranceClaims = '/insurance/claims';
  static const String insuranceClaimDetail = '/insurance/claim-detail';
  static const String approveClaim = '/insurance/approve-claim';
  static const String rejectClaim = '/insurance/reject-claim';
  static const String requestDocuments = '/insurance/request-documents';
  static const String paymentProcessing = '/insurance/payment-processing';
  static const String insuranceReports = '/insurance/reports';
  static const String insuranceNotifications = '/insurance/notifications';
  static const String insuranceProfile = '/insurance/profile';

  // Shared
  static const String accessDenied = '/access-denied';
  static const String settings = '/settings';
  static const String aiChat = '/chat';
  static const String claimMessages = '/claim/messages';

  static Map<String, WidgetBuilder> get routes => {
    splash: (_) => const SplashScreen(),
    onboarding: (_) => const OnboardingScreen(),
    login: (_) => const LoginScreen(),
    forgotPassword: (_) => const ForgotPasswordScreen(),

    // Admin
    adminDashboard: (_) => const AdminDashboardScreen(),
    createUser: (_) => const CreateUserAccountScreen(),
    manageUsers: (_) => const ManageUsersScreen(),
    managePatients: (_) => const ManagePatientsScreen(),
    manageHospitals: (_) => const ManageHospitalsScreen(),
    manageInsuranceStaff: (_) => const ManageInsuranceStaffScreen(),
    allClaims: (_) => const AllClaimsScreen(),
    adminClaimDetail: (_) => const AdminClaimDetailScreen(),
    reports: (_) => const ReportsScreen(),
    activityLogs: (_) => const ActivityLogsScreen(),
    adminNotifications: (_) => const AdminNotificationsScreen(),
    adminProfile: (_) => const AdminProfileScreen(),

    // Patient
    patientDashboard: (_) => const PatientDashboardScreen(),
    submitClaim: (_) => const SubmitClaimScreen(),
    claimHistory: (_) => const ClaimHistoryScreen(),
    patientClaimDetail: (_) => const PatientClaimDetailScreen(),
    patientNotifications: (_) => const PatientNotificationsScreen(),
    patientProfile: (_) => const PatientProfileScreen(),
    patientHelp: (_) => const PatientHelpScreen(),

    // Hospital
    hospitalDashboard: (_) => const HospitalDashboardScreen(),
    assignedClaims: (_) => const AssignedClaimsScreen(),
    hospitalClaimDetail: (_) => const HospitalClaimDetailScreen(),
    // treatmentVerification requires a ClaimModel argument — handled in onGenerateRoute
    uploadTreatmentRecord: (_) => const UploadTreatmentRecordScreen(),
    hospitalNotifications: (_) => const HospitalNotificationsScreen(),
    hospitalProfile: (_) => const HospitalProfileScreen(),

    // Insurance
    insuranceDashboard: (_) => const InsuranceDashboardScreen(),
    insuranceClaims: (_) => const InsuranceClaimsScreen(),
    insuranceClaimDetail: (_) => const InsuranceClaimDetailScreen(),
    approveClaim: (_) => const ApproveClaimScreen(),
    // rejectClaim, requestDocuments, paymentProcessing require a ClaimModel — handled in onGenerateRoute
    insuranceReports: (_) => const InsuranceReportsScreen(),
    insuranceNotifications: (_) => const InsuranceNotificationsScreen(),
    insuranceProfile: (_) => const InsuranceProfileScreen(),

    // Shared
    accessDenied: (_) => const AccessDeniedScreen(),
    settings: (_) => const SettingsScreen(),
    aiChat: (_) => const AIChatScreen(),
    // claimMessages requires a ClaimModel argument — handled in onGenerateRoute
  };

  /// Handles routes that require arguments (e.g. ClaimModel) which cannot
  /// be constructed in the static [routes] map.
  static Route<dynamic>? generateRoute(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case treatmentVerification:
        if (args is ClaimModel) {
          return MaterialPageRoute(
            builder: (_) => TreatmentVerificationScreen(claim: args),
            settings: settings,
          );
        }
        break;
      case rejectClaim:
        if (args is ClaimModel) {
          return MaterialPageRoute(
            builder: (_) => RejectClaimScreen(claim: args),
            settings: settings,
          );
        }
        break;
      case requestDocuments:
        if (args is ClaimModel) {
          return MaterialPageRoute(
            builder: (_) => RequestDocumentsScreen(claim: args),
            settings: settings,
          );
        }
        break;
      case paymentProcessing:
        if (args is ClaimModel) {
          return MaterialPageRoute(
            builder: (_) => PaymentProcessingScreen(claim: args),
            settings: settings,
          );
        }
        break;
      case claimMessages:
        if (args is ClaimModel) {
          return MaterialPageRoute(
            builder: (_) => const ClaimMessagesScreen(),
            settings: settings,
          );
        }
        break;
    }
    return null; // falls through to onUnknownRoute
  }
}
