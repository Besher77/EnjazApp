import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enjaz_app/data/models/user_model.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/auth/data/firebase_auth_errors.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firestore collection for app user profiles (extends Firebase Auth users).
abstract final class FirestorePaths {
  static const String users = 'users';
  static const String classes = 'classes';
}

/// Auth + profile persistence via **Firebase Auth** and **Cloud Firestore**.
class AuthRepository {
  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Loads profile from `users/{uid}`. Returns `null` if missing or on error.
  Future<UserModel?> fetchUserProfile(String uid) async {
    try {
      final doc =
          await _firestore.collection(FirestorePaths.users).doc(uid).get();
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } on FirebaseException {
      return null;
    }
  }

  /// Registers Firebase Auth user and writes Firestore profile.
  /// The session stays signed in so the app can open the role home immediately.
  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
    required UserRole role,
    required String dateOfBirthIso,
    String? nationalId,
    String? classId,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    UserCredential? credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
      final uid = credential.user!.uid;
      final nid = nationalId == null || nationalId.trim().isEmpty
          ? null
          : nationalId.trim();
      final userData = <String, dynamic>{
        'email': normalizedEmail,
        'fullName': fullName.trim(),
        'role': role.name,
        'dateOfBirthIso': dateOfBirthIso,
        'nationalId': nid,
        'createdAt': FieldValue.serverTimestamp(),
      };
      if (classId != null && classId.isNotEmpty) {
        userData['classId'] = classId;
      }

      await _firestore.collection(FirestorePaths.users).doc(uid).set(userData);
      try {
        await credential.user!.sendEmailVerification();
      } catch (_) {
        // يمكن إعادة الإرسال من شاشة التحقق إذا فشل الإرسال الأول.
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return mapFirebaseAuthException(e);
    } on FirebaseException {
      await credential?.user?.delete();
      return 'auth_register_failed';
    } catch (_) {
      await credential?.user?.delete();
      return 'auth_register_failed';
    }
  }

  /// Signs in with email/password (profile loaded separately).
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return mapFirebaseAuthException(e);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  /// إعادة تحميل المستخدم من السيرفر (للتحقق من [User.emailVerified] بعد فتح الرابط).
  Future<String?> reloadCurrentUser() async {
    try {
      await _auth.currentUser?.reload();
    } on FirebaseAuthException catch (e) {
      return mapFirebaseAuthException(e);
    } catch (_) {
      return 'auth_network_error';
    }
    return null;
  }

  /// إرسال رسالة التحقق مرة أخرى (حدّ Firebase لعدد المحاولات).
  Future<String?> sendVerificationEmail() async {
    try {
      final u = _auth.currentUser;
      if (u == null) return 'auth_login_failed';
      if (u.emailVerified) return null;
      await u.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      return mapFirebaseAuthException(e);
    }
    return null;
  }

  /// يحدّث صف المستخدم (مشرف / اختيار معلم لاحق).
  Future<void> setUserClassId(String userId, String? classId) async {
    if (classId == null || classId.isEmpty) {
      await _firestore.collection(FirestorePaths.users).doc(userId).update({
        'classId': FieldValue.delete(),
      });
    } else {
      await _firestore.collection(FirestorePaths.users).doc(userId).update({
        'classId': classId,
      });
    }
  }
}
