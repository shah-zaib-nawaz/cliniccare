import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../core/services/demo_store.dart';
import '../firebase_options.dart';
import '../models/visit_model.dart';

class VisitService {
  final bool _useDemo = !DefaultFirebaseOptions.isConfigured;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<List<VisitModel>> fetchVisits({
    String? patientId,
    String? doctorId,
  }) async {
    if (_useDemo) {
      var list = List<VisitModel>.of(DemoStore.instance.visits);
      if (patientId != null) {
        list = list.where((v) => v.patientId == patientId).toList();
      }
      if (doctorId != null) {
        list = list.where((v) => v.doctorId == doctorId).toList();
      }
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    }

    Query<Map<String, dynamic>> query = _db.collection(ClinicCollections.visits);
    if (patientId != null) {
      query = query.where('patientId', isEqualTo: patientId);
    } else if (doctorId != null) {
      query = query.where('doctorId', isEqualTo: doctorId);
    }
    final snapshot = await query.get();
    final list =
        snapshot.docs.map((d) => VisitModel.fromMap(d.data(), d.id)).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<VisitModel> addVisit(VisitModel visit) async {
    if (_useDemo) {
      DemoStore.instance.visits.insert(0, visit);
      return visit;
    }
    await _db
        .collection(ClinicCollections.visits)
        .doc(visit.visitId)
        .set(visit.toMap());
    return visit;
  }
}
