import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../firebase_options.dart';
import '../models/doctor_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/doctor_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final DoctorService _doctorService = DoctorService();

  UserModel? _currentUser;
  DoctorModel? _currentDoctorProfile;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  DoctorModel? get currentDoctorProfile => _currentDoctorProfile;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _currentUser != null;
  bool get isDemoMode => !DefaultFirebaseOptions.isConfigured;
  String? get error => _error;
  String? get role => _currentUser?.role;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await _authService.getCurrentUserProfile();
      if (_currentUser?.role == UserRoles.doctor) {
        _currentDoctorProfile =
            await _doctorService.fetchDoctorByUserId(_currentUser!.uid);
      }
      _error = null;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _currentUser = null;
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password,
      {bool rememberMe = true}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final user = await _authService.signIn(email, password);
      _currentUser = user;
      if (user.role == UserRoles.doctor) {
        _currentDoctorProfile =
            await _doctorService.fetchDoctorByUserId(user.uid);
      } else {
        _currentDoctorProfile = null;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('remember_login', rememberMe);
      if (rememberMe) {
        await prefs.setString('last_email', email.trim());
      } else {
        await prefs.remove('last_email');
      }
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> getSavedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('remember_login') ?? true) {
      return prefs.getString('last_email');
    }
    return null;
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    _currentDoctorProfile = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
