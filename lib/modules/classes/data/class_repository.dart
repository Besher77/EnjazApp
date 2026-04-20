import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enjaz_app/modules/auth/data/auth_repository.dart';
import 'package:enjaz_app/modules/classes/model/class_room_model.dart';

/// CRUD للصفوف — مجموعة `classes`.
class ClassRepository {
  ClassRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.classes);

  Future<List<ClassRoomModel>> fetchAll() async {
    final snap = await _col.orderBy('name').get();
    return snap.docs.map(ClassRoomModel.fromFirestore).toList();
  }

  Future<ClassRoomModel?> fetchById(String classId) async {
    final doc = await _col.doc(classId).get();
    if (!doc.exists) return null;
    return ClassRoomModel.fromFirestore(doc);
  }

  Future<String> create({required String name, String? description}) async {
    final doc = _col.doc();
    await doc.set({
      'name': name.trim(),
      'description': description?.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> update(ClassRoomModel model) async {
    await _col.doc(model.id).set({
      'name': model.name.trim(),
      'description': model.description?.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> delete(String classId) async {
    await _col.doc(classId).delete();
  }
}
