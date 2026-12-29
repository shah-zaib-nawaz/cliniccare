import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/pdf_service.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_card.dart';
import '../../models/doctor_model.dart';
import '../../models/patient_model.dart';
import '../../models/prescription_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/clinic_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/patient_provider.dart';
import 'prescription_form_screen.dart';

class PrescriptionDetailScreen extends StatelessWidget {
  final PrescriptionModel prescription;

  const PrescriptionDetailScreen({super.key, required this.prescription});

  @override
  Widget build(BuildContext context) {
    final clinic = context.watch<ClinicProvider>();
    final patients = context.watch<PatientProvider>();
    final doctors = context.watch<DoctorProvider>();
    final isDoctor = context.watch<AuthProvider>().role == UserRoles.doctor;

    final patient = patients.getById(prescription.patientId) ??
        PatientModel(
          patientId: prescription.patientId,
          fullName: prescription.patientId,
          dateOfBirth: DateTime(1990),
          gender: 'N/A',
          phone: 'N/A',
          address: 'N/A',
          createdAt: DateTime.now(),
        );
    final doctor = doctors.getById(prescription.doctorId) ??
        DoctorModel(
          doctorId: prescription.doctorId,
          userId: '',
          fullName: prescription.doctorId,
          email: '',
          phone: '',
          specialization: '',
          qualification: '',
          experience: 0,
          consultationFee: 0,
          availability: true,
        );
    final visitMatch =
        clinic.visits.where((v) => v.visitId == prescription.visitId);
    final visit = visitMatch.isNotEmpty ? visitMatch.first : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(prescription.prescriptionId),
        actions: [
          if (isDoctor)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        PrescriptionFormScreen(existing: prescription),
                  ),
                );
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  clinic.clinicSettings.clinicName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Date: ${AppDateUtils.formatDate(prescription.createdAt)}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
                const Divider(height: 20),
                Text('Patient: ${patient.fullName} (${patient.patientId})',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('Doctor: ${doctor.fullName} (${doctor.specialization})',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textSecondary)),
                if (visit != null) ...[
                  const SizedBox(height: 8),
                  Text('Diagnosis: ${visit.diagnosis}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Medicines',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...prescription.medicines.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${m.name} — ${m.dosage}',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('${m.frequency} for ${m.duration}',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
          ),
          if (prescription.instructions.isNotEmpty) ...[
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Instructions',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(prescription.instructions,
                      style: const TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              final bytes = await PdfService.buildPrescriptionPdf(
                clinic: clinic.clinicSettings,
                prescription: prescription,
                patient: patient,
                doctor: doctor,
                visit: visit,
              );
              await Printing.layoutPdf(onLayout: (_) async => bytes);
            },
            icon: const Icon(Icons.print_outlined),
            label: const Text('Print / Save PDF'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              final bytes = await PdfService.buildPrescriptionPdf(
                clinic: clinic.clinicSettings,
                prescription: prescription,
                patient: patient,
                doctor: doctor,
                visit: visit,
              );
              await Printing.sharePdf(
                bytes: bytes,
                filename: '${prescription.prescriptionId}.pdf',
              );
            },
            icon: const Icon(Icons.share_outlined),
            label: const Text('Share PDF'),
          ),
        ],
      ),
    );
  }
}
