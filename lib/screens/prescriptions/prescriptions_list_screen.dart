import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../providers/auth_provider.dart';
import '../../providers/clinic_provider.dart';
import '../../providers/patient_provider.dart';
import 'prescription_detail_screen.dart';
import 'prescription_form_screen.dart';

class PrescriptionsListScreen extends StatelessWidget {
  const PrescriptionsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final clinic = context.watch<ClinicProvider>();
    final patients = context.watch<PatientProvider>();
    final isDoctor = context.watch<AuthProvider>().role == UserRoles.doctor;
    final list = clinic.prescriptions;

    return Scaffold(
      appBar: AppBar(title: const Text('Prescriptions')),
      floatingActionButton: isDoctor
          ? FloatingActionButton.extended(
              heroTag: 'fab_prescriptions',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PrescriptionFormScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('New Rx'),
            )
          : null,
      body: list.isEmpty
          ? const EmptyState(
              icon: Icons.medication_outlined,
              title: 'No Prescriptions',
              message: 'Issued prescriptions will appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final rx = list[i];
                final patient = patients.getById(rx.patientId);
                return AppCard(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            PrescriptionDetailScreen(prescription: rx),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.medication_rounded,
                            color: AppColors.secondary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patient?.fullName ?? rx.patientId,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                            Text(
                              '${rx.prescriptionId} • ${rx.medicines.length} medicine(s)',
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.textSecondary),
                            ),
                            Text(
                              AppDateUtils.formatDate(rx.createdAt),
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.picture_as_pdf_outlined,
                          color: AppColors.primary),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
