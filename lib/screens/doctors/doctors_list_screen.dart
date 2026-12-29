import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/search_filter_bar.dart';
import '../../core/widgets/status_badge.dart';
import '../../providers/auth_provider.dart';
import '../../providers/doctor_provider.dart';
import 'doctor_detail_screen.dart';
import 'doctor_form_screen.dart';

class DoctorsListScreen extends StatefulWidget {
  const DoctorsListScreen({super.key});

  @override
  State<DoctorsListScreen> createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends State<DoctorsListScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DoctorProvider>();
    final isAdmin = context.watch<AuthProvider>().role == UserRoles.admin;
    final doctors = provider.filteredDoctors;

    return Scaffold(
      appBar: AppBar(title: const Text('Doctors')),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              heroTag: 'fab_doctors',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DoctorFormScreen()),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Doctor'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SearchFilterBar(
              controller: _searchCtrl,
              hintText: 'Search doctors by name or specialization...',
              onChanged: provider.setSearchQuery,
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                'All',
                ...MedicalConstants.specializations,
              ].map((spec) {
                final selected = provider.selectedSpecialization == spec;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(spec),
                    selected: selected,
                    onSelected: (_) => provider.setSpecialization(spec),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : doctors.isEmpty
                    ? const EmptyState(
                        icon: Icons.medical_services_outlined,
                        title: 'No Doctors Found',
                        message: 'Try adjusting your search or specialization filter.',
                      )
                    : RefreshIndicator(
                        onRefresh: provider.loadDoctors,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: doctors.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final doc = doctors[index];
                            return AppCard(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DoctorDetailScreen(doctor: doc),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 26,
                                    backgroundColor: AppColors.secondaryLight,
                                    child: Text(
                                      doc.fullName
                                          .replaceFirst('Dr. ', '')
                                          .substring(0, 1)
                                          .toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.secondary,
                                        fontSize: 18,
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
                                          doc.fullName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${doc.specialization} • ${doc.experience} yrs exp',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Fee: \$${doc.consultationFee.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(
                                    status: doc.availability
                                        ? 'Available'
                                        : 'Unavailable',
                                  ),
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
