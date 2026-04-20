/// المرحلة الدراسية / المستوى.
enum AchievementLevel {
  elementary,
  middle,
  high,
  university,
  other;

  String get trKey => 'achievement_level_$name';

  static AchievementLevel fromStorage(String? raw) {
    if (raw == null) return AchievementLevel.other;
    for (final v in AchievementLevel.values) {
      if (v.name == raw) return v;
    }
    return AchievementLevel.other;
  }
}
