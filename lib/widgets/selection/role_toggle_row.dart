import 'package:enjaz_app/core/constants/app_spacing.dart';
import 'package:enjaz_app/data/models/user_role.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Segmented role picker (Student / Teacher / Admin).
class RoleToggleRow extends StatelessWidget {
  const RoleToggleRow({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final UserRole? value;
  final ValueChanged<UserRole> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget chip(UserRole role, IconData icon) {
      final selected = value == role;
      final scheme = Theme.of(context).colorScheme;
      return Expanded(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: Material(
            color: selected
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onChanged(role),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.sm,
                  horizontal: AppSpacing.xs,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _label(role),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: selected
                                ? scheme.onPrimaryContainer
                                : scheme.onSurface,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        chip(UserRole.student, Icons.school_outlined),
        const SizedBox(width: AppSpacing.xs),
        chip(UserRole.teacher, Icons.co_present_outlined),
        const SizedBox(width: AppSpacing.xs),
        chip(UserRole.admin, Icons.admin_panel_settings_outlined),
      ],
    );
  }

  String _label(UserRole r) {
    switch (r) {
      case UserRole.student:
        return 'role_student'.tr;
      case UserRole.teacher:
        return 'role_teacher'.tr;
      case UserRole.admin:
        return 'role_admin'.tr;
    }
  }
}
