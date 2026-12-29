import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/pdf_service.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/appointment_model.dart';
import '../../models/doctor_model.dart';
import '../../models/patient_model.dart';
import '../../models/payment_model.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/clinic_provider.dart';
import '../../providers/doctor_provider.dart';
import '../../providers/patient_provider.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final clinic = context.watch<ClinicProvider>();
    final appts = context.watch<AppointmentProvider>().appointments;
    final patients = context.watch<PatientProvider>();
    final doctors = context.watch<DoctorProvider>();

    final paidApptIds = clinic.payments
        .where((p) => p.paymentStatus == PaymentStatus.paid)
        .map((p) => p.appointmentId)
        .toSet();
    final unpaidAppts = appts
        .where((a) =>
            a.status != AppointmentStatus.cancelled &&
            !paidApptIds.contains(a.appointmentId))
        .toList();

    final filteredPayments = _statusFilter == 'All'
        ? clinic.payments
        : clinic.payments
            .where((p) => p.paymentStatus == _statusFilter)
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_payments',
        onPressed: () => _showRecordPaymentSheet(context, unpaidAppts),
        icon: const Icon(Icons.add),
        label: const Text('Record Payment'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: "Today's Revenue",
                  value: '\$${clinic.todayRevenue.toStringAsFixed(0)}',
                  icon: Icons.today_rounded,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  title: 'Total Revenue',
                  value: '\$${clinic.totalRevenue.toStringAsFixed(0)}',
                  icon: Icons.account_balance_wallet_outlined,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (unpaidAppts.isNotEmpty) ...[
            Text(
              'Unpaid Appointments (${unpaidAppts.length})',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...unpaidAppts.take(3).map((a) {
              final pat = patients.getById(a.patientId);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  color: AppColors.warningLight.withOpacity(0.35),
                  onTap: () => _showRecordPaymentSheet(context, unpaidAppts,
                      initialAppointment: a),
                  child: Row(
                    children: [
                      const Icon(Icons.pending_actions,
                          color: AppColors.warning),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pat?.fullName ?? a.patientId,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${a.appointmentId} • \$${a.consultationFee.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const Text('Collect',
                          style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
          ],
          const Text(
            'Payment History',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ['All', ...PaymentStatus.all].map((st) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(st),
                    selected: _statusFilter == st,
                    onSelected: (_) => setState(() => _statusFilter = st),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          if (filteredPayments.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No Payments',
              message: 'Recorded clinic payments will appear here.',
            )
          else
            ...filteredPayments.map((pay) {
              final pat = patients.getById(pay.patientId) ??
                  PatientModel(
                    patientId: pay.patientId,
                    fullName: pay.patientId,
                    dateOfBirth: DateTime(1990),
                    gender: 'N/A',
                    phone: '',
                    address: '',
                    createdAt: DateTime.now(),
                  );
              final doc = doctors.getById(pay.doctorId) ??
                  DoctorModel(
                    doctorId: pay.doctorId,
                    userId: '',
                    fullName: pay.doctorId,
                    email: '',
                    phone: '',
                    specialization: '',
                    qualification: '',
                    experience: 0,
                    consultationFee: 0,
                    availability: true,
                  );

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            pat.fullName,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                          StatusBadge(status: pay.paymentStatus),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${pay.totalAmount.toStringAsFixed(2)} (${pay.paymentMethod}) • ${AppDateUtils.formatDate(pay.paymentDate)}',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ActionChip(
                            avatar: const Icon(Icons.receipt_outlined, size: 16),
                            label: const Text('Receipt PDF'),
                            onPressed: () async {
                              final bytes =
                                  await PdfService.buildPaymentReceiptPdf(
                                clinic: clinic.clinicSettings,
                                payment: pay,
                                patient: pat,
                                doctor: doc,
                              );
                              await Printing.layoutPdf(
                                  onLayout: (_) async => bytes);
                            },
                          ),
                          const SizedBox(width: 8),
                          if (pay.paymentStatus == PaymentStatus.pending)
                            ActionChip(
                              label: const Text('Mark Paid'),
                              onPressed: () => clinic.updatePayment(
                                pay.copyWith(paymentStatus: PaymentStatus.paid),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _showRecordPaymentSheet(
    BuildContext context,
    List<AppointmentModel> unpaidAppts, {
    AppointmentModel? initialAppointment,
  }) async {
    if (unpaidAppts.isEmpty && initialAppointment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No unpaid appointments available.')),
      );
      return;
    }

    AppointmentModel selectedAppt =
        initialAppointment ?? unpaidAppts.first;
    final discountCtrl = TextEditingController(text: '0');
    String method = PaymentMethods.cash;
    String status = PaymentStatus.paid;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
              16, 20, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Record Payment',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<AppointmentModel>(
                value: selectedAppt,
                decoration: const InputDecoration(labelText: 'Appointment'),
                items: unpaidAppts
                    .map((a) => DropdownMenuItem(
                          value: a,
                          child: Text(
                              '${a.appointmentId} (\$${a.consultationFee.toStringAsFixed(0)})'),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setSheetState(() => selectedAppt = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: discountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Discount (\$)'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: method,
                      decoration: const InputDecoration(labelText: 'Method'),
                      items: PaymentMethods.all
                          .map(
                              (m) => DropdownMenuItem(value: m, child: Text(m)))
                          .toList(),
                      onChanged: (v) =>
                          setSheetState(() => method = v ?? PaymentMethods.cash),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: PaymentStatus.all
                          .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) =>
                          setSheetState(() => status = v ?? PaymentStatus.paid),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () async {
                  final id =
                      'PAY-${(DateTime.now().millisecondsSinceEpoch % 100000).toString().padLeft(5, '0')}';
                  final payment = PaymentModel(
                    paymentId: id,
                    patientId: selectedAppt.patientId,
                    appointmentId: selectedAppt.appointmentId,
                    doctorId: selectedAppt.doctorId,
                    amount: selectedAppt.consultationFee,
                    discount: double.tryParse(discountCtrl.text.trim()) ?? 0.0,
                    paymentMethod: method,
                    paymentStatus: status,
                    paymentDate: DateTime.now(),
                  );
                  await context.read<ClinicProvider>().recordPayment(payment);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Payment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
