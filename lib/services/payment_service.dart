import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../core/services/demo_store.dart';
import '../firebase_options.dart';
import '../models/payment_model.dart';

class PaymentService {
  final bool _useDemo = !DefaultFirebaseOptions.isConfigured;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<List<PaymentModel>> fetchPayments({String? patientId}) async {
    if (_useDemo) {
      var list = List<PaymentModel>.of(DemoStore.instance.payments);
      if (patientId != null) {
        list = list.where((p) => p.patientId == patientId).toList();
      }
      list.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
      return list;
    }

    Query<Map<String, dynamic>> query =
        _db.collection(ClinicCollections.payments);
    if (patientId != null) {
      query = query.where('patientId', isEqualTo: patientId);
    }
    final snapshot = await query.get();
    final list = snapshot.docs
        .map((d) => PaymentModel.fromMap(d.data(), d.id))
        .toList();
    list.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
    return list;
  }

  Future<PaymentModel> recordPayment(PaymentModel payment) async {
    if (_useDemo) {
      DemoStore.instance.payments.insert(0, payment);
      return payment;
    }
    await _db
        .collection(ClinicCollections.payments)
        .doc(payment.paymentId)
        .set(payment.toMap());
    return payment;
  }

  Future<void> updatePayment(PaymentModel payment) async {
    if (_useDemo) {
      final idx = DemoStore.instance.payments
          .indexWhere((p) => p.paymentId == payment.paymentId);
      if (idx != -1) DemoStore.instance.payments[idx] = payment;
      return;
    }
    await _db
        .collection(ClinicCollections.payments)
        .doc(payment.paymentId)
        .update(payment.toMap());
  }
}
