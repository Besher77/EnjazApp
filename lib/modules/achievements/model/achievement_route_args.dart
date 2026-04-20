import 'package:enjaz_app/modules/achievements/model/achievement_model.dart';

/// Arguments for achievements list / stats (GetX `Get.arguments`).
class AchievementScreenArgs {
  const AchievementScreenArgs({
    required this.ownerUserId,
    required this.canMutate,
    this.studentDisplayName,
  });

  final String ownerUserId;
  final bool canMutate;
  final String? studentDisplayName;
}

/// Arguments for add/edit achievement form.
class AchievementFormArgs {
  const AchievementFormArgs({
    required this.ownerUserId,
    required this.canMutate,
    this.existing,
  });

  final String ownerUserId;
  final bool canMutate;
  final AchievementModel? existing;
}

/// Arguments for statistics screen.
class AchievementStatsArgs {
  const AchievementStatsArgs({required this.ownerUserId});

  final String ownerUserId;
}
