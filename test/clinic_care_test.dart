import 'package:clinic_care/core/utils/date_utils.dart';
import 'package:clinic_care/core/utils/validators.dart';
import 'package:clinic_care/models/payment_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppDateUtils.generateSlots', () {
    test('generates 30-minute slots and skips break window', () {
      final slots = AppDateUtils.generateSlots(
        startTime: '09:00',
        endTime: '12:00',
        breakStart: '10:00',
        breakEnd: '11:00',
        slotDurationMinutes: 30,
      );
      expect(slots, ['09:00', '09:30', '11:00', '11:30']);
    });

    test('formats 24h time to 12h AM/PM', () {
      expect(AppDateUtils.format12Hour('09:30'), '09:30 AM');
      expect(AppDateUtils.format12Hour('14:00'), '02:00 PM');
    });
  });

  group('AppValidators', () {
    test('validates email and phone correctly', () {
      expect(AppValidators.email('bad-email'), isNotNull);
      expect(AppValidators.email('doctor@cliniccare.com'), isNull);
      expect(AppValidators.phone('123'), isNotNull);
      expect(AppValidators.phone('+1 555-0101'), isNull);
    });
  });

  group('PaymentModel', () {
    test('computes totalAmount after discount without going negative', () {
      final p1 = PaymentModel(
        paymentId: 'PAY-1',
        patientId: 'PAT-1',
        appointmentId: 'APT-1',
        doctorId: 'DOC-1',
        amount: 120,
        discount: 20,
        paymentMethod: 'Cash',
        paymentStatus: 'Paid',
        paymentDate: DateTime(2026, 1, 1),
      );
      expect(p1.totalAmount, 100);

      final p2 = p1.copyWith(discount: 200);
      expect(p2.totalAmount, 0);
    });
  });
}
