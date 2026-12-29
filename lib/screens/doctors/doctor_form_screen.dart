import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../models/doctor_model.dart';
import '../../providers/doctor_provider.dart';

class DoctorFormScreen extends StatefulWidget {
  final DoctorModel? doctor;

  const DoctorFormScreen({super.key, this.doctor});

  @override
  State<DoctorFormScreen> createState() => _DoctorFormScreenState();
}

class _DoctorFormScreenState extends State<DoctorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _qualCtrl;
  late final TextEditingController _expCtrl;
  late final TextEditingController _feeCtrl;

  late String _specialization;
  bool _isSaving = false;

  bool get _isEditing => widget.doctor != null;

  @override
  void initState() {
    super.initState();
    final d = widget.doctor;
    _nameCtrl = TextEditingController(text: d?.fullName ?? '');
    _emailCtrl = TextEditingController(text: d?.email ?? '');
    _phoneCtrl = TextEditingController(text: d?.phone ?? '');
    _passwordCtrl = TextEditingController();
    _qualCtrl = TextEditingController(text: d?.qualification ?? '');
    _expCtrl = TextEditingController(text: d?.experience.toString() ?? '5');
    _feeCtrl =
        TextEditingController(text: d?.consultationFee.toStringAsFixed(0) ?? '100');
    _specialization =
        d?.specialization ?? MedicalConstants.specializations.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _qualCtrl.dispose();
    _expCtrl.dispose();
    _feeCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final provider = context.read<DoctorProvider>();

    bool ok;
    if (_isEditing) {
      final updated = widget.doctor!.copyWith(
        fullName: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        specialization: _specialization,
        qualification: _qualCtrl.text.trim(),
        experience: int.tryParse(_expCtrl.text.trim()) ?? 0,
        consultationFee: double.tryParse(_feeCtrl.text.trim()) ?? 0.0,
      );
      ok = await provider.updateDoctor(updated);
    } else {
      ok = await provider.addDoctor(
        fullName: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        password: _passwordCtrl.text,
        specialization: _specialization,
        qualification: _qualCtrl.text.trim(),
        experience: int.tryParse(_expCtrl.text.trim()) ?? 0,
        consultationFee: double.tryParse(_feeCtrl.text.trim()) ?? 0.0,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Doctor updated.' : 'Doctor added.'),
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Failed to save doctor')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Doctor' : 'Add Doctor')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              validator: (v) => AppValidators.requiredField(v, 'Full name'),
              decoration: const InputDecoration(labelText: 'Full Name *'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailCtrl,
              enabled: !_isEditing,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => AppValidators.email(v),
              decoration: const InputDecoration(labelText: 'Email Address *'),
            ),
            const SizedBox(height: 14),
            if (!_isEditing) ...[
              TextFormField(
                controller: _passwordCtrl,
                obscureText: true,
                validator: AppValidators.password,
                decoration:
                    const InputDecoration(labelText: 'Initial Password *'),
              ),
              const SizedBox(height: 14),
            ],
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              validator: (v) => AppValidators.phone(v),
              decoration: const InputDecoration(labelText: 'Phone Number *'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _specialization,
              decoration: const InputDecoration(labelText: 'Specialization *'),
              items: MedicalConstants.specializations
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(
                  () => _specialization = v ?? MedicalConstants.specializations.first),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _qualCtrl,
              validator: (v) => AppValidators.requiredField(v, 'Qualification'),
              decoration: const InputDecoration(
                labelText: 'Qualification *',
                hintText: 'e.g., MBBS, MD',
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _expCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        AppValidators.positiveNumber(v, 'Experience'),
                    decoration:
                        const InputDecoration(labelText: 'Experience (yrs) *'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _feeCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        AppValidators.positiveNumber(v, 'Consultation fee'),
                    decoration: const InputDecoration(
                        labelText: 'Consultation Fee (\$) *'),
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
                  : Text(_isEditing ? 'Save Changes' : 'Create Doctor Account'),
            ),
          ],
        ),
      ),
    );
  }
}
