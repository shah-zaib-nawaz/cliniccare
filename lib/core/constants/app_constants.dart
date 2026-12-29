class UserRoles {
  static const String admin = 'admin';
  static const String doctor = 'doctor';
  static const String receptionist = 'receptionist';

  static const List<String> all = [admin, doctor, receptionist];

  static String label(String role) {
    switch (role) {
      case admin:
        return 'Administrator';
      case doctor:
        return 'Doctor';
      case receptionist:
        return 'Receptionist';
      default:
        return role;
    }
  }
}

class AppointmentStatus {
  static const String pending = 'Pending';
  static const String confirmed = 'Confirmed';
  static const String checkedIn = 'Checked In';
  static const String inProgress = 'In Progress';
  static const String completed = 'Completed';
  static const String cancelled = 'Cancelled';
  static const String noShow = 'No Show';

  static const List<String> all = [
    pending,
    confirmed,
    checkedIn,
    inProgress,
    completed,
    cancelled,
    noShow,
  ];

  static const List<String> activeSlotStatuses = [
    pending,
    confirmed,
    checkedIn,
    inProgress,
    completed,
  ];
}

class PaymentMethods {
  static const String cash = 'Cash';
  static const String card = 'Card';
  static const String bankTransfer = 'Bank Transfer';
  static const String other = 'Other';

  static const List<String> all = [cash, card, bankTransfer, other];
}

class PaymentStatus {
  static const String paid = 'Paid';
  static const String pending = 'Pending';
  static const String refunded = 'Refunded';

  static const List<String> all = [paid, pending, refunded];
}

class ClinicCollections {
  static const String users = 'users';
  static const String doctors = 'doctors';
  static const String receptionists = 'receptionists';
  static const String patients = 'patients';
  static const String doctorSchedules = 'doctorSchedules';
  static const String appointments = 'appointments';
  static const String visits = 'visits';
  static const String prescriptions = 'prescriptions';
  static const String payments = 'payments';
  static const String notifications = 'notifications';
  static const String clinicSettings = 'clinicSettings';
}

class MedicalConstants {
  static const List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  static const List<String> genders = ['Male', 'Female', 'Other'];

  static const List<String> specializations = [
    'General Physician',
    'Cardiologist',
    'Dermatologist',
    'Pediatrician',
    'Orthopedic',
    'Neurologist',
    'Gynecologist',
    'ENT Specialist',
    'Dentist',
    'Ophthalmologist',
  ];

  static const List<String> daysOfWeek = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
}
