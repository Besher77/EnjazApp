import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_model.dart';

/// Cloud Firestore: `users/{userId}/achievements/{achievementId}`.
class AchievementRepository {
  AchievementRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _achievementsCol(String userId) {
    return _db.collection('users').doc(userId).collection('achievements');
  }

  /// All achievements for [userId], newest first (requires index on `date` if prompted).
  ///
  /// Uses persistence: serves from local cache when possible while syncing with server.
  Future<List<AchievementModel>> getAllForUser(String userId) async {
    final snap = await _achievementsCol(userId)
        .orderBy('date', descending: true)
        .get(const GetOptions(source: Source.serverAndCache));
    return snap.docs.map(AchievementModel.fromFirestore).toList();
  }

  Future<void> upsert(String userId, AchievementModel model) async {
    await _achievementsCol(userId)
        .doc(model.id)
        .set(model.toFirestore(), SetOptions(merge: true));
  }

  Future<void> delete(String userId, String achievementId) async {
    await _achievementsCol(userId).doc(achievementId).delete();
  }
}
