import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/validators.dart';
import '../../models/appointment_model.dart';
import '../../models/doctor_model.dart';
import '../../models/patient_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/clinic_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/patient_provider.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonCtrl = TextEditingController();

  PatientModel? _selectedPatient;
  DoctorModel? _selectedDoctor;
  DateTime _selectedDate = DateTime.now();
  String? _selectedSlot;
  int _slotDuration = 30;
  bool _isSaving = false;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _onDoctorChanged(DoctorModel? doc) async {
    setState(() {
      _selectedDoctor = doc;
      _selectedSlot = null;
    });
    if (doc != null) {
      await context.read<DoctorProvider>().loadSchedules(doc.doctorId);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedSlot = null;
      });
    }
  }

  Future<void> _book() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPatient == null ||
        _selectedDoctor == null ||
        _selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select patient, doctor, and an available slot.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final apptProvider = context.read<AppointmentProvider>();
    final clinicProvider = context.read<ClinicProvider>();

    final id =
        'APT-${(DateTime.now().millisecondsSinceEpoch % 100000).toString().padLeft(5, '0')}';

    final appointment = AppointmentModel(
      appointmentId: id,
      patientId: _selectedPatient!.patientId,
      doctorId: _selectedDoctor!.doctorId,
      appointmentDate: DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
      ),
      startTime: _selectedSlot!,
      endTime: AppDateUtils.addMinutes(_selectedSlot!, _slotDuration),
      reason: _reasonCtrl.text.trim(),
      status: AppointmentStatus.confirmed,
      consultationFee: _selectedDoctor!.consultationFee,
      createdAt: DateTime.now(),
    );

    final ok = await apptProvider.bookAppointment(appointment);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      await clinicProvider.pushNotification(
        userId: _selectedDoctor!.userId,
        title: 'New Appointment Booked',
        message:
            '${_selectedPatient!.fullName} booked for ${AppDateUtils.formatDate(_selectedDate)} at ${AppDateUtils.format12Hour(_selectedSlot!)}.',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Appointment booked ($id).')),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apptProvider.error ?? 'Failed to book appointment'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final patients = context.watch<PatientProvider>().patients;
    final doctors = context
        .watch<DoctorProvider>()
        .doctors
        .where((d) => d.availability)
        .toList();
    final doctorProvider = context.watch<DoctorProvider>();
    final apptProvider = context.watch<AppointmentProvider>();

    final weekday = AppDateUtils.formatWeekday(_selectedDate);
    List<String> availableSlots = [];
    List<String> bookedSlots = [];

    if (_selectedDoctor != null) {
      final schedules = doctorProvider.schedulesFor(_selectedDoctor!.doctorId);
      final dayMatch = schedules.where((s) => s.dayOfWeek == weekday);
      if (dayMatch.isNotEmpty && dayMatch.first.isAvailable) {
        final sched = dayMatch.first;
        _slotDuration = sched.slotDuration;
        availableSlots = AppDateUtils.generateSlots(
          startTime: sched.startTime,
          endTime: sched.endTime,
          breakStart: sched.breakStart,
          breakEnd: sched.breakEnd,
          slotDurationMinutes: sched.slotDuration,
        );
      }
      bookedSlots = apptProvider.bookedSlotsForDoctorOnDate(
        _selectedDoctor!.doctorId,
        _selectedDate,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<PatientModel>(
              value: _selectedPatient,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Select Patient *'),
              items: patients
                  .map((p) => DropdownMenuItem(
                        value: p,
                        child: Text('${p.fullName} (${p.patientId})'),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedPatient = v),
              validator: (v) => v == null ? 'Select a patient' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<DoctorModel>(
              value: _selectedDoctor,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Select Doctor *'),
              items: doctors
                  .map((d) => DropdownMenuItem(
                        value: d,
                        child: Text('${d.fullName} (${d.specialization})'),
                      ))
                  .toList(),
              onChanged: _onDoctorChanged,
              validator: (v) => v == null ? 'Select a doctor' : null,
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Appointment Date *',
                  suffixIcon: Icon(Icons.calendar_today, size: 18),
                ),
                child: Text(
                    '${AppDateUtils.formatDate(_selectedDate)} ($weekday)'),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Available Time Slots',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 8),
            if (_selectedDoctor == null)
              const Text('Select a doctor to view available slots.',
                  style: TextStyle(color: AppColors.textSecondary))
            else if (availableSlots.isEmpty)
              Text(
                'Doctor is not available on $weekday.',
                style: const TextStyle(color: AppColors.error),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: availableSlots.map((slot) {
                  final isBooked = bookedSlots.contains(slot);
                  final isSelected = _selectedSlot == slot;
                  return ChoiceChip(
                    label: Text(AppDateUtils.format12Hour(slot)),
                    selected: isSelected,
                    onSelected: isBooked
                        ? null
                        : (_) => setState(() => _selectedSlot = slot),
                  );
                }).toList(),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _reasonCtrl,
              maxLines: 2,
              validator: (v) =>
                  AppValidators.requiredField(v, 'Reason for visit'),
              decoration:
                  const InputDecoration(labelText: 'Reason for Visit *'),
            ),
            const SizedBox(height: 14),
            if (_selectedDoctor != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Consultation Fee',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      '\$${_selectedDoctor!.consultationFee.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSaving ? null : _book,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Confirm Appointment'),
            ),
          ],
        ),
      ),
    );
  }
}
