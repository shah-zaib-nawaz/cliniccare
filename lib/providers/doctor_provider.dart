import 'package:flutter/material.dart';
import '../models/doctor_model.dart';
import '../models/doctor_schedule_model.dart';
import '../models/receptionist_model.dart';
import '../services/doctor_service.dart';

class DoctorProvider extends ChangeNotifier {
  final DoctorService _service = DoctorService();

  List<DoctorModel> _doctors = [];
  List<ReceptionistModel> _receptionists = [];
  final Map<String, List<DoctorScheduleModel>> _schedulesByDoctor = {};
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _selectedSpecialization = 'All';

  List<DoctorModel> get doctors => _doctors;
  List<ReceptionistModel> get receptionists => _receptionists;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get selectedSpecialization => _selectedSpecialization;

  List<DoctorModel> get filteredDoctors {
    return _doctors.where((d) {
      final matchesSpec = _selectedSpecialization == 'All' ||
          d.specialization == _selectedSpecialization;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          d.fullName.toLowerCase().contains(q) ||
          d.specialization.toLowerCase().contains(q) ||
          d.doctorId.toLowerCase().contains(q);
      return matchesSpec && matchesQuery;
    }).toList();
  }

  DoctorModel? getById(String doctorId) {
    final matches = _doctors.where((d) => d.doctorId == doctorId);
    return matches.isNotEmpty ? matches.first : null;
  }

  List<DoctorScheduleModel> schedulesFor(String doctorId) =>
      _schedulesByDoctor[doctorId] ?? [];

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setSpecialization(String spec) {
    _selectedSpecialization = spec;
    notifyListeners();
  }

  Future<void> loadDoctors() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _doctors = await _service.fetchDoctors();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadReceptionists() async {
    try {
      _receptionists = await _service.fetchReceptionists();
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<List<DoctorScheduleModel>> loadSchedules(String doctorId) async {
    final list = await _service.fetchSchedulesForDoctor(doctorId);
    _schedulesByDoctor[doctorId] = list;
    notifyListeners();
    return list;
  }

  Future<bool> saveSchedule(DoctorScheduleModel schedule) async {
    try {
      await _service.saveSchedule(schedule);
      final list = List<DoctorScheduleModel>.of(
          _schedulesByDoctor[schedule.doctorId] ?? []);
      final idx = list.indexWhere((s) => s.scheduleId == schedule.scheduleId);
      if (idx != -1) {
        list[idx] = schedule;
      } else {
        list.add(schedule);
      }
      _schedulesByDoctor[schedule.doctorId] = list;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> addDoctor({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String specialization,
    required String qualification,
    required int experience,
    required double consultationFee,
  }) async {
    try {
      final doc = await _service.createDoctor(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        specialization: specialization,
        qualification: qualification,
        experience: experience,
        consultationFee: consultationFee,
      );
      _doctors.add(doc);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateDoctor(DoctorModel doctor) async {
    try {
      await _service.updateDoctor(doctor);
      final idx = _doctors.indexWhere((d) => d.doctorId == doctor.doctorId);
      if (idx != -1) _doctors[idx] = doctor;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleDoctorStatus(DoctorModel doctor, bool isActive) async {
    try {
      await _service.toggleDoctorStatus(doctor, isActive);
      final idx = _doctors.indexWhere((d) => d.doctorId == doctor.doctorId);
      if (idx != -1) {
        _doctors[idx] = doctor.copyWith(availability: isActive);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteDoctor(DoctorModel doctor) async {
    try {
      await _service.deleteDoctor(doctor);
      _doctors.removeWhere((d) => d.doctorId == doctor.doctorId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> addReceptionist({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final rec = await _service.createReceptionist(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );
      _receptionists.add(rec);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleReceptionistStatus(
      ReceptionistModel rec, bool isActive) async {
    try {
      final updated = rec.copyWith(isActive: isActive);
      await _service.updateReceptionist(updated);
      final idx = _receptionists
          .indexWhere((r) => r.receptionistId == rec.receptionistId);
      if (idx != -1) _receptionists[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
