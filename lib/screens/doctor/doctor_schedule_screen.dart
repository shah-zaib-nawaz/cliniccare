import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/patient_provider.dart';

class DoctorScheduleScreen extends StatefulWidget {
  const DoctorScheduleScreen({super.key});

  @override
  State<DoctorScheduleScreen> createState() => _DoctorScheduleScreenState();
}

class _DoctorScheduleScreenState extends State<DoctorScheduleScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final doc = context.read<AuthProvider>().currentDoctorProfile;
      if (doc != null) {
        context.read<DoctorProvider>().loadSchedules(doc.doctorId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final doc = context.watch<AuthProvider>().currentDoctorProfile;
    final doctorProvider = context.watch<DoctorProvider>();
    final apptProvider = context.watch<AppointmentProvider>();
    final patientProvider = context.watch<PatientProvider>();

    if (doc == null) {
      return const Scaffold(
        body: Center(child: Text('Doctor profile not linked.')),
      );
    }

    final weekdayName = AppDateUtils.formatWeekday(_selectedDate);
    final schedules = doctorProvider.schedulesFor(doc.doctorId);
    final dayScheduleMatch =
        schedules.where((s) => s.dayOfWeek == weekdayName);
    final daySchedule =
        dayScheduleMatch.isNotEmpty ? dayScheduleMatch.first : null;

    final slots = (daySchedule != null && daySchedule.isAvailable)
        ? AppDateUtils.generateSlots(
            startTime: daySchedule.startTime,
            endTime: daySchedule.endTime,
            breakStart: daySchedule.breakStart,
            breakEnd: daySchedule.breakEnd,
            slotDurationMinutes: daySchedule.slotDuration,
          )
        : <String>[];

    final dayAppts = apptProvider.appointments
        .where((a) =>
            a.doctorId == doc.doctorId &&
            AppDateUtils.isSameDay(a.appointmentDate, _selectedDate) &&
            a.status != AppointmentStatus.cancelled)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Schedule')),
      body: Column(
        children: [
          // 7-day horizontal date strip
          SizedBox(
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: 7,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final d = DateTime.now().add(Duration(days: i));
                final isSelected = AppDateUtils.isSameDay(d, _selectedDate);
                return GestureDetector(
                  onTap: () => setState(() => _selectedDate = d),
                  child: Container(
                    width: 62,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color:
                            isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppDateUtils.formatWeekday(d).substring(0, 3),
                          style: TextStyle(
                            fontSize: 11,
                            color: isSelected
                                ? Colors.white70
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${d.day}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: slots.isEmpty
                ? Center(
                    child: Text(
                      'No working hours configured for $weekdayName.',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: slots.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final slot = slots[i];
                      final bookedMatch =
                          dayAppts.where((a) => a.startTime == slot);
                      final appt =
                          bookedMatch.isNotEmpty ? bookedMatch.first : null;
                      final patient = appt != null
                          ? patientProvider.getById(appt.patientId)
                          : null;

                      return AppCard(
                        color: appt != null
                            ? AppColors.primaryLight.withOpacity(0.25)
                            : AppColors.surface,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 82,
                              child: Text(
                                AppDateUtils.format12Hour(slot),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Expanded(
                              child: appt != null
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          patient?.fullName ?? appt.patientId,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          appt.reason,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary),
                                        ),
                                      ],
                                    )
                                  : const Text(
                                      'Available Slot',
                                      style: TextStyle(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                            ),
                            if (appt != null) StatusBadge(status: appt.status),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
