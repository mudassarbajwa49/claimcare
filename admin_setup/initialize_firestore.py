import firebase_admin
from firebase_admin import credentials, firestore
import datetime

# Path to your service account key file
cred = credentials.Certificate('admin_setup/serviceAccountKey.json')
firebase_admin.initialize_app(cred)

db = firestore.client()

def seed_data():
    print("Initializing Firestore with sample data structure...")

    # 1. Sample User (already created manually maybe, but ensuring structure)
    user_ref = db.collection('users').document('sample_user_id')
    user_ref.set({
        'uid': 'sample_user_id',
        'fullName': 'Sample User',
        'email': 'sample@claimcare.com',
        'phone': '+1234567890',
        'role': 'patient',
        'status': 'active',
        'profileImageBase64': None,
        'profileImageType': None,
        'createdByAdminId': 'system',
        'createdAt': firestore.SERVER_TIMESTAMP,
        'updatedAt': firestore.SERVER_TIMESTAMP
    })

    # 2. Sample Patient
    patient_ref = db.collection('patients').document('sample_user_id')
    patient_ref.set({
        'userId': 'sample_user_id',
        'fullName': 'Sample User',
        'email': 'sample@claimcare.com',
        'phone': '+1234567890',
        'cnic': '12345-6789012-3',
        'dob': '1990-01-01',
        'gender': 'Male',
        'address': '123 Health St, Medical City',
        'insurancePolicyId': 'POL-999-001',
        'insuranceCompanyName': 'Mega Health Insurance',
        'emergencyContact': '+0987654321',
        'createdByAdminId': 'system',
        'createdAt': firestore.SERVER_TIMESTAMP,
        'updatedAt': firestore.SERVER_TIMESTAMP
    })

    # 3. Sample Hospital
    hospital_ref = db.collection('hospitals').document('sample_hospital_uid')
    hospital_ref.set({
        'userId': 'sample_hospital_uid',
        'hospitalName': 'City General Hospital',
        'doctorOrStaffName': 'Dr. Smith',
        'licenseNumber': 'HOSP-12345',
        'department': 'Cardiology',
        'address': '456 Hospital Ave, Downtown',
        'email': 'contact@cityhospital.com',
        'phone': '+1122334455',
        'verificationStatus': 'verified',
        'createdByAdminId': 'system',
        'createdAt': firestore.SERVER_TIMESTAMP,
        'updatedAt': firestore.SERVER_TIMESTAMP
    })

    # 4. Sample Insurance Staff
    insurance_ref = db.collection('insuranceStaff').document('sample_insurance_uid')
    insurance_ref.set({
        'userId': 'sample_insurance_uid',
        'companyName': 'Mega Health Insurance',
        'staffCode': 'INS-007',
        'department': 'Claims Review',
        'officeAddress': '789 Corporate Blvd, Finance District',
        'fullName': 'Alice Reviewer',
        'email': 'alice@megainsurance.com',
        'phone': '+1223344556',
        'verificationStatus': 'verified',
        'createdByAdminId': 'system',
        'createdAt': firestore.SERVER_TIMESTAMP,
        'updatedAt': firestore.SERVER_TIMESTAMP
    })

    # 5. Sample Claim
    claim_ref = db.collection('claims').document('sample_claim_doc_id')
    claim_ref.set({
        'claimId': 'CLAIM-2024-001',
        'patientId': 'sample_user_id',
        'patientUserId': 'sample_user_id',
        'patientName': 'Sample User',
        'patientEmail': 'sample@claimcare.com',
        'patientPhone': '+1234567890',
        'hospitalId': 'sample_hospital_uid',
        'hospitalUserId': 'sample_hospital_uid',
        'hospitalName': 'City General Hospital',
        'insuranceCompanyName': 'Mega Health Insurance',
        'policyId': 'POL-999-001',
        'diagnosis': 'Seasonal Flu',
        'treatmentDescription': 'General checkup and prescribed medication.',
        'treatmentDate': '2024-05-01',
        'claimAmount': 1500.0,
        'approvedAmount': None,
        'description': 'Submitted via mobile app.',
        'status': 'submitted',
        'hospitalVerificationStatus': 'pending',
        'insuranceReviewStatus': 'pending',
        'paymentStatus': 'pending',
        'rejectionReason': None,
        'insuranceRemarks': None,
        'hospitalRemarks': None,
        'createdBy': 'sample_user_id',
        'submittedAt': firestore.SERVER_TIMESTAMP,
        'updatedAt': firestore.SERVER_TIMESTAMP
    })

    # 6. Sample Activity Log
    log_ref = db.collection('activityLogs').document()
    log_ref.set({
        'userId': 'sample_user_id',
        'userRole': 'patient',
        'action': 'claim_submitted',
        'description': 'Patient submitted a new claim for Seasonal Flu.',
        'metadata': {'claimId': 'CLAIM-2024-001'},
        'timestamp': firestore.SERVER_TIMESTAMP
    })

    # 7. Sample Notification
    notif_ref = db.collection('notifications').document()
    notif_ref.set({
        'userId': 'sample_user_id',
        'title': 'Claim Received',
        'message': 'Your claim CLAIM-2024-001 has been received and is pending hospital verification.',
        'type': 'claim_submitted',
        'isRead': False,
        'createdAt': firestore.SERVER_TIMESTAMP
    })

    print("Success! Firestore collections and fields initialized.")

if __name__ == "__main__":
    seed_data()
