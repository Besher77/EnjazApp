import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enjaz_app/data/models/user_role.dart';

/// Authenticated user snapshot (MVC **Model** layer).
class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.dateOfBirthIso,
    this.nationalId,
    this.classId,
  });

  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  /// ISO 8601 date string (yyyy-MM-dd).
  final String dateOfBirthIso;
  final String? nationalId;
  /// `classes/{classId}` — طالب أو معلم مرتبط بصف.
  final String? classId;

  /// Builds from a Firestore `users/{uid}` document.
  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw StateError('User document ${doc.id} has no data');
    }
    return UserModel(
      id: doc.id,
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: UserRole.fromString(data['role'] as String?) ?? UserRole.student,
      dateOfBirthIso: data['dateOfBirthIso'] as String? ?? '',
      nationalId: data['nationalId'] as String?,
      classId: data['classId'] as String?,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      role: UserRole.values.firstWhere((e) => e.name == json['role']),
      dateOfBirthIso: json['dateOfBirthIso'] as String,
      nationalId: json['nationalId'] as String?,
      classId: json['classId'] as String?,
    );
  }
  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'role': role.name,
        'dateOfBirthIso': dateOfBirthIso,
        'nationalId': nationalId,
        'classId': classId,
      };
}
