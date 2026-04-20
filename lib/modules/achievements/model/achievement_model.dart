import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_attachment.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_level.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_type.dart';

/// MVC **Model**: student achievement (إنجاز) — Firestore + JSON.
class AchievementModel {
  const AchievementModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.type,
    required this.level,
    required this.date,
    required this.attachments,
  });

  final String id;
  final String userId;
  final String title;
  final String description;
  final AchievementType type;
  final AchievementLevel level;
  final DateTime date;
  final List<AchievementAttachment> attachments;

  AchievementModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    AchievementType? type,
    AchievementLevel? level,
    DateTime? date,
    List<AchievementAttachment>? attachments,
  }) {
    return AchievementModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      level: level ?? this.level,
      date: date ?? this.date,
      attachments: attachments ?? this.attachments,
    );
  }

  /// Firestore document fields (used with [DocumentReference.set]).
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'type': type.name,
      'level': level.name,
      'date': Timestamp.fromDate(date),
      'attachments': attachments.map((e) => e.toFirestoreMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory AchievementModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? {};
    final parentUserId = doc.reference.parent.parent?.id;

    DateTime parsedDate;
    final rawDate = d['date'];
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else {
      parsedDate =
          DateTime.tryParse(rawDate as String? ?? '') ?? DateTime.now();
    }

    List<AchievementAttachment> atts = [];
    final rawAtt = d['attachments'];
    if (rawAtt is List) {
      for (final e in rawAtt) {
        if (e is Map<String, dynamic>) {
          atts.add(AchievementAttachment.fromJson(e));
        } else if (e is Map) {
          atts.add(
            AchievementAttachment.fromJson(Map<String, dynamic>.from(e)),
          );
        }
      }
    } else if (d['attachmentsJson'] is String) {
      atts = AchievementAttachment.listFromJson(d['attachmentsJson'] as String?);
    }

    return AchievementModel(
      id: doc.id,
      userId: (d['userId'] as String?) ?? parentUserId ?? '',
      title: d['title'] as String? ?? '',
      description: d['description'] as String? ?? '',
      type: AchievementType.fromStorage(d['type'] as String?),
      level: AchievementLevel.fromStorage(d['level'] as String?),
      date: parsedDate,
      attachments: atts,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'description': description,
        'type': type.name,
        'level': level.name,
        'date': date.toIso8601String(),
        'attachmentsJson': AchievementAttachment.listToJson(attachments),
      };

  factory AchievementModel.fromJson(Map<String, dynamic> json) {
    return AchievementModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      type: AchievementType.fromStorage(json['type'] as String?),
      level: AchievementLevel.fromStorage(json['level'] as String?),
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      attachments: AchievementAttachment.listFromJson(
        json['attachmentsJson'] as String?,
      ),
    );
  }
}
