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
import '../../providers/patient_provider.dart';
import '../notifications/notifications_screen.dart';
import '../visits/visit_form_screen.dart';
import 'doctor_schedule_screen.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final doc = auth.currentDoctorProfile;
    final apptProvider = context.watch<AppointmentProvider>();
    final patients = context.watch<PatientProvider>();
    final clinic = context.watch<ClinicProvider>();

    final todayAppts = apptProvider.todayAppointments;
    final completed = apptProvider.appointments
        .where((a) => a.status == AppointmentStatus.completed)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Portal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_view_week_outlined),
            tooltip: 'My Schedule',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DoctorScheduleScreen()),
              );
            },
          ),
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
            'Hello, ${user?.fullName ?? 'Doctor'}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          if (doc != null)
            Text(
              '${doc.specialization} • ${doc.qualification}',
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: "Today's Patients",
                  value: '${todayAppts.length}',
                  icon: Icons.today_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Completed Visits',
                  value: '$completed',
                  icon: Icons.check_circle_outline,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            color: AppColors.primaryLight.withOpacity(0.35),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DoctorScheduleScreen()),
              );
            },
            child: const Row(
              children: [
                Icon(Icons.schedule_rounded, color: AppColors.primary),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'View My Daily & Weekly Schedule',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.primary),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Today's Appointments",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (todayAppts.isEmpty)
            const AppCard(
              child: Text('No appointments scheduled for today.',
                  style: TextStyle(color: AppColors.textSecondary)),
            )
          else
            ...todayAppts.map((a) {
              final patient = patients.getById(a.patientId);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: a.status != AppointmentStatus.cancelled &&
                          a.status != AppointmentStatus.completed
                      ? () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => VisitFormScreen(appointment: a),
                            ),
                          );
                        }
                      : null,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patient?.fullName ?? a.patientId,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${AppDateUtils.format12Hour(a.startTime)} • ${a.reason}',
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
