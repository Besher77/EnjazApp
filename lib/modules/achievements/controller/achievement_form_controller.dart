import 'dart:async';
import 'dart:typed_data';

import 'package:enjaz_app/data/models/user_role.dart';
import 'package:enjaz_app/modules/achievements/data/achievement_repository.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_attachment.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_level.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_model.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_route_args.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_type.dart';
import 'package:enjaz_app/modules/auth/controllers/auth_controller.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

/// Form state for add/edit achievement (MVC **Controller**).
class AchievementFormController extends GetxController {
  AchievementFormController({
    required this.ownerUserId,
    required this.canMutate,
    this.existing,
  });

  final String ownerUserId;
  final bool canMutate;
  final AchievementModel? existing;

  final AchievementRepository _repo = Get.find<AchievementRepository>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late final TextEditingController titleCtrl;
  late final TextEditingController descriptionCtrl;

  final Rx<AchievementType> selectedType = AchievementType.other.obs;
  final Rx<AchievementLevel> selectedLevel = AchievementLevel.other.obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final RxList<AchievementAttachment> attachments = <AchievementAttachment>[].obs;
  final RxBool saving = false.obs;
  /// 0.0 … 1.0 أثناء رفع الصور إلى Storage.
  final RxDouble uploadProgress = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    final auth = Get.find<AuthController>();
    if (auth.user.value?.role == UserRole.student &&
        auth.user.value?.id != ownerUserId) {
      Future<void>.delayed(Duration.zero, Get.back);
      return;
    }
    titleCtrl = TextEditingController(text: existing?.title ?? '');
    descriptionCtrl = TextEditingController(text: existing?.description ?? '');
    if (existing != null) {
      selectedType.value = existing!.type;
      selectedLevel.value = existing!.level;
      selectedDate.value = existing!.date;
      attachments.assignAll(existing!.attachments);
    }
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    descriptionCtrl.dispose();
    super.onClose();
  }

  String? validateTitle(String? v) {
    if (v == null || v.trim().isEmpty) return 'validation_required'.tr;
    return null;
  }

  Future<List<AchievementAttachment>> _uploadPendingImages(
    String achievementId,
  ) async {
    final pending = attachments
        .where(
          (a) =>
              (a.downloadUrl == null || a.downloadUrl!.isEmpty) &&
              (a.localPreviewBytes != null || a.localPath != null),
        )
        .toList();

    if (pending.isEmpty) {
      return attachments
          .map(
            (a) => AchievementAttachment(
              id: a.id,
              fileName: a.fileName,
              downloadUrl: a.downloadUrl,
            ),
          )
          .toList();
    }

    final n = pending.length;
    var done = 0;
    uploadProgress.value = 0;

    final urlById = <String, String>{};

    for (final a in pending) {
      final ref = FirebaseStorage.instance
          .ref()
          .child('users')
          .child(ownerUserId)
          .child('achievement_images')
          .child(achievementId)
          .child(a.id);

      Uint8List? bytes = a.localPreviewBytes;
      bytes ??= a.localPath != null
          ? await XFile(a.localPath!).readAsBytes()
          : null;
      if (bytes == null) continue;

      final task = ref.putData(
        bytes,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {'name': a.fileName},
        ),
      );

      late final StreamSubscription<TaskSnapshot> sub;
      sub = task.snapshotEvents.listen((snap) {
        final total = snap.totalBytes;
        if (total > 0) {
          final frac = snap.bytesTransferred / total;
          uploadProgress.value = (done + frac) / n;
        }
      });
      try {
        await task;
      } finally {
        await sub.cancel();
      }

      final url = await ref.getDownloadURL();
      urlById[a.id] = url;
      done++;
      uploadProgress.value = done / n;
    }

    uploadProgress.value = 0;

    return attachments.map((a) {
      final uploaded = urlById[a.id];
      if (uploaded != null) {
        return AchievementAttachment(
          id: a.id,
          fileName: a.fileName,
          downloadUrl: uploaded,
        );
      }
      if (a.downloadUrl != null && a.downloadUrl!.isNotEmpty) {
        return AchievementAttachment(
          id: a.id,
          fileName: a.fileName,
          downloadUrl: a.downloadUrl,
        );
      }
      return AchievementAttachment(id: a.id, fileName: a.fileName);
    }).toList();
  }

  Future<void> submit() async {
    if (!canMutate) return;
    if (formKey.currentState?.validate() != true) return;
    saving.value = true;
    uploadProgress.value = 0;
    try {
      final achievementId = existing?.id ??
          'a_${DateTime.now().microsecondsSinceEpoch}_$ownerUserId';

      final resolved = await _uploadPendingImages(achievementId);

      final model = AchievementModel(
        id: achievementId,
        userId: ownerUserId,
        title: titleCtrl.text.trim(),
        description: descriptionCtrl.text.trim(),
        type: selectedType.value,
        level: selectedLevel.value,
        date: selectedDate.value,
        attachments: resolved,
      );
      await _repo.upsert(ownerUserId, model);
      Get.back(result: true);
    } catch (e) {
      Get.snackbar('achievement_add_title'.tr, 'auth_error_generic'.tr);
    } finally {
      saving.value = false;
      uploadProgress.value = 0;
    }
  }

  void removeAttachment(String id) {
    attachments.removeWhere((e) => e.id == id);
  }

  /// اختيار صور فقط (معرض) — حتى [maxImages] صور.
  Future<void> pickImages() async {
    if (!canMutate) return;
    const maxBytes = 10 * 1024 * 1024;

    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 85);
    if (files.isEmpty) return;

    for (final f in files) {
      final bytes = await f.readAsBytes();
      if (bytes.length > maxBytes) {
        Get.snackbar(
          'achievement_upload_title'.tr,
          'achievement_image_too_large'.tr,
        );
        continue;
      }
      attachments.add(
        AchievementAttachment(
          id: 'img_${DateTime.now().microsecondsSinceEpoch}_${bytes.length}',
          fileName: f.name,
          localPath: f.path,
          localPreviewBytes: bytes,
        ),
      );
    }
  }

  static AchievementFormController fromArgs(AchievementFormArgs args) {
    return AchievementFormController(
      ownerUserId: args.ownerUserId,
      canMutate: args.canMutate,
      existing: args.existing,
    );
  }
}
