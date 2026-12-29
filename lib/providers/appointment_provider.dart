import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import '../models/appointment_model.dart';
import '../services/appointment_service.dart';

class AppointmentProvider extends ChangeNotifier {
  final AppointmentService _service = AppointmentService();

  List<AppointmentModel> _appointments = [];
  bool _isLoading = false;
  String? _error;
  String _statusFilter = 'All';
  String _doctorFilter = 'All';
  DateTime? _dateFilter;
  String _searchQuery = '';

  List<AppointmentModel> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get statusFilter => _statusFilter;
  String get doctorFilter => _doctorFilter;
  DateTime? get dateFilter => _dateFilter;
  String get searchQuery => _searchQuery;

  List<AppointmentModel> get todayAppointments {
    final now = DateTime.now();
    return _appointments
        .where((a) => AppDateUtils.isSameDay(a.appointmentDate, now))
        .toList();
  }

  List<AppointmentModel> get filteredAppointments {
    return _appointments.where((a) {
      final matchStatus = _statusFilter == 'All' || a.status == _statusFilter;
      final matchDoc = _doctorFilter == 'All' || a.doctorId == _doctorFilter;
      final matchDate = _dateFilter == null ||
          AppDateUtils.isSameDay(a.appointmentDate, _dateFilter!);
      final q = _searchQuery.trim().toLowerCase();
      final matchSearch = q.isEmpty ||
          a.appointmentId.toLowerCase().contains(q) ||
          a.patientId.toLowerCase().contains(q) ||
          a.doctorId.toLowerCase().contains(q) ||
          a.reason.toLowerCase().contains(q);
      return matchStatus && matchDoc && matchDate && matchSearch;
    }).toList();
  }

  List<String> bookedSlotsForDoctorOnDate(String doctorId, DateTime date) {
    return _appointments
        .where((a) =>
            a.doctorId == doctorId &&
            AppDateUtils.isSameDay(a.appointmentDate, date) &&
            a.status != AppointmentStatus.cancelled)
        .map((a) => a.startTime)
        .toList();
  }

  void setFilters({
    String? status,
    String? doctorId,
    DateTime? date,
    bool clearDate = false,
    String? search,
  }) {
    if (status != null) _statusFilter = status;
    if (doctorId != null) _doctorFilter = doctorId;
    if (clearDate) {
      _dateFilter = null;
    } else if (date != null) {
      _dateFilter = date;
    }
    if (search != null) _searchQuery = search;
    notifyListeners();
  }

  Future<void> loadAppointments({String? doctorId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _appointments = await _service.fetchAppointments(doctorId: doctorId);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> bookAppointment(AppointmentModel appointment) async {
    _error = null;
    try {
      final created = await _service.bookAppointment(appointment);
      _appointments.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStatus(AppointmentModel appointment, String status) async {
    try {
      await _service.updateStatus(appointment, status);
      final idx = _appointments
          .indexWhere((a) => a.appointmentId == appointment.appointmentId);
      if (idx != -1) {
        _appointments[idx] = appointment.copyWith(status: status);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
