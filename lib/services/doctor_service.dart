import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../core/services/demo_store.dart';
import '../firebase_options.dart';
import '../models/doctor_model.dart';
import '../models/doctor_schedule_model.dart';
import '../models/receptionist_model.dart';
import 'auth_service.dart';

class DoctorService {
  final bool _useDemo = !DefaultFirebaseOptions.isConfigured;
  final AuthService _authService = AuthService();
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<List<DoctorModel>> fetchDoctors() async {
    if (_useDemo) {
      return List.of(DemoStore.instance.doctors);
    }
    final snapshot = await _db.collection(ClinicCollections.doctors).get();
    return snapshot.docs
        .map((d) => DoctorModel.fromMap(d.data(), d.id))
        .toList();
  }

  Future<DoctorModel?> fetchDoctorByUserId(String userId) async {
    if (_useDemo) {
      final matches =
          DemoStore.instance.doctors.where((d) => d.userId == userId);
      return matches.isNotEmpty ? matches.first : null;
    }
    final snapshot = await _db
        .collection(ClinicCollections.doctors)
        .where('userId', isEqualTo: userId)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return DoctorModel.fromMap(
        snapshot.docs.first.data(), snapshot.docs.first.id);
  }

  Future<DoctorModel> createDoctor({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String specialization,
    required String qualification,
    required int experience,
    required double consultationFee,
  }) async {
    final user = await _authService.createStaffAccount(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
      role: UserRoles.doctor,
    );

    final doctorId =
        'DOC-${(DateTime.now().millisecondsSinceEpoch % 100000).toString().padLeft(5, '0')}';

    final doctor = DoctorModel(
      doctorId: doctorId,
      userId: user.uid,
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      specialization: specialization,
      qualification: qualification.trim(),
      experience: experience,
      consultationFee: consultationFee,
      availability: true,
    );

    if (_useDemo) {
      DemoStore.instance.doctors.add(doctor);
      for (final day in MedicalConstants.daysOfWeek) {
        DemoStore.instance.schedules.add(
          DoctorScheduleModel(
            scheduleId: '$doctorId-$day',
            doctorId: doctorId,
            dayOfWeek: day,
            startTime: '09:00',
            endTime: '17:00',
            breakStart: '13:00',
            breakEnd: '14:00',
            slotDuration: 30,
            isAvailable: day != 'Sunday',
          ),
        );
      }
      return doctor;
    }

    await _db
        .collection(ClinicCollections.doctors)
        .doc(doctorId)
        .set(doctor.toMap());

    final batch = _db.batch();
    for (final day in MedicalConstants.daysOfWeek) {
      final scheduleId = '$doctorId-$day';
      final schedule = DoctorScheduleModel(
        scheduleId: scheduleId,
        doctorId: doctorId,
        dayOfWeek: day,
        startTime: '09:00',
        endTime: '17:00',
        breakStart: '13:00',
        breakEnd: '14:00',
        slotDuration: 30,
        isAvailable: day != 'Sunday',
      );
      batch.set(
        _db.collection(ClinicCollections.doctorSchedules).doc(scheduleId),
        schedule.toMap(),
      );
    }
    await batch.commit();
    return doctor;
  }

  Future<void> updateDoctor(DoctorModel doctor) async {
    if (_useDemo) {
      final idx = DemoStore.instance.doctors
          .indexWhere((d) => d.doctorId == doctor.doctorId);
      if (idx != -1) DemoStore.instance.doctors[idx] = doctor;
      return;
    }
    await _db
        .collection(ClinicCollections.doctors)
        .doc(doctor.doctorId)
        .update(doctor.toMap());
  }

  Future<void> toggleDoctorStatus(DoctorModel doctor, bool isActive) async {
    await updateDoctor(doctor.copyWith(availability: isActive));
    await _authService.setUserActiveStatus(doctor.userId, isActive);
  }

  Future<void> deleteDoctor(DoctorModel doctor) async {
    if (_useDemo) {
      DemoStore.instance.doctors
          .removeWhere((d) => d.doctorId == doctor.doctorId);
      DemoStore.instance.schedules
          .removeWhere((s) => s.doctorId == doctor.doctorId);
      return;
    }
    await _db
        .collection(ClinicCollections.doctors)
        .doc(doctor.doctorId)
        .delete();
    await _authService.setUserActiveStatus(doctor.userId, false);
  }

  Future<List<DoctorScheduleModel>> fetchSchedulesForDoctor(
      String doctorId) async {
    if (_useDemo) {
      return DemoStore.instance.schedules
          .where((s) => s.doctorId == doctorId)
          .toList();
    }
    final snapshot = await _db
        .collection(ClinicCollections.doctorSchedules)
        .where('doctorId', isEqualTo: doctorId)
        .get();
    return snapshot.docs
        .map((d) => DoctorScheduleModel.fromMap(d.data(), d.id))
        .toList();
  }

  Future<void> saveSchedule(DoctorScheduleModel schedule) async {
    if (_useDemo) {
      final idx = DemoStore.instance.schedules
          .indexWhere((s) => s.scheduleId == schedule.scheduleId);
      if (idx != -1) {
        DemoStore.instance.schedules[idx] = schedule;
      } else {
        DemoStore.instance.schedules.add(schedule);
      }
      return;
    }
    await _db
        .collection(ClinicCollections.doctorSchedules)
        .doc(schedule.scheduleId)
        .set(schedule.toMap());
  }

  // Receptionist Management
  Future<List<ReceptionistModel>> fetchReceptionists() async {
    if (_useDemo) {
      return List.of(DemoStore.instance.receptionists);
    }
    final snapshot =
        await _db.collection(ClinicCollections.receptionists).get();
    return snapshot.docs
        .map((d) => ReceptionistModel.fromMap(d.data(), d.id))
        .toList();
  }

  Future<ReceptionistModel> createReceptionist({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final user = await _authService.createStaffAccount(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
      role: UserRoles.receptionist,
    );
    final recId =
        'REC-${(DateTime.now().millisecondsSinceEpoch % 100000).toString().padLeft(5, '0')}';
    final rec = ReceptionistModel(
      receptionistId: recId,
      userId: user.uid,
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      isActive: true,
      createdAt: DateTime.now(),
    );

    if (_useDemo) {
      DemoStore.instance.receptionists.add(rec);
      return rec;
    }
    await _db
        .collection(ClinicCollections.receptionists)
        .doc(recId)
        .set(rec.toMap());
    return rec;
  }

  Future<void> updateReceptionist(ReceptionistModel rec) async {
    if (_useDemo) {
      final idx = DemoStore.instance.receptionists
          .indexWhere((r) => r.receptionistId == rec.receptionistId);
      if (idx != -1) DemoStore.instance.receptionists[idx] = rec;
      return;
    }
    await _db
        .collection(ClinicCollections.receptionists)
        .doc(rec.receptionistId)
        .update(rec.toMap());
    await _authService.setUserActiveStatus(rec.userId, rec.isActive);
  }
}
