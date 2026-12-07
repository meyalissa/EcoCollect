import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/pickup_request_model.dart';
import '../../providers/auth_controller.dart';
import '../../providers/collection_controller.dart';
import '../../providers/notification_controller.dart';
import '../../providers/reward_controller.dart';
import '../../shared/widgets/widgets.dart';
import 'member_shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user!;
    final collections = context.watch<CollectionController>();
    final rewards = context.watch<RewardController>();
    final unread =
        context.watch<NotificationController>().unreadCount(user.id);

    if (collections.isLoading) {
      return const Scaffold(body: LoadingWidget(message: 'Loading…'));
    }

    final stats = collections.statsFor(user.id);
    final recent = collections.forMember(user.id).take(3).toList();
    final active = collections
        .forMember(user.id)
        .where((p) => p.status.isActive)
        .toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.darkGreen,
          onRefresh: () => Future.wait([
            collections.load(),
            rewards.load(),
          ]),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.md, AppSpacing.page, kNavClearance),
            children: [
              // ---------------------------------------------------- header
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.profile),
                    child: UserAvatar(user: user, size: 48),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${Fmt.greeting()},', style: AppText.caption),
                        Text(user.firstName,
                            style: AppText.h2,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  CircleIconButton(
                    icon: Icons.notifications_none_rounded,
                    badge: unread,
                    onTap: () => context.push(AppRoutes.notifications),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // ---------------------------------------------- points card
              PointsCard(
                points: rewards.balance(user.id),
                onTap: () => context.go(AppRoutes.rewards),
                footer: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${Fmt.points(rewards.earned(user.id))} earned · '
                        '${Fmt.points(rewards.redeemed(user.id))} redeemed',
                        style: AppText.caption.copyWith(
                            color: AppColors.forestBlack
                                .withValues(alpha: .7)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.forestBlack,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text('Redeem',
                          style: AppText.label.copyWith(
                              color: AppColors.warmYellow,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // -------------------------------------------- promo card
              _PromoCard(onTap: () => context.push(AppRoutes.book())),
              const SizedBox(height: AppSpacing.xl),

              // ----------------------------------------- quick actions
              Row(
                children: [
                  _QuickAction(
                    icon: Icons.add_box_outlined,
                    label: 'Book\nCollection',
                    onTap: () => context.push(AppRoutes.book()),
                  ),
                  _QuickAction(
                    icon: Icons.document_scanner_outlined,
                    label: 'Scan\nRecyclables',
                    onTap: () => context.push(AppRoutes.scan),
                  ),
                  _QuickAction(
                    icon: Icons.place_outlined,
                    label: 'Find\nCentre',
                    onTap: () => context.push(AppRoutes.centres),
                  ),
                  _QuickAction(
                    icon: Icons.card_giftcard_outlined,
                    label: 'View\nRewards',
                    yellow: true,
                    onTap: () => context.go(AppRoutes.rewards),
                  ),
                ],
              ),

              // ------------------------------------ active request banner
              if (active.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                _ActiveBanner(
                  request: active.first,
                  extra: active.length - 1,
                  onTap: () => context.push(AppRoutes.track(active.first.id)),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),

              // ---------------------------------------- summary
              const SectionHeader(title: 'Collection Summary'),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      icon: Icons.scale_outlined,
                      value: Fmt.kg(stats.totalKg),
                      label: 'Recycled',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: StatTile(
                      icon: Icons.receipt_long_outlined,
                      value: '${stats.totalRequests}',
                      label: 'Requests',
                      tint: AppColors.softYellow,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: StatTile(
                      icon: Icons.task_alt_rounded,
                      value: '${stats.completed}',
                      label: 'Completed',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // ---------------------------------------- recent
              SectionHeader(
                title: 'Recent Collections',
                actionLabel: 'See all',
                onAction: () => context.go(AppRoutes.collections),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (recent.isEmpty)
                EmptyStateWidget(
                  icon: Icons.local_shipping_outlined,
                  title: 'No collections yet',
                  message: 'Book your first pickup to start earning points.',
                  actionLabel: 'Book a collection',
                  onAction: () => context.push(AppRoutes.book()),
                )
              else
                for (final r in recent) ...[
                  CollectionRequestCard(
                    request: r,
                    primaryCategory:
                        collections.category(r.items.first.categoryId),
                    categoryNames: collections.categoryNames(r),
                    onTap: () => context.push(AppRoutes.track(r.id)),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              const SizedBox(height: AppSpacing.lg),

              // ---------------------------------------- impact
              const SectionHeader(title: 'Your Environmental Impact'),
              const SizedBox(height: AppSpacing.md),
              _ImpactCard(stats: stats),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  final VoidCallback onTap;
  const _PromoCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -24,
            bottom: -24,
            child: Icon(Icons.recycling_rounded,
                size: 150,
                color: AppColors.primaryGreen.withValues(alpha: .16)),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Earn Points for\nRecycling',
                    style: AppText.h2.copyWith(color: AppColors.white)),
                const SizedBox(height: AppSpacing.xs),
                Text('Up to 50 pts per kg for e-waste.',
                    style: AppText.caption
                        .copyWith(color: AppColors.primaryGreen)),
                const SizedBox(height: AppSpacing.lg),
                Material(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Book a pickup',
                              style: AppText.label
                                  .copyWith(fontWeight: FontWeight.w600)),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool yellow;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.yellow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: yellow ? AppColors.warmYellow : AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.md + 2),
                  border: yellow
                      ? null
                      : Border.all(color: AppColors.lightBorder),
                ),
                child: Icon(icon,
                    color: yellow ? AppColors.forestBlack : AppColors.darkGreen,
                    size: 26),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(label,
                  textAlign: TextAlign.center,
                  style: AppText.caption.copyWith(
                    color: AppColors.forestBlack,
                    fontWeight: FontWeight.w500,
                    height: 1.25,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveBanner extends StatelessWidget {
  final PickupRequest request;
  final int extra;
  final VoidCallback onTap;
  const _ActiveBanner(
      {required this.request, required this.extra, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final step = PickupStatus.flow.indexOf(request.status);
    return AppCard(
      onTap: onTap,
      color: AppColors.softGreen,
      borderColor: AppColors.softGreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping_rounded,
                  color: AppColors.darkGreen, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Pickup ${request.id} · ${request.status.label}',
                  style: AppText.label.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.darkGreen),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${Fmt.dayDate(request.scheduledDate)} · ${request.timeSlot}'
            '${extra > 0 ? '  ·  +$extra more active' : ''}',
            style: AppText.caption.copyWith(color: AppColors.darkGreen),
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (step + 1) / PickupStatus.flow.length,
              minHeight: 6,
              color: AppColors.darkGreen,
              backgroundColor: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImpactCard extends StatelessWidget {
  final MemberStats stats;
  const _ImpactCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    const monthlyGoalKg = 40.0;
    final progress = (stats.totalKg / monthlyGoalKg).clamp(0.0, 1.0);
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 76,
                height: 76,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        color: AppColors.darkGreen,
                        backgroundColor: AppColors.softGreen,
                      ),
                    ),
                    Text('${(progress * 100).round()}%', style: AppText.h3),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${Fmt.kg(stats.totalKg)} recycled',
                        style: AppText.h3),
                    const SizedBox(height: 2),
                    Text(
                        'of your ${monthlyGoalKg.toInt()} kg community goal. '
                        'Keep it up!',
                        style: AppText.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _ImpactItem(
                icon: Icons.cloud_outlined,
                value: '${stats.co2Kg.toStringAsFixed(1)} kg',
                label: 'CO₂ avoided',
              ),
              _ImpactItem(
                icon: Icons.park_outlined,
                value: stats.treesSaved.toStringAsFixed(2),
                label: 'Trees saved',
              ),
              _ImpactItem(
                icon: Icons.bolt_outlined,
                value: '${stats.energyKwh.toStringAsFixed(0)} kWh',
                label: 'Energy saved',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ImpactItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _ImpactItem(
      {required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.darkGreen, size: 22),
          const SizedBox(height: 6),
          Text(value, style: AppText.label.copyWith(fontWeight: FontWeight.w600)),
          Text(label, style: AppText.caption),
        ],
      ),
    );
  }
}
