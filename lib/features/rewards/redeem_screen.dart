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

/// Reward detail and redemption (Screen 12).
class RedeemScreen extends StatelessWidget {
  final String rewardId;
  const RedeemScreen({super.key, required this.rewardId});

  Future<void> _confirm(BuildContext context, Reward reward) async {
    final user = context.read<AuthController>().user!;
    final rc = context.read<RewardController>();
    final balance = rc.balance(user.id);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.card_giftcard_rounded,
            color: AppColors.darkGreen, size: 36),
        title: const Text('Confirm redemption'),
        content: Text(
          'Redeem "${reward.name}" for ${Fmt.points(reward.pointsRequired)} '
          'points?\n\nYour balance will be '
          '${Fmt.points(balance - reward.pointsRequired)} points.',
          textAlign: TextAlign.center,
          style: AppText.body,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: AppText.button.copyWith(color: AppColors.grey)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.darkGreen,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md)),
            ),
            child: const Text('Redeem'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      final tx = await rc.redeem(user.id, reward);
      if (context.mounted) {
        context.pushReplacement(
          AppRoutes.redemptionSuccess(tx.id),
          extra: (reward, tx),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user!;
    final rc = context.watch<RewardController>();
    final reward = rc.byId(rewardId);
    if (reward == null) {
      return Scaffold(
        appBar: ecoAppBar(context, 'Reward'),
        body: const EmptyStateWidget(
          icon: Icons.card_giftcard_outlined,
          title: 'Reward unavailable',
          message: 'This reward is no longer in the catalogue.',
        ),
      );
    }
    final balance = rc.balance(user.id);
    final enough = balance >= reward.pointsRequired;
    final progress = (balance / reward.pointsRequired).clamp(0.0, 1.0);

    return Scaffold(
      appBar: ecoAppBar(context, 'Redeem Reward'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
        children: [
          Container(
            height: 210,
            decoration: BoxDecoration(
              color: AppColors.warmYellow,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: -40,
                  bottom: -40,
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.white.withValues(alpha: .2),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(reward.icon,
                        size: 54, color: AppColors.darkGreen),
                  ),
                ),
                Positioned(
                  right: 16,
                  top: 16,
                  child: Pill(reward.type.label,
                      background: AppColors.forestBlack,
                      foreground: AppColors.warmYellow),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(reward.name, style: AppText.h1),
          const SizedBox(height: 4),
          Text('by ${reward.partner}', style: AppText.caption),
          const SizedBox(height: AppSpacing.md),
          Text(reward.description, style: AppText.bodyMuted),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              Pill(reward.validity,
                  background: AppColors.offWhite,
                  icon: Icons.event_available_outlined),
              Pill('${reward.stock} left',
                  background: AppColors.offWhite,
                  icon: Icons.inventory_2_outlined),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          AppCard(
            child: Column(
              children: [
                _Line(
                    label: 'Required points',
                    value: Fmt.points(reward.pointsRequired)),
                const SizedBox(height: AppSpacing.md),
                _Line(label: 'Your balance', value: Fmt.points(balance)),
                const SizedBox(height: AppSpacing.md),
                const Divider(),
                const SizedBox(height: AppSpacing.md),
                _Line(
                  label: enough ? 'Balance after' : 'Points needed',
                  value: enough
                      ? Fmt.points(balance - reward.pointsRequired)
                      : Fmt.points(reward.pointsRequired - balance),
                  bold: true,
                  color: enough ? AppColors.darkGreen : AppColors.danger,
                ),
                if (!enough) ...[
                  const SizedBox(height: AppSpacing.md),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      color: AppColors.warmYellow,
                      backgroundColor: AppColors.softYellow,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${(progress * 100).round()}% of the way there. '
                    'Book a collection to earn more!',
                    style: AppText.caption,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
          child: enough
              ? PrimaryButton(
                  label: 'Redeem for ${Fmt.points(reward.pointsRequired)} pts',
                  tone: PrimaryButtonTone.yellow,
                  loading: rc.isBusy,
                  onPressed: () => _confirm(context, reward),
                )
              : PrimaryButton(
                  label: 'Earn More Points',
                  icon: Icons.recycling_rounded,
                  onPressed: () => context.push(AppRoutes.book()),
                ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;
  const _Line(
      {required this.label, required this.value, this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppText.bodyMuted)),
        Text('$value pts',
            style: (bold ? AppText.h3 : AppText.label)
                .copyWith(color: color ?? AppColors.forestBlack)),
      ],
    );
  }
}
