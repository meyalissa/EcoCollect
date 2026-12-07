import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/pickup_request_model.dart';
import '../../models/recycling_category_model.dart';
import '../../models/reward_model.dart';
import 'common.dart';

// ------------------------------------------------------------- StatusBadge
class StatusBadge extends StatelessWidget {
  final PickupStatus status;
  const StatusBadge(this.status, {super.key});

  static (Color bg, Color fg) colors(PickupStatus s) => switch (s) {
        PickupStatus.pending => (AppColors.softYellow, const Color(0xFF8A6A00)),
        PickupStatus.approved ||
        PickupStatus.assigned =>
          (AppColors.softInfo, AppColors.info),
        PickupStatus.collected ||
        PickupStatus.verified =>
          (AppColors.softGreen, AppColors.darkGreen),
        PickupStatus.completed => (AppColors.darkGreen, AppColors.white),
        PickupStatus.rejected => (AppColors.softDanger, AppColors.danger),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colors(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        status.label,
        style: AppText.caption.copyWith(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}

// --------------------------------------------------------------- PointsCard
/// Yellow reward-points hero card.
class PointsCard extends StatelessWidget {
  final int points;
  final String title;
  final Widget? footer;
  final VoidCallback? onTap;

  const PointsCard({
    super.key,
    required this.points,
    this.title = 'Total Reward Points',
    this.footer,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.warmYellow,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -30,
              child: _ring(140, 0.18),
            ),
            Positioned(
              right: 30,
              bottom: -50,
              child: _ring(110, 0.12),
            ),
            Positioned(
              right: 22,
              top: 22,
              child: Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppColors.forestBlack,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.stars_rounded,
                    color: AppColors.warmYellow, size: 28),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppText.label.copyWith(
                          color: AppColors.forestBlack.withValues(alpha: .7))),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(Fmt.points(points),
                          style: AppText.display.copyWith(fontSize: 40)),
                      const SizedBox(width: 6),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('pts', style: AppText.h3),
                      ),
                    ],
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    footer!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ring(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.white.withValues(alpha: alpha),
        ),
      );
}

// -------------------------------------------------- RecyclingCategoryCard
class RecyclingCategoryCard extends StatelessWidget {
  final RecyclingCategory category;
  final VoidCallback? onTap;

  const RecyclingCategoryCard({super.key, required this.category, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 92,
            width: double.infinity,
            decoration: BoxDecoration(
              color: category.tint,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -14,
                  bottom: -14,
                  child: Icon(category.icon,
                      size: 86,
                      color: AppColors.darkGreen.withValues(alpha: .08)),
                ),
                Center(
                  child: Icon(category.icon,
                      size: 40, color: AppColors.darkGreen),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(category.name, style: AppText.h3),
          const SizedBox(height: 2),
          Text(
            category.shortDescription,
            style: AppText.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Pill('+${category.pointsPerKg} pts/kg', icon: Icons.stars_rounded),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- RewardCard
class RewardCard extends StatelessWidget {
  final Reward reward;
  final int balance;
  final VoidCallback? onTap;
  final VoidCallback? onRedeem;

  const RewardCard({
    super.key,
    required this.reward,
    required this.balance,
    this.onTap,
    this.onRedeem,
  });

  @override
  Widget build(BuildContext context) {
    final affordable = balance >= reward.pointsRequired;
    final isVoucher = reward.type == RewardType.recyclingVoucher ||
        reward.type == RewardType.shoppingVoucher;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 96,
            width: double.infinity,
            decoration: BoxDecoration(
              color: isVoucher ? AppColors.softYellow : AppColors.softGreen,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(reward.icon, size: 42, color: AppColors.darkGreen),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            reward.name,
            style: AppText.label.copyWith(fontWeight: FontWeight.w600),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.stars_rounded,
                  size: 16, color: Color(0xFFE0B100)),
              const SizedBox(width: 4),
              Text('${Fmt.points(reward.pointsRequired)} pts',
                  style: AppText.caption.copyWith(
                    color: AppColors.forestBlack,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: FilledButton(
              onPressed: onRedeem,
              style: FilledButton.styleFrom(
                backgroundColor:
                    affordable ? AppColors.forestBlack : AppColors.lightBorder,
                foregroundColor:
                    affordable ? AppColors.warmYellow : AppColors.grey,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                ),
              ),
              child: Text(
                affordable
                    ? 'Redeem'
                    : 'Need ${Fmt.points(reward.pointsRequired - balance)}',
                style: AppText.label.copyWith(
                  color: affordable ? AppColors.warmYellow : AppColors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------- CollectionRequestCard
class CollectionRequestCard extends StatelessWidget {
  final PickupRequest request;
  final RecyclingCategory primaryCategory;
  final String categoryNames;
  final VoidCallback? onTap;

  /// Operator view shows the customer and slot instead of points.
  final bool operatorView;

  const CollectionRequestCard({
    super.key,
    required this.request,
    required this.primaryCategory,
    required this.categoryNames,
    this.onTap,
    this.operatorView = false,
  });

  @override
  Widget build(BuildContext context) {
    final r = request;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          r.photoPaths.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                      width: 56, height: 56, child: LocalImage(r.photoPaths.first)),
                )
              : CategoryThumb(category: primaryCategory, size: 56),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        operatorView ? r.memberName : categoryNames,
                        style: AppText.label
                            .copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusBadge(r.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  operatorView
                      ? '${r.id} · $categoryNames'
                      : '${r.id} · ${Fmt.kg(r.effectiveKg)}',
                  style: AppText.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 13, color: AppColors.grey),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        operatorView
                            ? '${Fmt.shortDate(r.scheduledDate)} · ${r.timeSlot.split('–').first.trim()}'
                            : Fmt.date(r.scheduledDate),
                        style: AppText.caption,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!operatorView && r.pointsEarned > 0) ...[
                      const Spacer(),
                      Text('+${r.pointsEarned} pts',
                          style: AppText.caption.copyWith(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                    if (operatorView) ...[
                      const Spacer(),
                      Text(Fmt.kg(r.effectiveKg),
                          style: AppText.caption.copyWith(
                            color: AppColors.forestBlack,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
