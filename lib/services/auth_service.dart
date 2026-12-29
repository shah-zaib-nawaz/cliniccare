import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../core/constants/app_constants.dart';
import '../core/services/demo_store.dart';
import '../firebase_options.dart';
import '../models/user_model.dart';

class AuthService {
  final bool _useDemo = !DefaultFirebaseOptions.isConfigured;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<UserModel?> getCurrentUserProfile() async {
    if (_useDemo) {
      return DemoStore.instance.currentUser;
    }
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    final doc =
        await _db.collection(ClinicCollections.users).doc(firebaseUser.uid).get();
    if (!doc.exists || doc.data() == null) return null;
    final user = UserModel.fromMap(doc.data()!, doc.id);
    if (!user.isActive) {
      await _auth.signOut();
      throw Exception('Your account has been deactivated. Contact Admin.');
    }
    return user;
  }

  Future<UserModel> signIn(String email, String password) async {
    if (_useDemo) {
      final match = DemoStore.instance.users.where(
        (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
      );
      if (match.isEmpty) {
        throw Exception('No demo account found for $email.');
      }
      final user = match.first;
      if (!user.isActive) {
        throw Exception('Account is deactivated.');
      }
      if (password.length < 6) {
        throw Exception('Invalid password.');
      }
      DemoStore.instance.currentUser = user;
      return user;
    }

    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user?.uid;
    if (uid == null) throw Exception('Authentication failed.');

    final doc = await _db.collection(ClinicCollections.users).doc(uid).get();
    if (!doc.exists || doc.data() == null) {
      await _auth.signOut();
      throw Exception('User profile not found in Firestore.');
    }
    final user = UserModel.fromMap(doc.data()!, doc.id);
    if (!user.isActive) {
      await _auth.signOut();
      throw Exception('This account is deactivated. Please contact Admin.');
    }
    return user;
  }

  Future<void> signOut() async {
    if (_useDemo) {
      DemoStore.instance.currentUser = null;
      return;
    }
    await _auth.signOut();
  }

  /// Creates a staff user (Doctor or Receptionist) without signing out the Admin.
  /// Uses a secondary FirebaseApp instance when connected to Firebase.
  Future<UserModel> createStaffAccount({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    if (role != UserRoles.doctor && role != UserRoles.receptionist) {
      throw Exception('Only Doctor or Receptionist accounts can be created here.');
    }

    if (_useDemo) {
      final uid = 'demo-${role}-${DateTime.now().millisecondsSinceEpoch}';
      final user = UserModel(
        uid: uid,
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: role,
        isActive: true,
        createdAt: DateTime.now(),
      );
      DemoStore.instance.users.add(user);
      return user;
    }

    FirebaseApp? secondaryApp;
    try {
      secondaryApp = await Firebase.initializeApp(
        name: 'StaffCreation_${DateTime.now().millisecondsSinceEpoch}',
        options: Firebase.app().options,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      final user = UserModel(
        uid: uid,
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: role,
        isActive: true,
        createdAt: DateTime.now(),
      );
      await _db.collection(ClinicCollections.users).doc(uid).set(user.toMap());
      await secondaryAuth.signOut();
      return user;
    } finally {
      await secondaryApp?.delete();
    }
  }

  Future<void> setUserActiveStatus(String uid, bool isActive) async {
    if (_useDemo) {
      final idx = DemoStore.instance.users.indexWhere((u) => u.uid == uid);
      if (idx != -1) {
        DemoStore.instance.users[idx] =
            DemoStore.instance.users[idx].copyWith(isActive: isActive);
      }
      return;
    }
    await _db.collection(ClinicCollections.users).doc(uid).update({
      'isActive': isActive,
    });
  }
}
