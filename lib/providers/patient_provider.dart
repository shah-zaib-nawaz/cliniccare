import 'package:flutter/material.dart';
import '../models/patient_model.dart';
import '../services/patient_service.dart';

class PatientProvider extends ChangeNotifier {
  final PatientService _service = PatientService();

  List<PatientModel> _patients = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';

  List<PatientModel> get patients => _patients;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;

  List<PatientModel> get filteredPatients {
    if (_searchQuery.trim().isEmpty) return _patients;
    final q = _searchQuery.trim().toLowerCase();
    return _patients.where((p) {
      return p.fullName.toLowerCase().contains(q) ||
          p.phone.toLowerCase().contains(q) ||
          p.patientId.toLowerCase().contains(q);
    }).toList();
  }

  PatientModel? getById(String patientId) {
    final matches = _patients.where((p) => p.patientId == patientId);
    return matches.isNotEmpty ? matches.first : null;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadPatients() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _patients = await _service.fetchPatients();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> generatePatientId() => _service.generatePatientId();

  Future<bool> addPatient(PatientModel patient) async {
    try {
      final created = await _service.addPatient(patient);
      _patients.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePatient(PatientModel patient) async {
    try {
      await _service.updatePatient(patient);
      final idx =
          _patients.indexWhere((p) => p.patientId == patient.patientId);
      if (idx != -1) _patients[idx] = patient;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePatient(String patientId) async {
    try {
      await _service.deletePatient(patientId);
      _patients.removeWhere((p) => p.patientId == patientId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
