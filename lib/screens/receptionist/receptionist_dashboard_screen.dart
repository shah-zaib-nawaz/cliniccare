import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/clinic_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/patient_provider.dart';
import '../appointments/book_appointment_screen.dart';
import '../notifications/notifications_screen.dart';
import '../patients/patient_form_screen.dart';

class ReceptionistDashboardScreen extends StatelessWidget {
  const ReceptionistDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final patients = context.watch<PatientProvider>();
    final doctors = context.watch<DoctorProvider>();
    final apptProvider = context.watch<AppointmentProvider>();
    final clinic = context.watch<ClinicProvider>();

    final todayAppts = apptProvider.todayAppointments;
    final checkedIn = todayAppts
        .where((a) => a.status == AppointmentStatus.checkedIn)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Front Desk'),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: clinic.unreadNotificationCount > 0,
              label: Text('${clinic.unreadNotificationCount}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Welcome, ${user?.fullName ?? 'Receptionist'}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: "Today's Appts",
                  value: '${todayAppts.length}',
                  icon: Icons.event_note_outlined,
                  color: AppColors.primary,
                  subtitle: '$checkedIn checked in',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Total Patients',
                  value: '${patients.patients.length}',
                  icon: Icons.people_outline,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const PatientFormScreen())),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('New Patient'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const BookAppointmentScreen())),
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Book Appt'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            "Today's Queue",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (todayAppts.isEmpty)
            const AppCard(
              child: Text('No appointments scheduled today.',
                  style: TextStyle(color: AppColors.textSecondary)),
            )
          else
            ...todayAppts.map((a) {
              final p = patients.getById(a.patientId);
              final d = doctors.getById(a.doctorId);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p?.fullName ?? a.patientId,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${AppDateUtils.format12Hour(a.startTime)} • ${d?.fullName ?? a.doctorId}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(status: a.status),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
