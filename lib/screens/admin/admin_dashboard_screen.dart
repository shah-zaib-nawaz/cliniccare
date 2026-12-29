import 'package:fl_chart/fl_chart.dart';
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
import '../doctors/doctor_form_screen.dart';
import '../notifications/notifications_screen.dart';
import '../patients/patient_form_screen.dart';
import 'reports_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final patients = context.watch<PatientProvider>().patients;
    final doctors = context.watch<DoctorProvider>().doctors;
    final receptionists = context.watch<DoctorProvider>().receptionists;
    final apptProvider = context.watch<AppointmentProvider>();
    final clinic = context.watch<ClinicProvider>();

    final appts = apptProvider.appointments;
    final todayCount = apptProvider.todayAppointments.length;
    final completedCount =
        appts.where((a) => a.status == AppointmentStatus.completed).length;
    final pendingCount = appts
        .where((a) =>
            a.status == AppointmentStatus.pending ||
            a.status == AppointmentStatus.confirmed)
        .length;

    // Weekly appointments counts (last 7 days)
    final now = DateTime.now();
    final weeklySpots = List.generate(7, (idx) {
      final day = now.subtract(Duration(days: 6 - idx));
      final count = appts
          .where((a) => AppDateUtils.isSameDay(a.appointmentDate, day))
          .length;
      return BarChartGroupData(
        x: idx,
        barRods: [
          BarChartRodData(
            toY: count.toDouble(),
            color: AppColors.primary,
            width: 14,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('ClinicCare Admin'),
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
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            context.read<PatientProvider>().loadPatients(),
            context.read<DoctorProvider>().loadDoctors(),
            context.read<DoctorProvider>().loadReceptionists(),
            context.read<AppointmentProvider>().loadAppointments(),
            context.read<ClinicProvider>().loadAll(userId: user?.uid ?? ''),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Welcome back, ${user?.fullName ?? 'Admin'}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              clinic.clinicSettings.clinicName,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),

            // Statistics Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.32,
              children: [
                StatCard(
                  title: 'Total Patients',
                  value: '${patients.length}',
                  icon: Icons.people_alt_outlined,
                  color: AppColors.primary,
                ),
                StatCard(
                  title: 'Total Doctors',
                  value: '${doctors.length}',
                  icon: Icons.medical_services_outlined,
                  color: AppColors.secondary,
                  subtitle: '${receptionists.length} receptionists',
                ),
                StatCard(
                  title: "Today's Appts",
                  value: '$todayCount',
                  icon: Icons.calendar_today_outlined,
                  color: AppColors.info,
                  subtitle: '$pendingCount pending',
                ),
                StatCard(
                  title: 'Total Revenue',
                  value: '\$${clinic.totalRevenue.toStringAsFixed(0)}',
                  icon: Icons.payments_outlined,
                  color: AppColors.success,
                  subtitle: '$completedCount completed',
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Quick Actions
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _quickAction(
                    context,
                    Icons.person_add_outlined,
                    'Add Patient',
                    AppColors.primary,
                    () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const PatientFormScreen())),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _quickAction(
                    context,
                    Icons.medical_information_outlined,
                    'Add Doctor',
                    AppColors.secondary,
                    () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const DoctorFormScreen())),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _quickAction(
                    context,
                    Icons.event_available_outlined,
                    'Book Appt',
                    AppColors.info,
                    () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const BookAppointmentScreen())),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Weekly Appointments Chart
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Weekly Appointments',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => const ReportsScreen()));
                        },
                        child: const Text('Full Reports'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 160,
                    child: BarChart(
                      BarChartData(
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          leftTitles: const AxisTitles(
                            sideTitles:
                                SideTitles(showTitles: true, reservedSize: 28),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (val, _) {
                                final d = now
                                    .subtract(Duration(days: 6 - val.toInt()));
                                return Text(
                                  AppDateUtils.formatWeekday(d).substring(0, 2),
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: weeklySpots,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Recent Appointments
            const Text(
              'Recent Appointments',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            if (appts.isEmpty)
              const AppCard(child: Text('No appointments recorded yet.'))
            else
              ...appts.take(4).map((a) {
                final pat = context.read<PatientProvider>().getById(a.patientId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pat?.fullName ?? a.patientId,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${AppDateUtils.formatDate(a.appointmentDate)} • ${AppDateUtils.format12Hour(a.startTime)}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                        StatusBadge(status: a.status),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _quickAction(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
