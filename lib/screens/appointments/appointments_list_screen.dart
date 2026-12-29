import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/search_filter_bar.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/appointment_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/clinic_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/patient_provider.dart';
import '../visits/visit_form_screen.dart';
import 'book_appointment_screen.dart';

class AppointmentsListScreen extends StatefulWidget {
  const AppointmentsListScreen({super.key});

  @override
  State<AppointmentsListScreen> createState() => _AppointmentsListScreenState();
}

class _AppointmentsListScreenState extends State<AppointmentsListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apptProvider = context.watch<AppointmentProvider>();
    final patientProvider = context.watch<PatientProvider>();
    final doctorProvider = context.watch<DoctorProvider>();
    final auth = context.watch<AuthProvider>();
    final role = auth.role;

    final canBook = role == UserRoles.admin || role == UserRoles.receptionist;
    final list = apptProvider.filteredAppointments;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointments'),
        actions: [
          IconButton(
            icon: Icon(
              apptProvider.dateFilter == null
                  ? Icons.calendar_month_outlined
                  : Icons.event_available,
              color: apptProvider.dateFilter == null
                  ? AppColors.textPrimary
                  : AppColors.primary,
            ),
            tooltip: 'Filter by date',
            onPressed: () async {
              if (apptProvider.dateFilter != null) {
                apptProvider.setFilters(clearDate: true);
                return;
              }
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (picked != null) {
                apptProvider.setFilters(date: picked);
              }
            },
          ),
        ],
      ),
      floatingActionButton: canBook
          ? FloatingActionButton.extended(
              heroTag: 'fab_appointments',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const BookAppointmentScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Book'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SearchFilterBar(
              controller: _searchCtrl,
              hintText: 'Search by appointment, patient, or reason...',
              onChanged: (v) => apptProvider.setFilters(search: v),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['All', ...AppointmentStatus.all].map((st) {
                final selected = apptProvider.statusFilter == st;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(st),
                    selected: selected,
                    onSelected: (_) => apptProvider.setFilters(status: st),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: apptProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : list.isEmpty
                    ? const EmptyState(
                        icon: Icons.calendar_today_outlined,
                        title: 'No Appointments',
                        message: 'No appointments match your current filters.',
                      )
                    : RefreshIndicator(
                        onRefresh: () => apptProvider.loadAppointments(
                          doctorId: auth.currentDoctorProfile?.doctorId,
                        ),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: list.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, index) {
                            final appt = list[index];
                            final patient =
                                patientProvider.getById(appt.patientId);
                            final doctor =
                                doctorProvider.getById(appt.doctorId);

                            return AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${AppDateUtils.formatDate(appt.appointmentDate)} • ${AppDateUtils.format12Hour(appt.startTime)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      StatusBadge(status: appt.status),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Patient: ${patient?.fullName ?? appt.patientId}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14),
                                  ),
                                  Text(
                                    'Doctor: ${doctor?.fullName ?? appt.doctorId}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  if (appt.reason.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Reason: ${appt.reason}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textMuted),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: _buildActions(
                                      context,
                                      appt,
                                      role ?? '',
                                      doctor?.userId,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActions(
    BuildContext context,
    AppointmentModel appt,
    String role,
    String? doctorUserId,
  ) {
    final apptProvider = context.read<AppointmentProvider>();
    final clinicProvider = context.read<ClinicProvider>();
    final actions = <Widget>[];

    if ((role == UserRoles.receptionist || role == UserRoles.admin) &&
        (appt.status == AppointmentStatus.pending ||
            appt.status == AppointmentStatus.confirmed)) {
      actions.add(
        ActionChip(
          label: const Text('Check In'),
          onPressed: () =>
              apptProvider.updateStatus(appt, AppointmentStatus.checkedIn),
        ),
      );
    }

    if (role == UserRoles.doctor &&
        (appt.status == AppointmentStatus.confirmed ||
            appt.status == AppointmentStatus.checkedIn ||
            appt.status == AppointmentStatus.inProgress)) {
      actions.add(
        ActionChip(
          avatar: const Icon(Icons.medical_information_outlined, size: 16),
          label: const Text('Record Visit'),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VisitFormScreen(appointment: appt),
              ),
            );
          },
        ),
      );
    }

    if (appt.status != AppointmentStatus.completed &&
        appt.status != AppointmentStatus.cancelled) {
      actions.add(
        ActionChip(
          label: const Text('Cancel',
              style: TextStyle(color: AppColors.error)),
          onPressed: () async {
            final ok = await ConfirmDialog.show(
              context,
              title: 'Cancel Appointment',
              message:
                  'Cancel appointment ${appt.appointmentId}? The time slot will be released.',
              confirmLabel: 'Cancel Appointment',
              isDestructive: true,
            );
            if (ok) {
              await apptProvider.updateStatus(appt, AppointmentStatus.cancelled);
              if (doctorUserId != null) {
                await clinicProvider.pushNotification(
                  userId: doctorUserId,
                  title: 'Appointment Cancelled',
                  message:
                      'Appointment ${appt.appointmentId} at ${AppDateUtils.format12Hour(appt.startTime)} was cancelled.',
                );
              }
            }
          },
        ),
      );
    }

    return actions;
  }
}
