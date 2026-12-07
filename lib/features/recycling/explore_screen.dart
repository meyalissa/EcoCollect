import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../providers/collection_controller.dart';
import '../../shared/widgets/widgets.dart';
import '../dashboard/member_shell.dart';

/// Recycling categories (Screen 6).
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CollectionController>();
    final q = _query.toLowerCase();
    final cats = c.categories
        .where((x) =>
            q.isEmpty ||
            x.name.toLowerCase().contains(q) ||
            x.shortDescription.toLowerCase().contains(q) ||
            x.acceptedExamples.any((e) => e.toLowerCase().contains(q)))
        .toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
              sliver: SliverList.list(children: [
                Text('Explore', style: AppText.h1),
                const SizedBox(height: AppSpacing.xs),
                Text('Learn what you can recycle and how much it earns.',
                    style: AppText.bodyMuted),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'Search materials, e.g. "bottle"',
                    prefixIcon: Icon(Icons.search_rounded,
                        color: AppColors.grey),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _CentresBanner(
                    onTap: () => context.push(AppRoutes.centres)),
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(title: 'Recycling Categories (${cats.length})'),
                const SizedBox(height: AppSpacing.md),
              ]),
            ),
            if (c.isLoading)
              const SliverFillRemaining(child: LoadingWidget())
            else if (cats.isEmpty)
              const SliverToBoxAdapter(
                child: EmptyStateWidget(
                  icon: Icons.search_off_rounded,
                  title: 'No materials found',
                  message: 'Try a different keyword.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page, 0, AppSpacing.page, kNavClearance),
                sliver: SliverGrid.builder(
                  itemCount: cats.length,
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: 236,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                  ),
                  itemBuilder: (_, i) => RecyclingCategoryCard(
                    category: cats[i],
                    onTap: () => context.push(AppRoutes.category(cats[i].id)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CentresBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _CentresBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      color: AppColors.softYellow,
      borderColor: AppColors.softYellow,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.warmYellow,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const Icon(Icons.place_rounded,
                color: AppColors.forestBlack),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Find recycling centres',
                    style:
                        AppText.label.copyWith(fontWeight: FontWeight.w600)),
                Text('Drop off at a centre near you',
                    style: AppText.caption),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
