import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../core/services/demo_store.dart';
import '../firebase_options.dart';
import '../models/notification_model.dart';

class NotificationService {
  final bool _useDemo = !DefaultFirebaseOptions.isConfigured;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<List<AppNotificationModel>> fetchNotifications(String userId) async {
    if (_useDemo) {
      return DemoStore.instance.notifications
          .where((n) => n.userId == userId || n.userId == 'all')
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    final snapshot = await _db
        .collection(ClinicCollections.notifications)
        .where('userId', whereIn: [userId, 'all']).get();
    final list = snapshot.docs
        .map((d) => AppNotificationModel.fromMap(d.data(), d.id))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> createNotification({
    required String userId,
    required String title,
    required String message,
  }) async {
    final id = 'NOTIF-${DateTime.now().millisecondsSinceEpoch}';
    final model = AppNotificationModel(
      notificationId: id,
      userId: userId,
      title: title,
      message: message,
      isRead: false,
      createdAt: DateTime.now(),
    );
    if (_useDemo) {
      DemoStore.instance.notifications.insert(0, model);
      return;
    }
    await _db
        .collection(ClinicCollections.notifications)
        .doc(id)
        .set(model.toMap());
  }

  Future<void> markAsRead(String notificationId) async {
    if (_useDemo) {
      final idx = DemoStore.instance.notifications
          .indexWhere((n) => n.notificationId == notificationId);
      if (idx != -1) {
        final old = DemoStore.instance.notifications[idx];
        DemoStore.instance.notifications[idx] = AppNotificationModel(
          notificationId: old.notificationId,
          userId: old.userId,
          title: old.title,
          message: old.message,
          isRead: true,
          createdAt: old.createdAt,
        );
      }
      return;
    }
    await _db
        .collection(ClinicCollections.notifications)
        .doc(notificationId)
        .update({'isRead': true});
  }

  Future<ClinicSettingsModel> fetchClinicSettings() async {
    if (_useDemo) {
      return DemoStore.instance.clinicSettings;
    }
    final doc = await _db
        .collection(ClinicCollections.clinicSettings)
        .doc('default')
        .get();
    if (!doc.exists || doc.data() == null) {
      return ClinicSettingsModel.defaults();
    }
    return ClinicSettingsModel.fromMap(doc.data()!);
  }

  Future<void> saveClinicSettings(ClinicSettingsModel settings) async {
    if (_useDemo) {
      DemoStore.instance.clinicSettings = settings;
      return;
    }
    await _db
        .collection(ClinicCollections.clinicSettings)
        .doc('default')
        .set(settings.toMap());
  }
}
