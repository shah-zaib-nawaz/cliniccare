import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/validators.dart';
import '../../models/notification_model.dart';
import '../../providers/clinic_provider.dart';

class ClinicSettingsScreen extends StatefulWidget {
  const ClinicSettingsScreen({super.key});

  @override
  State<ClinicSettingsScreen> createState() => _ClinicSettingsScreenState();
}

class _ClinicSettingsScreenState extends State<ClinicSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _hoursCtrl;
  late int _slotDuration;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final s = context.read<ClinicProvider>().clinicSettings;
    _nameCtrl = TextEditingController(text: s.clinicName);
    _addressCtrl = TextEditingController(text: s.address);
    _phoneCtrl = TextEditingController(text: s.phone);
    _emailCtrl = TextEditingController(text: s.email);
    _hoursCtrl = TextEditingController(text: s.openingHours);
    _slotDuration = s.defaultSlotDuration;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _hoursCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    await context.read<ClinicProvider>().saveClinicSettings(
          ClinicSettingsModel(
            clinicName: _nameCtrl.text.trim(),
            address: _addressCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            openingHours: _hoursCtrl.text.trim(),
            defaultSlotDuration: _slotDuration,
          ),
        );
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Clinic settings saved.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clinic Settings')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              validator: (v) => AppValidators.requiredField(v, 'Clinic name'),
              decoration: const InputDecoration(labelText: 'Clinic Name *'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              validator: (v) => AppValidators.requiredField(v, 'Address'),
              decoration: const InputDecoration(labelText: 'Clinic Address *'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              validator: (v) => AppValidators.phone(v),
              decoration: const InputDecoration(labelText: 'Phone Number *'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailCtrl,
              validator: (v) => AppValidators.email(v),
              decoration: const InputDecoration(labelText: 'Email *'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _hoursCtrl,
              validator: (v) => AppValidators.requiredField(v, 'Opening hours'),
              decoration: const InputDecoration(labelText: 'Opening Hours *'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              value: _slotDuration,
              decoration: const InputDecoration(
                  labelText: 'Default Consultation Slot (mins)'),
              items: [15, 20, 30, 45, 60]
                  .map((m) => DropdownMenuItem(value: m, child: Text('$m mins')))
                  .toList(),
              onChanged: (v) => setState(() => _slotDuration = v ?? 30),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: const Text('Save Settings'),
            ),
          ],
        ),
      ),
    );
  }
}
