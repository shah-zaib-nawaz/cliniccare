import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/doctor_model.dart';
import '../../models/doctor_schedule_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import 'doctor_form_screen.dart';

class DoctorDetailScreen extends StatefulWidget {
  final DoctorModel doctor;

  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  late DoctorModel _doctor;

  @override
  void initState() {
    super.initState();
    _doctor = widget.doctor;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DoctorProvider>().loadSchedules(_doctor.doctorId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().role;
    final isAdmin = role == UserRoles.admin;
    final doctorProvider = context.watch<DoctorProvider>();
    final schedules = doctorProvider.schedulesFor(_doctor.doctorId);
    final upcoming = context
        .watch<AppointmentProvider>()
        .appointments
        .where((a) =>
            a.doctorId == _doctor.doctorId &&
            a.status != AppointmentStatus.cancelled &&
            a.status != AppointmentStatus.completed)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_doctor.fullName),
        actions: [
          if (isAdmin) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final updated = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => DoctorFormScreen(doctor: _doctor),
                  ),
                );
                if (updated == true && mounted) {
                  final refreshed = doctorProvider.getById(_doctor.doctorId);
                  if (refreshed != null) setState(() => _doctor = refreshed);
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () async {
                final ok = await ConfirmDialog.show(
                  context,
                  title: 'Delete Doctor',
                  message:
                      'Remove ${_doctor.fullName}? Their staff login will also be deactivated.',
                  confirmLabel: 'Delete',
                  isDestructive: true,
                );
                if (ok && context.mounted) {
                  await doctorProvider.deleteDoctor(_doctor);
                  if (context.mounted) Navigator.of(context).pop();
                }
              },
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.secondaryLight,
                      child: Text(
                        _doctor.fullName
                            .replaceFirst('Dr. ', '')
                            .substring(0, 1)
                            .toUpperCase(),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _doctor.fullName,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            _doctor.specialization,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      status:
                          _doctor.availability ? 'Available' : 'Unavailable',
                    ),
                  ],
                ),
                const Divider(height: 24),
                _row('Doctor ID', _doctor.doctorId),
                _row('Qualification', _doctor.qualification),
                _row('Experience', '${_doctor.experience} years'),
                _row('Consultation Fee',
                    '\$${_doctor.consultationFee.toStringAsFixed(2)}'),
                _row('Phone', _doctor.phone),
                _row('Email', _doctor.email),
                if (isAdmin) ...[
                  const Divider(height: 20),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Doctor Availability Status',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    value: _doctor.availability,
                    onChanged: (val) async {
                      await doctorProvider.toggleDoctorStatus(_doctor, val);
                      if (mounted) {
                        setState(() =>
                            _doctor = _doctor.copyWith(availability: val));
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Weekly Schedule',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (schedules.isEmpty)
            const AppCard(
              child: Text('No schedule configured yet.',
                  style: TextStyle(color: AppColors.textSecondary)),
            )
          else
            ...MedicalConstants.daysOfWeek.map((day) {
              final match = schedules.where((s) => s.dayOfWeek == day);
              final s = match.isNotEmpty
                  ? match.first
                  : DoctorScheduleModel(
                      scheduleId: '${_doctor.doctorId}-$day',
                      doctorId: _doctor.doctorId,
                      dayOfWeek: day,
                      startTime: '09:00',
                      endTime: '17:00',
                      isAvailable: false,
                    );
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(day,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 14)),
                            const SizedBox(height: 2),
                            Text(
                              s.isAvailable
                                  ? '${AppDateUtils.format12Hour(s.startTime)} - ${AppDateUtils.format12Hour(s.endTime)} (${s.slotDuration}m slots)'
                                  : 'Day Off',
                              style: TextStyle(
                                fontSize: 12,
                                color: s.isAvailable
                                    ? AppColors.textSecondary
                                    : AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isAdmin)
                        IconButton(
                          icon: const Icon(Icons.edit_calendar_outlined,
                              color: AppColors.primary),
                          onPressed: () => _editScheduleDialog(s),
                        ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 20),
          Text(
            'Upcoming Appointments (${upcoming.length})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            const AppCard(
              child: Text('No upcoming appointments.',
                  style: TextStyle(color: AppColors.textSecondary)),
            )
          else
            ...upcoming.take(5).map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${AppDateUtils.formatDate(a.appointmentDate)} • ${AppDateUtils.format12Hour(a.startTime)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text('Patient ID: ${a.patientId}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                        StatusBadge(status: a.status),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Future<void> _editScheduleDialog(DoctorScheduleModel schedule) async {
    bool isAvailable = schedule.isAvailable;
    final startCtrl = TextEditingController(text: schedule.startTime);
    final endCtrl = TextEditingController(text: schedule.endTime);
    final breakStartCtrl =
        TextEditingController(text: schedule.breakStart ?? '13:00');
    final breakEndCtrl =
        TextEditingController(text: schedule.breakEnd ?? '14:00');
    int slotDuration = schedule.slotDuration;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Edit ${schedule.dayOfWeek}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Available'),
                  value: isAvailable,
                  onChanged: (v) => setDialogState(() => isAvailable = v),
                ),
                TextField(
                  controller: startCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Start Time (HH:mm)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: endCtrl,
                  decoration:
                      const InputDecoration(labelText: 'End Time (HH:mm)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: breakStartCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Break Start (HH:mm)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: breakEndCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Break End (HH:mm)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  value: slotDuration,
                  decoration:
                      const InputDecoration(labelText: 'Slot Duration (mins)'),
                  items: [15, 20, 30, 45, 60]
                      .map((m) => DropdownMenuItem(value: m, child: Text('$m mins')))
                      .toList(),
                  onChanged: (v) =>
                      setDialogState(() => slotDuration = v ?? 30),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final updated = schedule.copyWith(
                  isAvailable: isAvailable,
                  startTime: startCtrl.text.trim(),
                  endTime: endCtrl.text.trim(),
                  breakStart: breakStartCtrl.text.trim(),
                  breakEnd: breakEndCtrl.text.trim(),
                  slotDuration: slotDuration,
                );
                await context.read<DoctorProvider>().saveSchedule(updated);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(value,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
