import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../providers/collection_controller.dart';
import '../../shared/widgets/widgets.dart';

/// Recycling material details (Screen 7).
class CategoryDetailScreen extends StatelessWidget {
  final String categoryId;
  const CategoryDetailScreen({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CollectionController>();
    final cat = c.category(categoryId);
    final centres = c.centres
        .where((x) => x.acceptedCategoryIds.contains(cat.id))
        .take(2)
        .toList();

    return Scaffold(
      appBar: ecoAppBar(context, cat.name),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
        children: [
          // Hero
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: cat.tint,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -30,
                  bottom: -30,
                  child: Icon(cat.icon,
                      size: 180,
                      color: AppColors.darkGreen.withValues(alpha: .07)),
                ),
                Center(
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(cat.icon, size: 52, color: AppColors.darkGreen),
                  ),
                ),
                Positioned(
                  left: 16,
                  top: 16,
                  child: Pill('+${cat.pointsPerKg} pts per kg',
                      background: AppColors.warmYellow,
                      icon: Icons.stars_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(cat.name, style: AppText.h1),
          const SizedBox(height: AppSpacing.sm),
          Text(cat.description, style: AppText.bodyMuted),
          const SizedBox(height: AppSpacing.xl),

          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.stars_rounded,
                  value: '${cat.pointsPerKg}',
                  label: 'Points per kg',
                  tint: AppColors.softYellow,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatTile(
                  icon: Icons.cloud_outlined,
                  value: '${cat.co2PerKg} kg',
                  label: 'CO₂ saved/kg',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatTile(
                  icon: Icons.calculate_outlined,
                  value: '${cat.pointsPerKg * 5}',
                  label: 'Pts for 5 kg',
                  tint: AppColors.softYellow,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          _ListCard(
            title: 'Accepted items',
            icon: Icons.check_circle_rounded,
            iconColor: AppColors.darkGreen,
            items: cat.acceptedExamples,
          ),
          const SizedBox(height: AppSpacing.md),
          _ListCard(
            title: 'Not accepted',
            icon: Icons.cancel_rounded,
            iconColor: AppColors.danger,
            items: cat.notAccepted,
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('How to prepare', style: AppText.h3),
                const SizedBox(height: AppSpacing.md),
                for (var i = 0; i < cat.preparation.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.darkGreen,
                            shape: BoxShape.circle,
                          ),
                          child: Text('${i + 1}',
                              style: AppText.caption.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(cat.preparation[i],
                                style: AppText.body),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (centres.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(
              title: 'Drop-off centres',
              actionLabel: 'View map',
              onAction: () => context.push(AppRoutes.centres),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final centre in centres)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  onTap: () => context.push(AppRoutes.centre(centre.id)),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      const Icon(Icons.place_outlined,
                          color: AppColors.darkGreen),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(centre.name,
                            style: AppText.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      Text('${centre.distanceKm.toStringAsFixed(1)} km',
                          style: AppText.caption),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
          child: PrimaryButton(
            label: 'Book Collection',
            icon: Icons.arrow_forward_rounded,
            onPressed: () => context.push(AppRoutes.book(categoryId: cat.id)),
          ),
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<String> items;
  const _ListCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.h3),
          const SizedBox(height: AppSpacing.md),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: iconColor),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(item, style: AppText.body)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
