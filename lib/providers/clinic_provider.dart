import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../models/notification_model.dart';
import '../models/payment_model.dart';
import '../models/prescription_model.dart';
import '../models/visit_model.dart';
import '../services/notification_service.dart';
import '../services/payment_service.dart';
import '../services/prescription_service.dart';
import '../services/visit_service.dart';

class ClinicProvider extends ChangeNotifier {
  final VisitService _visitService = VisitService();
  final PrescriptionService _prescriptionService = PrescriptionService();
  final PaymentService _paymentService = PaymentService();
  final NotificationService _notificationService = NotificationService();

  List<VisitModel> _visits = [];
  List<PrescriptionModel> _prescriptions = [];
  List<PaymentModel> _payments = [];
  List<AppNotificationModel> _notifications = [];
  ClinicSettingsModel _clinicSettings = ClinicSettingsModel.defaults();
  bool _isLoading = false;
  String? _error;

  List<VisitModel> get visits => _visits;
  List<PrescriptionModel> get prescriptions => _prescriptions;
  List<PaymentModel> get payments => _payments;
  List<AppNotificationModel> get notifications => _notifications;
  ClinicSettingsModel get clinicSettings => _clinicSettings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  double get totalRevenue => _payments
      .where((p) => p.paymentStatus == PaymentStatus.paid)
      .fold(0.0, (sum, p) => sum + p.totalAmount);

  double get todayRevenue {
    final now = DateTime.now();
    return _payments
        .where((p) =>
            p.paymentStatus == PaymentStatus.paid &&
            p.paymentDate.year == now.year &&
            p.paymentDate.month == now.month &&
            p.paymentDate.day == now.day)
        .fold(0.0, (sum, p) => sum + p.totalAmount);
  }

  Future<void> loadAll({required String userId, String? doctorId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _clinicSettings = await _notificationService.fetchClinicSettings();
      _visits = await _visitService.fetchVisits(doctorId: doctorId);
      _prescriptions =
          await _prescriptionService.fetchPrescriptions(doctorId: doctorId);
      if (doctorId == null) {
        _payments = await _paymentService.fetchPayments();
      }
      _notifications = await _notificationService.fetchNotifications(userId);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addVisit(VisitModel visit) async {
    try {
      final created = await _visitService.addVisit(visit);
      _visits.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> addPrescription(PrescriptionModel prescription) async {
    try {
      final created =
          await _prescriptionService.createPrescription(prescription);
      _prescriptions.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePrescription(PrescriptionModel prescription) async {
    try {
      await _prescriptionService.updatePrescription(prescription);
      final idx = _prescriptions.indexWhere(
          (p) => p.prescriptionId == prescription.prescriptionId);
      if (idx != -1) _prescriptions[idx] = prescription;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> recordPayment(PaymentModel payment) async {
    try {
      final created = await _paymentService.recordPayment(payment);
      _payments.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePayment(PaymentModel payment) async {
    try {
      await _paymentService.updatePayment(payment);
      final idx =
          _payments.indexWhere((p) => p.paymentId == payment.paymentId);
      if (idx != -1) _payments[idx] = payment;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> pushNotification({
    required String userId,
    required String title,
    required String message,
  }) async {
    await _notificationService.createNotification(
      userId: userId,
      title: title,
      message: message,
    );
    _notifications = await _notificationService.fetchNotifications(userId);
    notifyListeners();
  }

  Future<void> markNotificationRead(String id) async {
    await _notificationService.markAsRead(id);
    final idx = _notifications.indexWhere((n) => n.notificationId == id);
    if (idx != -1) {
      final old = _notifications[idx];
      _notifications[idx] = AppNotificationModel(
        notificationId: old.notificationId,
        userId: old.userId,
        title: old.title,
        message: old.message,
        isRead: true,
        createdAt: old.createdAt,
      );
      notifyListeners();
    }
  }

  Future<void> saveClinicSettings(ClinicSettingsModel settings) async {
    await _notificationService.saveClinicSettings(settings);
    _clinicSettings = settings;
    notifyListeners();
  }
}
