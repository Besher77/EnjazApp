import 'package:cloud_firestore/cloud_firestore.dart';

/// صف دراسي / قاعة — `classes/{classId}` في Firestore.
class ClassRoomModel {
  const ClassRoomModel({
    required this.id,
    required this.name,
    this.description,
  });

  final String id;
  final String name;
  final String? description;

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'description': description,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory ClassRoomModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? {};
    return ClassRoomModel(
      id: doc.id,
      name: d['name'] as String? ?? '',
      description: d['description'] as String?,
    );
  }
}
