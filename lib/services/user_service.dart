// lib/services/user_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/patient_model.dart';
import '../models/hospital_model.dart';
import '../models/insurance_staff_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ---------- Users ----------

  Future<UserModel?> getUserById(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> createUserDoc(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).set(data);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('users').doc(uid).update(data);
  }

  Future<void> updateUserStatus(String uid, String status) async {
    await _firestore.collection('users').doc(uid).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateProfileImage(
    String uid,
    String base64,
    String type,
  ) async {
    await _firestore.collection('users').doc(uid).update({
      'profileImageBase64': base64,
      'profileImageType': type,
      'profileImageUpdatedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<UserModel>> getAllUsersStream() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => UserModel.fromMap(d.data(), d.id)).toList());
  }

  Future<List<UserModel>> getAllUsers() async {
    final snap = await _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map((d) => UserModel.fromMap(d.data(), d.id)).toList();
  }

  Future<List<UserModel>> getUsersByRole(String role) async {
    final snap = await _firestore
        .collection('users')
        .where('role', isEqualTo: role)
        .get();
    return snap.docs.map((d) => UserModel.fromMap(d.data(), d.id)).toList();
  }

  // ---------- Patients ----------

  Future<PatientModel?> getPatientByUserId(String userId) async {
    final snap = await _firestore
        .collection('patients')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return PatientModel.fromMap(snap.docs.first.data(), snap.docs.first.id);
  }

  Future<void> createPatientDoc(String docId, Map<String, dynamic> data) async {
    await _firestore.collection('patients').doc(docId).set(data);
  }

  Future<void> updatePatient(String docId, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('patients').doc(docId).update(data);
  }

  Future<List<PatientModel>> getAllPatients() async {
    final snap = await _firestore.collection('patients').orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) => PatientModel.fromMap(d.data(), d.id)).toList();
  }

  // ---------- Hospitals ----------

  Future<HospitalModel?> getHospitalByUserId(String userId) async {
    final snap = await _firestore
        .collection('hospitals')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return HospitalModel.fromMap(snap.docs.first.data(), snap.docs.first.id);
  }

  Future<void> createHospitalDoc(String docId, Map<String, dynamic> data) async {
    await _firestore.collection('hospitals').doc(docId).set(data);
  }

  Future<void> updateHospital(String docId, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('hospitals').doc(docId).update(data);
  }

  Future<List<HospitalModel>> getAllHospitals() async {
    final snap = await _firestore.collection('hospitals').orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) => HospitalModel.fromMap(d.data(), d.id)).toList();
  }

  // ---------- Insurance Staff ----------

  Future<InsuranceStaffModel?> getInsuranceStaffByUserId(String userId) async {
    final snap = await _firestore
        .collection('insuranceStaff')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return InsuranceStaffModel.fromMap(snap.docs.first.data(), snap.docs.first.id);
  }

  Future<void> createInsuranceStaffDoc(String docId, Map<String, dynamic> data) async {
    await _firestore.collection('insuranceStaff').doc(docId).set(data);
  }

  Future<void> updateInsuranceStaff(String docId, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('insuranceStaff').doc(docId).update(data);
  }

  Future<List<InsuranceStaffModel>> getAllInsuranceStaff() async {
    final snap = await _firestore.collection('insuranceStaff').orderBy('createdAt', descending: true).get();
    return snap.docs.map((d) => InsuranceStaffModel.fromMap(d.data(), d.id)).toList();
  }
}
