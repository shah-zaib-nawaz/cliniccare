import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/validators.dart';
import '../../models/patient_model.dart';
import '../../providers/patient_provider.dart';

class PatientFormScreen extends StatefulWidget {
  final PatientModel? patient;

  const PatientFormScreen({super.key, this.patient});

  @override
  State<PatientFormScreen> createState() => _PatientFormScreenState();
}

class _PatientFormScreenState extends State<PatientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _emergencyCtrl;

  late DateTime _dob;
  late String _gender;
  String? _bloodGroup;
  String _patientId = '';
  bool _isSaving = false;

  bool get _isEditing => widget.patient != null;

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _nameCtrl = TextEditingController(text: p?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: p?.phone ?? '');
    _emailCtrl = TextEditingController(text: p?.email ?? '');
    _addressCtrl = TextEditingController(text: p?.address ?? '');
    _emergencyCtrl = TextEditingController(text: p?.emergencyContact ?? '');
    _dob = p?.dateOfBirth ?? DateTime(1995, 1, 1);
    _gender = p?.gender ?? MedicalConstants.genders.first;
    _bloodGroup = p?.bloodGroup;
    _patientId = p?.patientId ?? '';
    if (!_isEditing) {
      _initPatientId();
    }
  }

  Future<void> _initPatientId() async {
    final id = await context.read<PatientProvider>().generatePatientId();
    if (mounted) setState(() => _patientId = id);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _emergencyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final provider = context.read<PatientProvider>();
    final model = PatientModel(
      patientId: _patientId,
      fullName: _nameCtrl.text.trim(),
      dateOfBirth: _dob,
      gender: _gender,
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      bloodGroup: _bloodGroup,
      emergencyContact:
          _emergencyCtrl.text.trim().isEmpty ? null : _emergencyCtrl.text.trim(),
      createdAt: widget.patient?.createdAt ?? DateTime.now(),
    );

    final ok = _isEditing
        ? await provider.updatePatient(model)
        : await provider.addPatient(model);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              _isEditing ? 'Patient updated.' : 'Patient registered ($_patientId).'),
        ),
      );
      Navigator.of(context).pop(model);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Failed to save patient')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Patient' : 'Register Patient'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Patient ID'),
              child: Text(
                _patientId.isEmpty ? 'Generating...' : _patientId,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nameCtrl,
              validator: (v) => AppValidators.requiredField(v, 'Full name'),
              decoration: const InputDecoration(labelText: 'Full Name *'),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickDob,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date of Birth *',
                        suffixIcon: Icon(Icons.calendar_today, size: 18),
                      ),
                      child: Text(AppDateUtils.formatDate(_dob)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _gender,
                    decoration: const InputDecoration(labelText: 'Gender *'),
                    items: MedicalConstants.genders
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) => setState(() => _gender = v ?? 'Male'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              validator: (v) => AppValidators.phone(v),
              decoration: const InputDecoration(labelText: 'Phone Number *'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => AppValidators.email(v, isRequired: false),
              decoration: const InputDecoration(labelText: 'Email (Optional)'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              validator: (v) => AppValidators.requiredField(v, 'Address'),
              decoration: const InputDecoration(labelText: 'Address *'),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    value: _bloodGroup,
                    decoration:
                        const InputDecoration(labelText: 'Blood Group (Opt.)'),
                    items: [
                      const DropdownMenuItem<String?>(
                          value: null, child: Text('Not specified')),
                      ...MedicalConstants.bloodGroups.map(
                        (b) => DropdownMenuItem<String?>(
                            value: b, child: Text(b)),
                      ),
                    ],
                    onChanged: (v) => setState(() => _bloodGroup = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _emergencyCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                        labelText: 'Emergency Contact (Opt.)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(_isEditing ? 'Update Patient' : 'Register Patient'),
            ),
          ],
        ),
      ),
    );
  }
}
