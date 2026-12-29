import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../constants/app_constants.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final colors = _resolveColors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.$1,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: colors.$2,
        ),
      ),
    );
  }

  (Color, Color) _resolveColors(String value) {
    switch (value) {
      case AppointmentStatus.completed:
      case PaymentStatus.paid:
      case 'Active':
      case 'Available':
        return (AppColors.successLight, AppColors.success);
      case AppointmentStatus.confirmed:
      case AppointmentStatus.checkedIn:
      case AppointmentStatus.inProgress:
        return (AppColors.infoLight, AppColors.info);
      case AppointmentStatus.pending:
      case PaymentStatus.pending:
        return (AppColors.warningLight, AppColors.warning);
      case AppointmentStatus.cancelled:
      case AppointmentStatus.noShow:
      case PaymentStatus.refunded:
      case 'Inactive':
      case 'Unavailable':
        return (AppColors.errorLight, AppColors.error);
      default:
        return (AppColors.primaryLight, AppColors.primary);
    }
  }
}
