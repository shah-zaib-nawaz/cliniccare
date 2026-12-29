import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

Future<void> main() async {
  final pdf = pw.Document();

  final blue = PdfColor.fromHex('#2563EB');
  final teal = PdfColor.fromHex('#0D9488');
  final navy = PdfColor.fromHex('#0F172A');
  final slate = PdfColor.fromHex('#64748B');
  final bgLight = PdfColor.fromHex('#F8FAFC');

  pw.Widget sectionTitle(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: 15,
            fontWeight: pw.FontWeight.bold,
            color: blue,
          ),
        ),
      );

  pw.Widget bullet(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(left: 10, bottom: 4),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('• ',
                style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold, color: teal)),
            pw.Expanded(
              child: pw.Text(text,
                  style: pw.TextStyle(fontSize: 10.5, color: navy)),
            ),
          ],
        ),
      );

  // Page 1: Cover, Overview & Roles
  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(24),
            decoration: pw.BoxDecoration(
              color: blue,
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'ClinicCare',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  'Clinic Management System — Android Mobile Application (APK & Source)',
                  style: const pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 12.5,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'BS Computer Science Project Presentation & Working APK Guide',
                  style: pw.TextStyle(
                    color: PdfColor.fromHex('#DBEAFE'),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          sectionTitle('1. Project Overview'),
          pw.Text(
            'ClinicCare is a role-based Android mobile application built with Flutter and Firebase (project: cliniccare-f73a2) to digitize daily outpatient clinic operations: patient registration, doctor schedules, conflict-free appointment booking, medical visit diagnoses, printable PDF prescriptions, and payment tracking.',
            style: pw.TextStyle(fontSize: 10.5, color: navy, lineSpacing: 3),
          ),
          sectionTitle('2. Technology Stack'),
          bullet('Frontend: Flutter 3.50 (Dart 3.14), Material Design 3, SVG Vector Assets (flutter_svg), Google Fonts, fl_chart'),
          bullet('State Management & Routing: Provider + GoRouter (with strict role-based route guards)'),
          bullet('Backend: Firebase Authentication, Cloud Firestore (cliniccare-f73a2), Firebase Storage'),
          bullet('PDF & Printing: pdf & printing packages for Rx prescriptions and payment receipts'),
          sectionTitle('3. User Roles & Dashboards'),
          pw.SizedBox(height: 4),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 10),
            headerDecoration: pw.BoxDecoration(color: teal),
            cellStyle: pw.TextStyle(fontSize: 9.5, color: navy),
            headers: ['Role', 'Bottom Navigation', 'Core Responsibilities'],
            data: [
              [
                'Admin',
                'Dashboard, Doctors, Patients, Appointments, More',
                'Manage doctors & receptionists, view live KPIs & charts, clinic settings, reports',
              ],
              [
                'Doctor',
                'Dashboard, Appointments, Patients, Prescriptions, Profile',
                'View daily/weekly schedule, record visits & diagnoses, issue PDF prescriptions',
              ],
              [
                'Receptionist',
                'Dashboard, Patients, Appointments, Payments, Profile',
                'Register/edit patients, book appointments, check-in patients, collect payments',
              ],
            ],
          ),
          pw.Spacer(),
          pw.Text(
            'Prepared for Project Presentation • ClinicCare v1.0.0 • Package: com.cliniccare.app',
            style: pw.TextStyle(fontSize: 9, color: slate),
          ),
        ],
      ),
    ),
  );

  // Page 2: APK Installation, Login Credentials & Presentation Script
  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          sectionTitle('4. How to Install & Run the APK on Android'),
          bullet('Step 1: Copy ClinicCare_Final.apk (or app-release.apk) onto your Android phone.'),
          bullet('Step 2: Tap the APK file and allow "Install from Unknown Sources" if prompted.'),
          bullet('Step 3: Ensure Email/Password Sign-In is enabled in Firebase Console (cliniccare-f73a2) and demo users are seeded via scripts/seed_demo.js.'),
          sectionTitle('5. Staff Login Credentials (After Seeding Firebase)'),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 10),
            headerDecoration: pw.BoxDecoration(color: blue),
            cellStyle: pw.TextStyle(fontSize: 9.5, color: navy),
            headers: ['Role', 'Email', 'Default Password'],
            data: [
              ['Admin', 'admin@cliniccare.local', 'ClinicCare#2026'],
              ['Doctor 1 (Cardiologist)', 'doctor1@cliniccare.local', 'ClinicCare#2026'],
              ['Doctor 2 (General Physician)', 'doctor2@cliniccare.local', 'ClinicCare#2026'],
              ['Receptionist', 'reception@cliniccare.local', 'ClinicCare#2026'],
            ],
          ),
          sectionTitle('6. Live Presentation Walkthrough (For Sir)'),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: bgLight,
              border: pw.Border.all(color: PdfColor.fromHex('#CBD5E1')),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                bullet('1. Sign in as Admin -> Show live KPIs, Weekly Appointments chart, Doctors list, Weekly Schedule editor, and Reports.'),
                bullet('2. Sign out (More -> My Profile) and sign in as Receptionist -> Register a Patient, Book an Appointment (atomic conflict prevention), Check-In, and Record Payment + Receipt PDF.'),
                bullet('3. Sign out and sign in as Doctor -> Open My Schedule, Record a Medical Visit + Diagnosis, and Generate/Share a Prescription PDF.'),
                bullet('4. Highlight Security: firestore.rules blocks Receptionists from clinical visits/prescriptions and blocks Doctors from billing/payments at the database level.'),
              ],
            ),
          ),
          sectionTitle('7. Core Engineering Highlights'),
          bullet('Atomic Double-Booking Prevention: AppointmentService uses Cloud Firestore runTransaction() with appointmentSlotLocks documents.'),
          bullet('Staff Provisioning Without Logout: AuthService uses a secondary FirebaseApp so Admin stays logged in when creating Doctor/Receptionist accounts.'),
          pw.Spacer(),
          pw.Text(
            'ClinicCare – BS Computer Science Final Project Guide',
            style: pw.TextStyle(fontSize: 9, color: slate),
          ),
        ],
      ),
    ),
  );

  final outFile = File('ClinicCare_Presentation_Guide.pdf');
  await outFile.writeAsBytes(await pdf.save());
  stdout.writeln('Generated ${outFile.path}');
}
