import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_opacity.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import 'brand_lockup.dart';

/// Top bar with a compact frosted language pill selector (`عربي v` / `EN v`)
/// plus the responsive frosted brand showcase over the agricultural backdrop.
class LoginBrandPanel extends StatelessWidget {
  const LoginBrandPanel({
    super.key,
    this.compact = false,
    this.isEnglish = false,
    this.onLanguageChanged,
  });

  /// Compact header mode for phone layouts.
  final bool compact;
  final bool isEnglish;
  final ValueChanged<bool>? onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Align(
              alignment: Alignment.topRight,
              child: LanguageSelectorPill(
                isEnglish: isEnglish,
                onLanguageChanged: onLanguageChanged,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double textScale = MediaQuery.textScalerOf(context)
                    .scale(1);
                final bool centerEmblem =
                    constraints.maxWidth < 310 || textScale > 1.35;
                // Align toward the physical top-left frosted dome on standard
                // phone widths so the dewy seedling on the right stays visible.
                return Align(
                  alignment: centerEmblem
                      ? Alignment.center
                      : Alignment.centerLeft,
                  child: Padding(
                    padding: centerEmblem
                        ? EdgeInsets.zero
                        : const EdgeInsets.only(left: AppSpacing.sm),
                    child: BrandLockup(compact: true, isEnglish: isEnglish),
                  ),
                );
              },
            ),
          ],
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: GlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                BrandLockup(
                  compact: false,
                  isEnglish: isEnglish,
                  showSubtitle: true,
                ),
                const SizedBox(height: AppSpacing.lg),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.mint.withValues(
                      alpha: AppOpacity.glassFillStrong,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: AppColors.primary.withValues(
                        alpha: AppOpacity.overlayStrong,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      isEnglish
                          ? 'Interactive Prototype Preview'
                          : 'نسخة تجريبية للعرض',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact frosted language selector pill (`عربي v` / `EN v`) matching the
/// top-right header control in the authentication design.
class LanguageSelectorPill extends StatelessWidget {
  const LanguageSelectorPill({
    super.key,
    required this.isEnglish,
    this.onLanguageChanged,
  });

  final bool isEnglish;
  final ValueChanged<bool>? onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<bool>(
      tooltip: isEnglish ? 'Switch language' : 'تغيير لغة واجهة الدخول',
      initialValue: isEnglish,
      onSelected: onLanguageChanged,
      offset: const Offset(0, AppSpacing.xxl),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<bool>>[
        const PopupMenuItem<bool>(
          value: false,
          child: Text('العربية (الافتراضية)'),
        ),
        const PopupMenuItem<bool>(
          value: true,
          child: Text('English (Login preview)'),
        ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        child: Center(
          widthFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.glassTintStrong,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.glassBorder),
              boxShadow: AppShadows.sm,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.language,
                    size: AppSizes.iconSm,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    isEnglish ? 'EN' : 'عربي',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: AppSizes.iconSm,
                    color: AppColors.primaryDark,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
