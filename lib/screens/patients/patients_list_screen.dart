import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/search_filter_bar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/patient_provider.dart';
import 'patient_form_screen.dart';
import 'patient_profile_screen.dart';

class PatientsListScreen extends StatefulWidget {
  const PatientsListScreen({super.key});

  @override
  State<PatientsListScreen> createState() => _PatientsListScreenState();
}

class _PatientsListScreenState extends State<PatientsListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PatientProvider>();
    final role = context.watch<AuthProvider>().role;
    final canAdd =
        role == UserRoles.admin || role == UserRoles.receptionist;
    final patients = provider.filteredPatients;

    return Scaffold(
      appBar: AppBar(title: const Text('Patients')),
      floatingActionButton: canAdd
          ? FloatingActionButton.extended(
              heroTag: 'fab_patients',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PatientFormScreen()),
                );
              },
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Register'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SearchFilterBar(
              controller: _searchController,
              hintText: 'Search by name, phone, or Patient ID...',
              onChanged: provider.setSearchQuery,
            ),
          ),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : patients.isEmpty
                    ? EmptyState(
                        icon: Icons.people_outline,
                        title: 'No Patients Found',
                        message: provider.searchQuery.isNotEmpty
                            ? 'Try another name, phone, or ID.'
                            : 'Register your first patient to get started.',
                      )
                    : RefreshIndicator(
                        onRefresh: provider.loadPatients,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: patients.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final p = patients[index];
                            final age = AppDateUtils.calculateAge(p.dateOfBirth);
                            return AppCard(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PatientProfileScreen(patient: p),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: AppColors.primaryLight,
                                    child: Text(
                                      p.fullName.substring(0, 1).toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.fullName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${p.patientId} • $age yrs • ${p.gender}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          p.phone,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (p.bloodGroup != null &&
                                      p.bloodGroup!.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.errorLight,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        p.bloodGroup!,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.error,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.chevron_right,
                                      color: AppColors.textMuted),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
