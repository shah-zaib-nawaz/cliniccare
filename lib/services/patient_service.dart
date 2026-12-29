import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../core/services/demo_store.dart';
import '../firebase_options.dart';
import '../models/patient_model.dart';

class PatientService {
  final bool _useDemo = !DefaultFirebaseOptions.isConfigured;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<List<PatientModel>> fetchPatients() async {
    if (_useDemo) {
      return List.of(DemoStore.instance.patients)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    final snapshot = await _db
        .collection(ClinicCollections.patients)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((d) => PatientModel.fromMap(d.data(), d.id))
        .toList();
  }

  Future<String> generatePatientId() async {
    final randomPart = DateTime.now().millisecondsSinceEpoch % 100000;
    return 'PAT-${randomPart.toString().padLeft(5, '0')}';
  }

  Future<PatientModel> addPatient(PatientModel patient) async {
    if (_useDemo) {
      DemoStore.instance.patients.insert(0, patient);
      return patient;
    }
    await _db
        .collection(ClinicCollections.patients)
        .doc(patient.patientId)
        .set(patient.toMap());
    return patient;
  }

  Future<void> updatePatient(PatientModel patient) async {
    if (_useDemo) {
      final idx = DemoStore.instance.patients
          .indexWhere((p) => p.patientId == patient.patientId);
      if (idx != -1) {
        DemoStore.instance.patients[idx] = patient;
      }
      return;
    }
    await _db
        .collection(ClinicCollections.patients)
        .doc(patient.patientId)
        .update(patient.toMap());
  }

  Future<void> deletePatient(String patientId) async {
    if (_useDemo) {
      DemoStore.instance.patients.removeWhere((p) => p.patientId == patientId);
      return;
    }
    // Check for existing active appointments before deleting
    final activeAppointments = await _db
        .collection(ClinicCollections.appointments)
        .where('patientId', isEqualTo: patientId)
        .where('status', whereIn: [
      AppointmentStatus.pending,
      AppointmentStatus.confirmed,
      AppointmentStatus.checkedIn,
    ]).get();

    if (activeAppointments.docs.isNotEmpty) {
      throw Exception(
        'Cannot delete patient with active appointments. Cancel them first.',
      );
    }

    await _db.collection(ClinicCollections.patients).doc(patientId).delete();
  }
}
