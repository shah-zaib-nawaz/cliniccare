import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../models/doctor_model.dart';
import '../../models/notification_model.dart';
import '../../models/patient_model.dart';
import '../../models/payment_model.dart';
import '../../models/prescription_model.dart';
import '../../models/visit_model.dart';
import '../utils/date_utils.dart';

class PdfService {
  static Future<Uint8List> buildPrescriptionPdf({
    required ClinicSettingsModel clinic,
    required PrescriptionModel prescription,
    required PatientModel patient,
    required DoctorModel doctor,
    VisitModel? visit,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Header
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#2563EB'),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        clinic.clinicName,
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        clinic.address,
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 10,
                        ),
                      ),
                      pw.Text(
                        '${clinic.phone} | ${clinic.email}',
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  pw.Text(
                    'Rx',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 32,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 18),

            // Doctor & Patient Info
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey300),
                      borderRadius: pw.BorderRadius.circular(6),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Patient Information',
                            style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold, fontSize: 11)),
                        pw.SizedBox(height: 4),
                        pw.Text('Name: ${patient.fullName}',
                            style: const pw.TextStyle(fontSize: 10)),
                        pw.Text('ID: ${patient.patientId}',
                            style: const pw.TextStyle(fontSize: 10)),
                        pw.Text(
                            'Age/Gender: ${AppDateUtils.calculateAge(patient.dateOfBirth)} yrs / ${patient.gender}',
                            style: const pw.TextStyle(fontSize: 10)),
                        pw.Text('Phone: ${patient.phone}',
                            style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 12),
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey300),
                      borderRadius: pw.BorderRadius.circular(6),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Prescribing Doctor',
                            style: pw.TextStyle(
                                fontWeight: pw.FontWeight.bold, fontSize: 11)),
                        pw.SizedBox(height: 4),
                        pw.Text(doctor.fullName,
                            style: const pw.TextStyle(fontSize: 10)),
                        pw.Text(doctor.specialization,
                            style: const pw.TextStyle(fontSize: 10)),
                        pw.Text(doctor.qualification,
                            style: const pw.TextStyle(fontSize: 10)),
                        pw.Text(
                            'Date: ${AppDateUtils.formatDate(prescription.createdAt)}',
                            style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 16),

            if (visit != null) ...[
              pw.Text(
                'Diagnosis: ${visit.diagnosis}',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
              ),
              pw.SizedBox(height: 12),
            ],

            pw.Text(
              'Prescribed Medicines',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13),
            ),
            pw.SizedBox(height: 8),

            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 10,
              ),
              headerDecoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#0D9488'),
              ),
              cellStyle: const pw.TextStyle(fontSize: 10),
              headers: ['Medicine', 'Dosage', 'Frequency', 'Duration'],
              data: prescription.medicines
                  .map((m) => [m.name, m.dosage, m.frequency, m.duration])
                  .toList(),
            ),
            pw.SizedBox(height: 16),

            if (prescription.instructions.isNotEmpty) ...[
              pw.Text('Instructions',
                  style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold, fontSize: 12)),
              pw.SizedBox(height: 4),
              pw.Text(prescription.instructions,
                  style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 12),
            ],

            if (visit?.followUpDate != null)
              pw.Text(
                'Follow-up Date: ${AppDateUtils.formatDate(visit!.followUpDate!)}',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 11,
                  color: PdfColor.fromHex('#2563EB'),
                ),
              ),

            pw.Spacer(),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Prescription ID: ${prescription.prescriptionId}',
                  style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.SizedBox(height: 24),
                    pw.Container(width: 150, height: 1, color: PdfColors.black),
                    pw.SizedBox(height: 4),
                    pw.Text(doctor.fullName,
                        style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return pdf.save();
  }

  static Future<Uint8List> buildPaymentReceiptPdf({
    required ClinicSettingsModel clinic,
    required PaymentModel payment,
    required PatientModel patient,
    required DoctorModel doctor,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              clinic.clinicName,
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex('#2563EB'),
              ),
            ),
            pw.Text(clinic.address, style: const pw.TextStyle(fontSize: 9)),
            pw.Text(clinic.phone, style: const pw.TextStyle(fontSize: 9)),
            pw.Divider(height: 20),
            pw.Center(
              child: pw.Text(
                'PAYMENT RECEIPT',
                style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.SizedBox(height: 14),
            _receiptRow('Receipt ID', payment.paymentId),
            _receiptRow('Date', AppDateUtils.formatDateTime(payment.paymentDate)),
            _receiptRow('Patient', '${patient.fullName} (${patient.patientId})'),
            _receiptRow('Doctor', doctor.fullName),
            _receiptRow('Appointment ID', payment.appointmentId),
            _receiptRow('Method', payment.paymentMethod),
            _receiptRow('Status', payment.paymentStatus),
            pw.Divider(height: 20),
            _receiptRow(
                'Consultation Fee', '\$${payment.amount.toStringAsFixed(2)}'),
            _receiptRow('Discount', '-\$${payment.discount.toStringAsFixed(2)}'),
            pw.SizedBox(height: 6),
            _receiptRow(
              'Total Paid',
              '\$${payment.totalAmount.toStringAsFixed(2)}',
              isBold: true,
            ),
            pw.Spacer(),
            pw.Center(
              child: pw.Text(
                'Thank you for choosing ${clinic.clinicName}',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
              ),
            ),
          ],
        ),
      ),
    );
    return pdf.save();
  }

  static pw.Widget _receiptRow(String label, String value,
      {bool isBold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              )),
          pw.Text(value,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              )),
        ],
      ),
    );
  }
}
