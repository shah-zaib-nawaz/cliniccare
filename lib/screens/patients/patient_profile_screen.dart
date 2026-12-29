import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/patient_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/clinic_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/patient_provider.dart';
import '../prescriptions/prescription_detail_screen.dart';
import 'patient_form_screen.dart';

class PatientProfileScreen extends StatefulWidget {
  final PatientModel patient;

  const PatientProfileScreen({super.key, required this.patient});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  late PatientModel _patient;

  @override
  void initState() {
    super.initState();
    _patient = widget.patient;
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().role;
    final canEdit = role == UserRoles.admin || role == UserRoles.receptionist;
    final canDelete = role == UserRoles.admin || role == UserRoles.receptionist;
    final canViewClinical = role == UserRoles.admin || role == UserRoles.doctor;
    final canViewPayments =
        role == UserRoles.admin || role == UserRoles.receptionist;

    final appts = context
        .watch<AppointmentProvider>()
        .appointments
        .where((a) => a.patientId == _patient.patientId)
        .toList();
    final clinic = context.watch<ClinicProvider>();
    final doctors = context.watch<DoctorProvider>();

    final visits = clinic.visits
        .where((v) => v.patientId == _patient.patientId)
        .toList();
    final prescriptions = clinic.prescriptions
        .where((rx) => rx.patientId == _patient.patientId)
        .toList();
    final payments = clinic.payments
        .where((p) => p.patientId == _patient.patientId)
        .toList();

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_patient.fullName),
          actions: [
            if (canEdit)
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  final updated = await Navigator.of(context).push<PatientModel>(
                    MaterialPageRoute(
                      builder: (_) => PatientFormScreen(patient: _patient),
                    ),
                  );
                  if (updated != null && mounted) {
                    setState(() => _patient = updated);
                  }
                },
              ),
            if (canDelete)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                onPressed: () async {
                  final ok = await ConfirmDialog.show(
                    context,
                    title: 'Delete Patient',
                    message:
                        'Delete ${_patient.fullName} (${_patient.patientId})? Active appointments must be cancelled first.',
                    confirmLabel: 'Delete',
                    isDestructive: true,
                  );
                  if (ok && context.mounted) {
                    final provider = context.read<PatientProvider>();
                    final deleted =
                        await provider.deletePatient(_patient.patientId);
                    if (context.mounted) {
                      if (deleted) {
                        Navigator.of(context).pop();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text(provider.error ?? 'Failed to delete'),
                          ),
                        );
                      }
                    }
                  }
                },
              ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Appointments'),
              Tab(text: 'Medical History'),
              Tab(text: 'Payments'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // 1. Overview
            ListView(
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
                            backgroundColor: AppColors.primaryLight,
                            child: Text(
                              _patient.fullName.substring(0, 1).toUpperCase(),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _patient.fullName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'ID: ${_patient.patientId}',
                                  style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _row('Age / Gender',
                          '${AppDateUtils.calculateAge(_patient.dateOfBirth)} yrs / ${_patient.gender}'),
                      _row('Date of Birth',
                          AppDateUtils.formatDate(_patient.dateOfBirth)),
                      _row('Phone', _patient.phone),
                      _row('Email', _patient.email ?? 'N/A'),
                      _row('Blood Group', _patient.bloodGroup ?? 'N/A'),
                      _row('Address', _patient.address),
                      _row('Emergency Contact',
                          _patient.emergencyContact ?? 'N/A'),
                      _row('Registered',
                          AppDateUtils.formatDate(_patient.createdAt)),
                    ],
                  ),
                ),
              ],
            ),

            // 2. Appointments
            appts.isEmpty
                ? const Center(child: Text('No appointments recorded.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: appts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final a = appts[i];
                      final doc = doctors.getById(a.doctorId);
                      return AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppDateUtils.formatDate(a.appointmentDate),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                StatusBadge(status: a.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${AppDateUtils.format12Hour(a.startTime)} • ${doc?.fullName ?? a.doctorId}',
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.textSecondary),
                            ),
                            if (a.reason.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text('Reason: ${a.reason}',
                                  style: const TextStyle(fontSize: 12)),
                            ],
                          ],
                        ),
                      );
                    },
                  ),

            // 3. Medical History & Prescriptions
            !canViewClinical
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Clinical diagnoses and prescriptions are restricted to Doctors and Administrators.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'Medical Visits',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      if (visits.isEmpty)
                        const Text('No visits recorded.',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ...visits.map((v) {
                        final doc = doctors.getById(v.doctorId);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      AppDateUtils.formatDate(v.createdAt),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      doc?.fullName ?? v.doctorId,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.primary),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text('Diagnosis: ${v.diagnosis}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                Text('Complaint: ${v.complaint}',
                                    style: const TextStyle(fontSize: 13)),
                                Text('Treatment: ${v.treatmentNotes}',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary)),
                                if (v.followUpDate != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      'Follow-up: ${AppDateUtils.formatDate(v.followUpDate!)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      const Text(
                        'Prescriptions',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      if (prescriptions.isEmpty)
                        const Text('No prescriptions issued.',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ...prescriptions.map((rx) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppCard(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PrescriptionDetailScreen(
                                    prescription: rx,
                                  ),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                const Icon(Icons.medication_outlined,
                                    color: AppColors.secondary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(rx.prescriptionId,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      Text(
                                        '${rx.medicines.length} medicine(s) • ${AppDateUtils.formatDate(rx.createdAt)}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),

            // 4. Payments
            !canViewPayments
                ? const Center(
                    child: Text(
                      'Payment records are restricted to Admin and Receptionists.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : payments.isEmpty
                    ? const Center(child: Text('No payment records.'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: payments.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final pay = payments[i];
                          return AppCard(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '\$${pay.totalAmount.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      '${pay.paymentMethod} • ${AppDateUtils.formatDate(pay.paymentDate)}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                                StatusBadge(status: pay.paymentStatus),
                              ],
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
