import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../core/services/demo_store.dart';
import '../core/utils/date_utils.dart';
import '../firebase_options.dart';
import '../models/appointment_model.dart';

class AppointmentService {
  final bool _useDemo = !DefaultFirebaseOptions.isConfigured;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<List<AppointmentModel>> fetchAppointments({String? doctorId}) async {
    if (_useDemo) {
      var list = List<AppointmentModel>.of(DemoStore.instance.appointments);
      if (doctorId != null) {
        list = list.where((a) => a.doctorId == doctorId).toList();
      }
      list.sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));
      return list;
    }

    Query<Map<String, dynamic>> query =
        _db.collection(ClinicCollections.appointments);
    if (doctorId != null) {
      query = query.where('doctorId', isEqualTo: doctorId);
    }
    final snapshot = await query.get();
    final list = snapshot.docs
        .map((d) => AppointmentModel.fromMap(d.data(), d.id))
        .toList();
    list.sort((a, b) => b.appointmentDate.compareTo(a.appointmentDate));
    return list;
  }

  /// Books an appointment atomically. Prevents double-booking for both doctor
  /// and patient on the same date and start time.
  Future<AppointmentModel> bookAppointment(AppointmentModel appointment) async {
    final dateKey = AppDateUtils.toIsoDate(appointment.appointmentDate);
    final doctorLockId =
        'lock_${appointment.doctorId}_${dateKey}_${appointment.startTime}';

    if (_useDemo) {
      final doctorConflict = DemoStore.instance.appointments.any((a) =>
          a.doctorId == appointment.doctorId &&
          AppDateUtils.isSameDay(a.appointmentDate, appointment.appointmentDate) &&
          a.startTime == appointment.startTime &&
          a.status != AppointmentStatus.cancelled);
      if (doctorConflict) {
        throw Exception('This time slot is already booked for the doctor.');
      }

      final patientConflict = DemoStore.instance.appointments.any((a) =>
          a.patientId == appointment.patientId &&
          AppDateUtils.isSameDay(a.appointmentDate, appointment.appointmentDate) &&
          a.startTime == appointment.startTime &&
          a.status != AppointmentStatus.cancelled);
      if (patientConflict) {
        throw Exception('Patient already has an appointment at this time.');
      }

      DemoStore.instance.appointments.insert(0, appointment);
      return appointment;
    }

    // Use Firestore transaction with a deterministic slot lock document
    final lockRef = _db.collection('appointmentSlotLocks').doc(doctorLockId);
    final apptRef = _db
        .collection(ClinicCollections.appointments)
        .doc(appointment.appointmentId);

    // Pre-check patient conflict
    final patientDayAppts = await _db
        .collection(ClinicCollections.appointments)
        .where('patientId', isEqualTo: appointment.patientId)
        .where('startTime', isEqualTo: appointment.startTime)
        .get();

    final hasPatientConflict = patientDayAppts.docs.any((d) {
      final existing = AppointmentModel.fromMap(d.data(), d.id);
      return AppDateUtils.isSameDay(
              existing.appointmentDate, appointment.appointmentDate) &&
          existing.status != AppointmentStatus.cancelled;
    });
    if (hasPatientConflict) {
      throw Exception('Patient already has an appointment at this time.');
    }

    await _db.runTransaction((tx) async {
      final lockSnap = await tx.get(lockRef);
      if (lockSnap.exists && (lockSnap.data()?['isActive'] == true)) {
        throw Exception('This time slot was just booked by someone else.');
      }
      tx.set(lockRef, {
        'appointmentId': appointment.appointmentId,
        'doctorId': appointment.doctorId,
        'date': dateKey,
        'startTime': appointment.startTime,
        'isActive': true,
      });
      tx.set(apptRef, appointment.toMap());
    });

    return appointment;
  }

  Future<void> updateStatus(AppointmentModel appointment, String newStatus) async {
    final dateKey = AppDateUtils.toIsoDate(appointment.appointmentDate);
    final doctorLockId =
        'lock_${appointment.doctorId}_${dateKey}_${appointment.startTime}';

    if (_useDemo) {
      final idx = DemoStore.instance.appointments
          .indexWhere((a) => a.appointmentId == appointment.appointmentId);
      if (idx != -1) {
        DemoStore.instance.appointments[idx] =
            appointment.copyWith(status: newStatus);
      }
      return;
    }

    final batch = _db.batch();
    batch.update(
      _db.collection(ClinicCollections.appointments).doc(appointment.appointmentId),
      {'status': newStatus},
    );
    if (newStatus == AppointmentStatus.cancelled) {
      batch.delete(_db.collection('appointmentSlotLocks').doc(doctorLockId));
    }
    await batch.commit();
  }

  Future<void> updateAppointment(AppointmentModel appointment) async {
    if (_useDemo) {
      final idx = DemoStore.instance.appointments
          .indexWhere((a) => a.appointmentId == appointment.appointmentId);
      if (idx != -1) DemoStore.instance.appointments[idx] = appointment;
      return;
    }
    await _db
        .collection(ClinicCollections.appointments)
        .doc(appointment.appointmentId)
        .update(appointment.toMap());
  }
}
