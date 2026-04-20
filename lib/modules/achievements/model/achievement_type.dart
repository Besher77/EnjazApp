/// نوع الإنجاز — values persist in local JSON / future API.
enum AchievementType {
  certificate,
  course,
  project,
  competition,
  volunteer,
  other;

  /// GetX translation key (e.g. `achievement_type_certificate`.tr).
  String get trKey => 'achievement_type_$name';

  static AchievementType fromStorage(String? raw) {
    if (raw == null) return AchievementType.other;
    for (final v in AchievementType.values) {
      if (v.name == raw) return v;
    }
    return AchievementType.other;
  }
}
