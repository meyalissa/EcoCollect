import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

class RedemptionSuccessScreen extends StatelessWidget {
  final Reward? reward;
  final PointsTransaction? tx;
  const RedemptionSuccessScreen({super.key, this.reward, this.tx});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user!;
    final balance = context.watch<RewardController>().balance(user.id);
    final code = tx?.reference ?? '—';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.xxl),
              const EcoIllustration(size: 200, kind: IllustrationKind.rewards),
              const SizedBox(height: AppSpacing.xl),
              Text('Reward redeemed!',
                  style: AppText.h1, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              Text(
                reward == null
                    ? 'Your reward is ready.'
                    : '${reward!.name} is yours. Show this code at '
                        '${reward!.partner}.',
                style: AppText.bodyMuted,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.softYellow,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.warmYellow, width: 1.5),
                ),
                child: Column(
                  children: [
                    Text('Voucher code', style: AppText.caption),
                    const SizedBox(height: 4),
                    SelectableText(code,
                        style: AppText.display.copyWith(letterSpacing: 3)),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: code));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Code copied')),
                        );
                      },
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.darkGreen),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy code'),
                    ),
                    if (reward != null)
                      Text(reward!.validity, style: AppText.caption),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: Row(
                  children: [
                    Expanded(
                        child:
                            Text('Remaining balance', style: AppText.bodyMuted)),
                    Text('${Fmt.points(balance)} pts', style: AppText.h3),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButton(
                label: 'Back to Rewards',
                onPressed: () => context.go(AppRoutes.rewards),
              ),
              const SizedBox(height: AppSpacing.md),
              SecondaryButton(
                label: 'Go to Home',
                onPressed: () => context.go(AppRoutes.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
