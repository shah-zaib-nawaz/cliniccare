import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/clinic_provider.dart';
import '../providers/doctor_provider.dart';
import '../providers/patient_provider.dart';
import 'routes.dart';
import 'theme.dart';

class ClinicCareApp extends StatefulWidget {
  const ClinicCareApp({super.key});

  @override
  State<ClinicCareApp> createState() => _ClinicCareAppState();
}

class _ClinicCareAppState extends State<ClinicCareApp> {
  late final AuthProvider _authProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider()..initialize();
    _router = AppRoutes.createRouter(_authProvider);
  }

  @override
  void dispose() {
    _router.dispose();
    _authProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
        ChangeNotifierProvider(create: (_) => DoctorProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentProvider()),
        ChangeNotifierProvider(create: (_) => ClinicProvider()),
      ],
      child: MaterialApp.router(
        title: 'ClinicCare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _router,
      ),
    );
  }
}
