import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/modules/achievements/controller/achievement_form_controller.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_level.dart';
import 'package:enjaz_app/modules/achievements/model/achievement_type.dart';
import 'package:enjaz_app/widgets/achievements/achievement_image_gallery.dart';
import 'package:enjaz_app/widgets/achievements/achievement_image_thumb.dart';
import 'package:enjaz_app/widgets/buttons/primary_button.dart';
import 'package:enjaz_app/widgets/form/custom_dropdown.dart';
import 'package:enjaz_app/widgets/form/custom_text_field.dart';
import 'package:enjaz_app/widgets/form/date_picker_field.dart';
import 'package:enjaz_app/widgets/form/file_upload_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Add / edit achievement — واجهة حديثة مع حقول منظمة.
class AchievementEditorView extends GetView<AchievementFormController> {
  const AchievementEditorView({super.key});

  @override
  Widget build(BuildContext context) {
    final isEdit = controller.existing != null;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? 'achievement_edit_title'.tr : 'achievement_add_title'.tr,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () {
              final p = controller.uploadProgress.value;
              if (p <= 0) return const SizedBox.shrink();
              return LinearProgressIndicator(
                value: p >= 1 ? null : p,
                minHeight: 3,
                backgroundColor: scheme.surfaceContainerHighest,
              );
            },
          ),
          Expanded(
            child: Form(
              key: controller.formKey,
              child: ListView(
                padding: AppSpacing.pagePadding(context),
                children: [
            CustomTextField(
              controller: controller.titleCtrl,
              label: 'achievement_field_title'.tr,
              validator: controller.validateTitle,
              prefixIcon: Icons.title,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.sm),
            CustomTextField(
              controller: controller.descriptionCtrl,
              label: 'achievement_field_description'.tr,
              hint: 'achievement_field_description_hint'.tr,
              maxLines: 5,
              prefixIcon: Icons.notes_outlined,
            ),
            const SizedBox(height: AppSpacing.sm),
            Obx(
              () => CustomDropdown<AchievementType>(
                label: 'achievement_field_type'.tr,
                value: controller.selectedType.value,
                prefixIcon: Icons.category_outlined,
                items: AchievementType.values
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e.trKey.tr),
                      ),
                    )
                    .toList(),
                onChanged: controller.canMutate
                    ? (v) {
                        if (v != null) controller.selectedType.value = v;
                      }
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Obx(
              () => CustomDropdown<AchievementLevel>(
                label: 'achievement_field_level'.tr,
                value: controller.selectedLevel.value,
                prefixIcon: Icons.school_outlined,
                items: AchievementLevel.values
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e.trKey.tr),
                      ),
                    )
                    .toList(),
                onChanged: controller.canMutate
                    ? (v) {
                        if (v != null) controller.selectedLevel.value = v;
                      }
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Obx(
              () => DatePickerField(
                label: 'achievement_field_date'.tr,
                selectedDate: controller.selectedDate.value,
                onDate: (d) => controller.selectedDate.value = d,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FileUploadCard(
              title: 'achievement_upload_title'.tr,
              subtitle: 'achievement_upload_subtitle'.tr,
              icon: Icons.add_photo_alternate_outlined,
              onPick:
                  controller.canMutate ? () => controller.pickImages() : () {},
            ),
            const SizedBox(height: AppSpacing.sm),
            Obx(() {
              final list = controller.attachments.toList();
              if (list.isEmpty) return const SizedBox.shrink();
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: list.asMap().entries.map((e) {
                  final i = e.key;
                  final a = e.value;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AchievementImageThumb(
                        attachment: a,
                        size: 92,
                        onTap: () => showAchievementImageGallery(
                          context,
                          attachments: list,
                          initialIndex: i,
                        ),
                      ),
                      if (controller.canMutate)
                        Positioned(
                          top: -4,
                          right: -4,
                          child: Material(
                            color: scheme.error,
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () => controller.removeAttachment(a.id),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                  color: scheme.onError,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                }).toList(),
              );
            }),
            const SizedBox(height: AppSpacing.xl),
            Obx(() {
              final busy = controller.saving.value;
              return PrimaryButton(
                label: 'common_save'.tr,
                loading: busy,
                onPressed: controller.canMutate ? () => controller.submit() : null,
                icon: Icons.check_rounded,
              );
            }),
            SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
