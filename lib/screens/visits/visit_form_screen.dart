import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/validators.dart';
import '../../models/appointment_model.dart';
import '../../models/visit_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/clinic_provider.dart';
import '../prescriptions/prescription_form_screen.dart';

class VisitFormScreen extends StatefulWidget {
  final AppointmentModel appointment;

  const VisitFormScreen({super.key, required this.appointment});

  @override
  State<VisitFormScreen> createState() => _VisitFormScreenState();
}

class _VisitFormScreenState extends State<VisitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _complaintCtrl = TextEditingController();
  final _symptomsCtrl = TextEditingController();
  final _diagnosisCtrl = TextEditingController();
  final _treatmentCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  DateTime? _followUpDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _complaintCtrl.text = widget.appointment.reason;
  }

  @override
  void dispose() {
    _complaintCtrl.dispose();
    _symptomsCtrl.dispose();
    _diagnosisCtrl.dispose();
    _treatmentCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFollowUp() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _followUpDate = picked);
  }

  Future<void> _save({bool proceedToPrescription = false}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final clinic = context.read<ClinicProvider>();
    final apptProvider = context.read<AppointmentProvider>();
    final visitId =
        'VIS-${(DateTime.now().millisecondsSinceEpoch % 100000).toString().padLeft(5, '0')}';

    final visit = VisitModel(
      visitId: visitId,
      appointmentId: widget.appointment.appointmentId,
      patientId: widget.appointment.patientId,
      doctorId: widget.appointment.doctorId,
      complaint: _complaintCtrl.text.trim(),
      symptoms: _symptomsCtrl.text.trim(),
      diagnosis: _diagnosisCtrl.text.trim(),
      treatmentNotes: _treatmentCtrl.text.trim(),
      followUpDate: _followUpDate,
      remarks: _remarksCtrl.text.trim().isEmpty ? null : _remarksCtrl.text.trim(),
      createdAt: DateTime.now(),
    );

    final ok = await clinic.addVisit(visit);
    if (ok) {
      await apptProvider.updateStatus(
          widget.appointment, AppointmentStatus.completed);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      if (proceedToPrescription) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => PrescriptionFormScreen(visit: visit),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medical visit recorded.')),
        );
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Record Medical Visit')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _complaintCtrl,
              validator: (v) =>
                  AppValidators.requiredField(v, 'Main complaint'),
              decoration: const InputDecoration(labelText: 'Main Complaint *'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _symptomsCtrl,
              maxLines: 2,
              validator: (v) => AppValidators.requiredField(v, 'Symptoms'),
              decoration: const InputDecoration(labelText: 'Symptoms *'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _diagnosisCtrl,
              validator: (v) => AppValidators.requiredField(v, 'Diagnosis'),
              decoration: const InputDecoration(labelText: 'Diagnosis *'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _treatmentCtrl,
              maxLines: 3,
              validator: (v) =>
                  AppValidators.requiredField(v, 'Treatment notes'),
              decoration: const InputDecoration(labelText: 'Treatment Notes *'),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickFollowUp,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Follow-up Date (Optional)',
                  suffixIcon: Icon(Icons.calendar_today, size: 18),
                ),
                child: Text(
                  _followUpDate != null
                      ? AppDateUtils.formatDate(_followUpDate!)
                      : 'Not scheduled',
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _remarksCtrl,
              maxLines: 2,
              decoration:
                  const InputDecoration(labelText: 'Additional Remarks (Opt.)'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSaving
                  ? null
                  : () => _save(proceedToPrescription: true),
              child: const Text('Save Visit & Write Prescription'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _isSaving ? null : () => _save(),
              child: const Text('Save Visit Only'),
            ),
          ],
        ),
      ),
    );
  }
}
