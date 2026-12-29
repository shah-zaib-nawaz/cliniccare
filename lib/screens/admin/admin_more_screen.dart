import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/widgets/app_card.dart';
import '../payments/payments_screen.dart';
import '../profile/profile_screen.dart';
import 'clinic_settings_screen.dart';
import 'receptionists_screen.dart';
import 'reports_screen.dart';

class AdminMoreScreen extends StatelessWidget {
  const AdminMoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Administration')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _menuTile(
            context,
            icon: Icons.support_agent_outlined,
            color: AppColors.primary,
            title: 'Receptionists',
            subtitle: 'Manage front-desk staff accounts',
            screen: const ReceptionistsScreen(),
          ),
          const SizedBox(height: 10),
          _menuTile(
            context,
            icon: Icons.payments_outlined,
            color: AppColors.secondary,
            title: 'Payments & Billing',
            subtitle: 'View payment history and revenue',
            screen: const PaymentsScreen(),
          ),
          const SizedBox(height: 10),
          _menuTile(
            context,
            icon: Icons.bar_chart_rounded,
            color: AppColors.info,
            title: 'Reports & Analytics',
            subtitle: 'Appointments and revenue summaries',
            screen: const ReportsScreen(),
          ),
          const SizedBox(height: 10),
          _menuTile(
            context,
            icon: Icons.settings_outlined,
            color: AppColors.warning,
            title: 'Clinic Settings',
            subtitle: 'Clinic name, contact details, hours',
            screen: const ClinicSettingsScreen(),
          ),
          const SizedBox(height: 10),
          _menuTile(
            context,
            icon: Icons.person_outline,
            color: AppColors.textSecondary,
            title: 'My Profile & Logout',
            subtitle: 'Account details and notifications',
            screen: const ProfileScreen(),
          ),
        ],
      ),
    );
  }

  Widget _menuTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required Widget screen,
  }) {
    return AppCard(
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => screen)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ],
      ),
    );
  }
}
