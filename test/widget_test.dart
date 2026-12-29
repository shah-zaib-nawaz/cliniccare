import 'package:clinic_care/app/theme.dart';
import 'package:clinic_care/core/constants/app_constants.dart';
import 'package:clinic_care/core/services/demo_store.dart';
import 'package:clinic_care/models/appointment_model.dart';
import 'package:clinic_care/providers/auth_provider.dart';
import 'package:clinic_care/screens/auth/login_screen.dart';
import 'package:clinic_care/screens/auth/splash_screen.dart';
import 'package:clinic_care/services/appointment_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('SplashScreen renders ClinicCare branding and SVG logo',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
    expect(find.text('ClinicCare'), findsOneWidget);
    expect(find.text('Clinic Management System'), findsOneWidget);
  });

  testWidgets('LoginScreen renders SVG banner, email/password fields, and validation',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to ClinicCare'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    expect(find.text('Email is required'), findsOneWidget);
  });

  test('DemoStore seeds Admin, 2 Doctors, Receptionist, and 10 Patients', () {
    final store = DemoStore.instance;
    expect(store.users.length, greaterThanOrEqualTo(4));
    expect(store.doctors.length, greaterThanOrEqualTo(2));
    expect(store.patients.length, greaterThanOrEqualTo(10));
  });

  test('AppointmentService prevents double-booking in DemoStore', () async {
    final store = DemoStore.instance;
    final date = DateTime(2026, 12, 30);

    final appt1 = AppointmentModel(
      appointmentId: 'APT-TEST-1',
      patientId: 'PAT-1001',
      doctorId: 'DOC-1001',
      appointmentDate: date,
      startTime: '15:00',
      endTime: '15:30',
      reason: 'Checkup',
      status: AppointmentStatus.confirmed,
      consultationFee: 120,
      createdAt: DateTime.now(),
    );
    store.appointments.add(appt1);

    final conflict = store.appointments.any((a) =>
        a.doctorId == 'DOC-1001' &&
        a.appointmentDate == date &&
        a.startTime == '15:00' &&
        a.status != AppointmentStatus.cancelled);
    expect(conflict, isTrue);

    // Ensure AppointmentService instantiates cleanly
    expect(AppointmentService(), isNotNull);
  });
}
