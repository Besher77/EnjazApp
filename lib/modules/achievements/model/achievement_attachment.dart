import 'dart:convert';
import 'dart:typed_data';

/// مرفق صورة — يُحفظ في Firestore عنوان التنزيل من Storage فقط (بدون مسار محلي).
class AchievementAttachment {
  const AchievementAttachment({
    required this.id,
    required this.fileName,
    this.localPath,
    this.downloadUrl,
    this.localPreviewBytes,
  });

  final String id;
  final String fileName;
  /// مسار مؤقت للرفع فقط — لا يُكتب في Firestore.
  final String? localPath;
  /// رابط Firebase Storage بعد الرفع.
  final String? downloadUrl;
  /// معاينة محلية (اختياري) — لا يُحفظ في Firestore.
  final Uint8List? localPreviewBytes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fileName': fileName,
        if (localPath != null) 'localPath': localPath,
        if (downloadUrl != null) 'downloadUrl': downloadUrl,
      };

  /// حقول آمنة لـ Firestore (بدون مسار الجهاز).
  Map<String, dynamic> toFirestoreMap() => {
        'id': id,
        'fileName': fileName,
        if (downloadUrl != null && downloadUrl!.isNotEmpty) 'downloadUrl': downloadUrl,
      };

  factory AchievementAttachment.fromJson(Map<String, dynamic> json) {
    return AchievementAttachment(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      localPath: json['localPath'] as String?,
      downloadUrl:
          json['downloadUrl'] as String? ?? json['imageUrl'] as String?,
    );
  }

  static List<AchievementAttachment> listFromJson(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) =>
            AchievementAttachment.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static String listToJson(List<AchievementAttachment> items) {
    return jsonEncode(items.map((e) => e.toJson()).toList());
  }
}
