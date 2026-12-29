import '../../core/constants/app_constants.dart';
import '../../models/appointment_model.dart';
import '../../models/doctor_model.dart';
import '../../models/doctor_schedule_model.dart';
import '../../models/notification_model.dart';
import '../../models/patient_model.dart';
import '../../models/payment_model.dart';
import '../../models/prescription_model.dart';
import '../../models/receptionist_model.dart';
import '../../models/user_model.dart';
import '../../models/visit_model.dart';

/// Clearly separated in-memory store used ONLY when Firebase is not yet configured
/// (`DefaultFirebaseOptions.isConfigured == false`).
class DemoStore {
  DemoStore._() {
    _seed();
  }
  static final DemoStore instance = DemoStore._();

  final List<UserModel> users = [];
  final List<DoctorModel> doctors = [];
  final List<ReceptionistModel> receptionists = [];
  final List<PatientModel> patients = [];
  final List<DoctorScheduleModel> schedules = [];
  final List<AppointmentModel> appointments = [];
  final List<VisitModel> visits = [];
  final List<PrescriptionModel> prescriptions = [];
  final List<PaymentModel> payments = [];
  final List<AppNotificationModel> notifications = [];
  ClinicSettingsModel clinicSettings = ClinicSettingsModel.defaults();

  UserModel? currentUser;

  void _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    users.addAll([
      UserModel(
        uid: 'demo-admin-1',
        fullName: 'Dr. Sarah Jenkins (Admin)',
        email: 'admin@cliniccare.local',
        phone: '+1 555-0100',
        role: UserRoles.admin,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 60)),
      ),
      UserModel(
        uid: 'demo-doc-1',
        fullName: 'Dr. Ahmed Hassan',
        email: 'doctor1@cliniccare.local',
        phone: '+1 555-0101',
        role: UserRoles.doctor,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 45)),
      ),
      UserModel(
        uid: 'demo-doc-2',
        fullName: 'Dr. Emily Carter',
        email: 'doctor2@cliniccare.local',
        phone: '+1 555-0102',
        role: UserRoles.doctor,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 30)),
      ),
      UserModel(
        uid: 'demo-rec-1',
        fullName: 'Maria Lopez',
        email: 'reception@cliniccare.local',
        phone: '+1 555-0103',
        role: UserRoles.receptionist,
        isActive: true,
        createdAt: now.subtract(const Duration(days: 20)),
      ),
    ]);

    doctors.addAll([
      const DoctorModel(
        doctorId: 'DOC-1001',
        userId: 'demo-doc-1',
        fullName: 'Dr. Ahmed Hassan',
        email: 'doctor1@cliniccare.local',
        phone: '+1 555-0101',
        specialization: 'Cardiologist',
        qualification: 'MBBS, MD (Cardiology)',
        experience: 11,
        consultationFee: 120.0,
        availability: true,
      ),
      const DoctorModel(
        doctorId: 'DOC-1002',
        userId: 'demo-doc-2',
        fullName: 'Dr. Emily Carter',
        email: 'doctor2@cliniccare.local',
        phone: '+1 555-0102',
        specialization: 'General Physician',
        qualification: 'MBBS, FCPS',
        experience: 7,
        consultationFee: 80.0,
        availability: true,
      ),
    ]);

    receptionists.add(
      ReceptionistModel(
        receptionistId: 'REC-1001',
        userId: 'demo-rec-1',
        fullName: 'Maria Lopez',
        email: 'reception@cliniccare.local',
        phone: '+1 555-0103',
        isActive: true,
        createdAt: now.subtract(const Duration(days: 20)),
      ),
    );

    for (final doc in doctors) {
      for (final day in MedicalConstants.daysOfWeek) {
        final isWeekend = day == 'Sunday';
        schedules.add(
          DoctorScheduleModel(
            scheduleId: '${doc.doctorId}-$day',
            doctorId: doc.doctorId,
            dayOfWeek: day,
            startTime: '09:00',
            endTime: '17:00',
            breakStart: '13:00',
            breakEnd: '14:00',
            slotDuration: 30,
            isAvailable: !isWeekend,
          ),
        );
      }
    }

    final sampleNames = [
      ('John Miller', 'Male', 'O+', '+1 555-1001'),
      ('Ayesha Khan', 'Female', 'A+', '+1 555-1002'),
      ('David Chen', 'Male', 'B+', '+1 555-1003'),
      ('Sophia Williams', 'Female', 'AB+', '+1 555-1004'),
      ('Omar Farooq', 'Male', 'O-', '+1 555-1005'),
      ('Priya Nair', 'Female', 'A-', '+1 555-1006'),
      ('Lucas Brown', 'Male', 'B-', '+1 555-1007'),
      ('Fatima Ali', 'Female', 'O+', '+1 555-1008'),
      ('Daniel Kim', 'Male', 'A+', '+1 555-1009'),
      ('Hannah Davis', 'Female', 'AB-', '+1 555-1010'),
    ];

    for (var i = 0; i < sampleNames.length; i++) {
      final item = sampleNames[i];
      patients.add(
        PatientModel(
          patientId: 'PAT-${1001 + i}',
          fullName: item.$1,
          dateOfBirth: DateTime(1985 + i, (i % 11) + 1, 10 + i),
          gender: item.$2,
          phone: item.$4,
          email: '${item.$1.toLowerCase().replaceAll(' ', '.')}@example.com',
          address: '${100 + i * 5} Oak Street, Springfield',
          bloodGroup: item.$3,
          emergencyContact: '+1 555-900$i',
          createdAt: now.subtract(Duration(days: 15 - i)),
        ),
      );
    }

    appointments.addAll([
      AppointmentModel(
        appointmentId: 'APT-1001',
        patientId: 'PAT-1001',
        doctorId: 'DOC-1001',
        appointmentDate: today,
        startTime: '09:30',
        endTime: '10:00',
        reason: 'Routine cardiac checkup',
        status: AppointmentStatus.completed,
        consultationFee: 120.0,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      AppointmentModel(
        appointmentId: 'APT-1002',
        patientId: 'PAT-1002',
        doctorId: 'DOC-1001',
        appointmentDate: today,
        startTime: '10:30',
        endTime: '11:00',
        reason: 'Blood pressure follow-up',
        status: AppointmentStatus.confirmed,
        consultationFee: 120.0,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      AppointmentModel(
        appointmentId: 'APT-1003',
        patientId: 'PAT-1003',
        doctorId: 'DOC-1002',
        appointmentDate: today,
        startTime: '11:00',
        endTime: '11:30',
        reason: 'Seasonal flu and fever',
        status: AppointmentStatus.checkedIn,
        consultationFee: 80.0,
        createdAt: now.subtract(const Duration(hours: 10)),
      ),
      AppointmentModel(
        appointmentId: 'APT-1004',
        patientId: 'PAT-1004',
        doctorId: 'DOC-1002',
        appointmentDate: today.add(const Duration(days: 1)),
        startTime: '14:00',
        endTime: '14:30',
        reason: 'Annual physical examination',
        status: AppointmentStatus.pending,
        consultationFee: 80.0,
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
    ]);

    visits.add(
      VisitModel(
        visitId: 'VIS-1001',
        appointmentId: 'APT-1001',
        patientId: 'PAT-1001',
        doctorId: 'DOC-1001',
        complaint: 'Mild chest tightness after exercise',
        symptoms: 'Occasional palpitations, fatigue',
        diagnosis: 'Mild Hypertension (Stage 1)',
        treatmentNotes: 'Low-sodium diet, daily 30-min walk, monitor BP twice daily.',
        followUpDate: today.add(const Duration(days: 14)),
        remarks: 'ECG normal sinus rhythm.',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
    );

    prescriptions.add(
      PrescriptionModel(
        prescriptionId: 'RX-1001',
        visitId: 'VIS-1001',
        patientId: 'PAT-1001',
        doctorId: 'DOC-1001',
        medicines: const [
          MedicineItem(
            name: 'Amlodipine',
            dosage: '5 mg',
            frequency: 'Once daily',
            duration: '30 days',
          ),
          MedicineItem(
            name: 'Aspirin',
            dosage: '75 mg',
            frequency: 'Once daily after lunch',
            duration: '30 days',
          ),
        ],
        instructions: 'Take with water. Avoid excessive caffeine and salt.',
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
    );

    payments.addAll([
      PaymentModel(
        paymentId: 'PAY-1001',
        patientId: 'PAT-1001',
        appointmentId: 'APT-1001',
        doctorId: 'DOC-1001',
        amount: 120.0,
        discount: 0.0,
        paymentMethod: PaymentMethods.card,
        paymentStatus: PaymentStatus.paid,
        paymentDate: now.subtract(const Duration(hours: 3)),
      ),
      PaymentModel(
        paymentId: 'PAY-1002',
        patientId: 'PAT-1002',
        appointmentId: 'APT-1002',
        doctorId: 'DOC-1001',
        amount: 120.0,
        discount: 10.0,
        paymentMethod: PaymentMethods.cash,
        paymentStatus: PaymentStatus.pending,
        paymentDate: now.subtract(const Duration(hours: 1)),
      ),
    ]);

    notifications.addAll([
      AppNotificationModel(
        notificationId: 'NOTIF-1',
        userId: 'demo-doc-1',
        title: 'New Appointment Confirmed',
        message: 'Ayesha Khan is scheduled today at 10:30 AM.',
        isRead: false,
        createdAt: now.subtract(const Duration(minutes: 45)),
      ),
      AppNotificationModel(
        notificationId: 'NOTIF-2',
        userId: 'demo-rec-1',
        title: 'Patient Checked In',
        message: 'David Chen checked in for 11:00 AM consultation.',
        isRead: false,
        createdAt: now.subtract(const Duration(minutes: 20)),
      ),
    ]);
  }
}
