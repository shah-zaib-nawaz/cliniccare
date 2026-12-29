import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/stat_card.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/clinic_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/patient_provider.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final patients = context.watch<PatientProvider>().patients;
    final doctors = context.watch<DoctorProvider>().doctors;
    final appts = context.watch<AppointmentProvider>().appointments;
    final clinic = context.watch<ClinicProvider>();

    final completed = appts
        .where((a) => a.status == AppointmentStatus.completed)
        .length;
    final cancelled = appts
        .where((a) => a.status == AppointmentStatus.cancelled)
        .length;
    final pending = appts
        .where((a) =>
            a.status == AppointmentStatus.pending ||
            a.status == AppointmentStatus.confirmed)
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Reports & Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              StatCard(
                title: 'Registered Patients',
                value: '${patients.length}',
                icon: Icons.people_outline,
                color: AppColors.primary,
              ),
              StatCard(
                title: 'Total Doctors',
                value: '${doctors.length}',
                icon: Icons.medical_services_outlined,
                color: AppColors.secondary,
              ),
              StatCard(
                title: 'Completed Appts',
                value: '$completed',
                icon: Icons.check_circle_outline,
                color: AppColors.success,
              ),
              StatCard(
                title: 'Cancelled Appts',
                value: '$cancelled',
                icon: Icons.cancel_outlined,
                color: AppColors.error,
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Appointment Status Breakdown',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 180,
                  child: appts.isEmpty
                      ? const Center(child: Text('No appointment data yet.'))
                      : PieChart(
                          PieChartData(
                            sectionsSpace: 3,
                            centerSpaceRadius: 36,
                            sections: [
                              PieChartSectionData(
                                value: completed.toDouble(),
                                title: 'Done\n$completed',
                                color: AppColors.success,
                                radius: 52,
                                titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700),
                              ),
                              PieChartSectionData(
                                value: pending.toDouble(),
                                title: 'Active\n$pending',
                                color: AppColors.primary,
                                radius: 52,
                                titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700),
                              ),
                              PieChartSectionData(
                                value: cancelled.toDouble(),
                                title: 'Cancel\n$cancelled',
                                color: AppColors.error,
                                radius: 52,
                                titleStyle: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Revenue Summary',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Daily Revenue',
                        style: TextStyle(color: AppColors.textSecondary)),
                    Text('\$${clinic.todayRevenue.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Collected Revenue',
                        style: TextStyle(color: AppColors.textSecondary)),
                    Text('\$${clinic.totalRevenue.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
