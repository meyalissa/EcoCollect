import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/reward_model.dart';
import '../../providers/auth_controller.dart';
import '../../providers/reward_controller.dart';
import '../../shared/widgets/widgets.dart';
import '../dashboard/member_shell.dart';

/// Rewards dashboard and catalogue (Screen 11).
class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  RewardType? _type;
  bool _showActivity = false;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user!;
    final rc = context.watch<RewardController>();
    final balance = rc.balance(user.id);
    final rewards = rc.rewards
        .where((r) => _type == null || r.type == _type)
        .toList()
      ..sort((a, b) => a.pointsRequired.compareTo(b.pointsRequired));
    final affordable =
        rc.rewards.where((r) => r.pointsRequired <= balance).length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
              sliver: SliverList.list(children: [
                Text('Rewards', style: AppText.h1),
                const SizedBox(height: AppSpacing.lg),
                PointsCard(
                  title: 'Available Points',
                  points: balance,
                  footer: Row(
                    children: [
                      _MiniStat(
                          label: 'Earned',
                          value: Fmt.points(rc.earned(user.id))),
                      const SizedBox(width: AppSpacing.xl),
                      _MiniStat(
                          label: 'Redeemed',
                          value: Fmt.points(rc.redeemed(user.id))),
                      const SizedBox(width: AppSpacing.xl),
                      _MiniStat(label: 'Unlockable', value: '$affordable'),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Segment(
                  showActivity: _showActivity,
                  onChanged: (v) => setState(() => _showActivity = v),
                ),
                const SizedBox(height: AppSpacing.lg),
              ]),
            ),
            if (_showActivity)
              _ActivityList(entries: rc.ledgerFor(user.id))
            else ...[
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 40,
                  child: ListView(
                    padding: AppSpacing.pagePadding,
                    scrollDirection: Axis.horizontal,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _type == null,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _type = null),
                      ),
                      for (final t in RewardType.values) ...[
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: Text(t.label),
                          selected: _type == t,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _type = t),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                    AppSpacing.lg, AppSpacing.page, kNavClearance),
                sliver: SliverGrid.builder(
                  itemCount: rewards.length,
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: 252,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                  ),
                  itemBuilder: (_, i) => RewardCard(
                    reward: rewards[i],
                    balance: balance,
                    onTap: () => context.push(AppRoutes.reward(rewards[i].id)),
                    onRedeem: () =>
                        context.push(AppRoutes.reward(rewards[i].id)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppText.h3),
        Text(label,
            style: AppText.caption.copyWith(
                color: AppColors.forestBlack.withValues(alpha: .65))),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  final bool showActivity;
  final ValueChanged<bool> onChanged;
  const _Segment({required this.showActivity, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget tab(String label, bool active, VoidCallback onTap) => Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? AppColors.forestBlack : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(label,
                  style: AppText.label.copyWith(
                    fontWeight: FontWeight.w600,
                    color: active ? AppColors.warmYellow : AppColors.grey,
                  )),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Row(
        children: [
          tab('Catalogue', !showActivity, () => onChanged(false)),
          tab('Points Activity', showActivity, () => onChanged(true)),
        ],
      ),
    );
  }
}

class _ActivityList extends StatelessWidget {
  final List<PointsTransaction> entries;
  const _ActivityList({required this.entries});

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const SliverToBoxAdapter(
        child: EmptyStateWidget(
          icon: Icons.receipt_long_outlined,
          title: 'No activity yet',
          message: 'Points you earn and redeem will be listed here.',
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, 0, AppSpacing.page, kNavClearance),
      sliver: SliverList.separated(
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (_, i) {
          final t = entries[i];
          final earned = t.type == PointsTxType.earned;
          return AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: earned ? AppColors.softGreen : AppColors.softYellow,
                    borderRadius: BorderRadius.circular(AppRadius.sm + 2),
                  ),
                  child: Icon(
                    earned
                        ? Icons.south_west_rounded
                        : Icons.card_giftcard_rounded,
                    size: 20,
                    color: AppColors.darkGreen,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.description,
                          style: AppText.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      Text('${Fmt.date(t.date)} · ${t.reference}',
                          style: AppText.caption),
                    ],
                  ),
                ),
                Text(
                  '${earned ? '+' : '−'}${Fmt.points(t.points)}',
                  style: AppText.label.copyWith(
                    fontWeight: FontWeight.w600,
                    color: earned ? AppColors.darkGreen : AppColors.danger,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
