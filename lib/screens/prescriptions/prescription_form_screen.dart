import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_card.dart';
import '../../models/patient_model.dart';
import '../../models/prescription_model.dart';
import '../../models/visit_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/clinic_provider.dart';
import '../../providers/patient_provider.dart';

class PrescriptionFormScreen extends StatefulWidget {
  final VisitModel? visit;
  final PrescriptionModel? existing;

  const PrescriptionFormScreen({super.key, this.visit, this.existing});

  @override
  State<PrescriptionFormScreen> createState() => _PrescriptionFormScreenState();
}

class _PrescriptionFormScreenState extends State<PrescriptionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _instructionsCtrl = TextEditingController();
  final List<MedicineItem> _medicines = [];
  PatientModel? _selectedPatient;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _medicines.addAll(widget.existing!.medicines);
      _instructionsCtrl.text = widget.existing!.instructions;
    }
  }

  @override
  void dispose() {
    _instructionsCtrl.dispose();
    super.dispose();
  }

  Future<void> _addMedicineDialog() async {
    final nameCtrl = TextEditingController();
    final dosageCtrl = TextEditingController();
    final freqCtrl = TextEditingController();
    final durCtrl = TextEditingController();
    final dlgKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Medicine'),
        content: Form(
          key: dlgKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  validator: (v) =>
                      AppValidators.requiredField(v, 'Medicine name'),
                  decoration: const InputDecoration(labelText: 'Medicine Name *'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: dosageCtrl,
                  validator: (v) => AppValidators.requiredField(v, 'Dosage'),
                  decoration: const InputDecoration(
                      labelText: 'Dosage *', hintText: 'e.g., 500 mg'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: freqCtrl,
                  validator: (v) => AppValidators.requiredField(v, 'Frequency'),
                  decoration: const InputDecoration(
                      labelText: 'Frequency *', hintText: 'e.g., Twice daily'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: durCtrl,
                  validator: (v) => AppValidators.requiredField(v, 'Duration'),
                  decoration: const InputDecoration(
                      labelText: 'Duration *', hintText: 'e.g., 7 days'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (!dlgKey.currentState!.validate()) return;
              setState(() {
                _medicines.add(
                  MedicineItem(
                    name: nameCtrl.text.trim(),
                    dosage: dosageCtrl.text.trim(),
                    frequency: freqCtrl.text.trim(),
                    duration: durCtrl.text.trim(),
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_medicines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one medicine.')),
      );
      return;
    }

    final patientId = widget.existing?.patientId ??
        widget.visit?.patientId ??
        _selectedPatient?.patientId;
    if (patientId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a patient.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final clinic = context.read<ClinicProvider>();
    final doctorId = context.read<AuthProvider>().currentDoctorProfile?.doctorId ??
        widget.visit?.doctorId ??
        'DOC-1001';

    bool ok;
    if (widget.existing != null) {
      ok = await clinic.updatePrescription(
        widget.existing!.copyWith(
          medicines: _medicines,
          instructions: _instructionsCtrl.text.trim(),
        ),
      );
    } else {
      final id =
          'RX-${(DateTime.now().millisecondsSinceEpoch % 100000).toString().padLeft(5, '0')}';
      final rx = PrescriptionModel(
        prescriptionId: id,
        visitId: widget.visit?.visitId ?? 'DIRECT',
        patientId: patientId,
        doctorId: doctorId,
        medicines: _medicines,
        instructions: _instructionsCtrl.text.trim(),
        createdAt: DateTime.now(),
      );
      ok = await clinic.addPrescription(rx);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prescription saved.')),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final patients = context.watch<PatientProvider>().patients;
    final needsPatientPicker =
        widget.visit == null && widget.existing == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing != null
            ? 'Edit Prescription'
            : 'Create Prescription'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (needsPatientPicker) ...[
              DropdownButtonFormField<PatientModel>(
                value: _selectedPatient,
                decoration:
                    const InputDecoration(labelText: 'Select Patient *'),
                items: patients
                    .map((p) => DropdownMenuItem(
                          value: p,
                          child: Text('${p.fullName} (${p.patientId})'),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedPatient = v),
              ),
              const SizedBox(height: 16),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Medicines',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                TextButton.icon(
                  onPressed: _addMedicineDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Medicine'),
                ),
              ],
            ),
            if (_medicines.isEmpty)
              const AppCard(
                child: Text(
                  'No medicines added yet. Tap "Add Medicine" above.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            else
              ..._medicines.asMap().entries.map((entry) {
                final m = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${m.name} (${m.dosage})',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${m.frequency} • ${m.duration}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: AppColors.error),
                          onPressed: () =>
                              setState(() => _medicines.removeAt(entry.key)),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 16),
            TextFormField(
              controller: _instructionsCtrl,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: 'General Instructions'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: const Text('Save Prescription'),
            ),
          ],
        ),
      ),
    );
  }
}
