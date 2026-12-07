import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/pickup_request_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_controller.dart';
import '../../providers/collection_controller.dart';
import '../../providers/notification_controller.dart';
import '../../providers/reward_controller.dart';
import '../../shared/widgets/widgets.dart';
import '../dashboard/member_shell.dart';

/// User profile (Screen 14). Shared by members and operators.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: Text('You will need to log in again to book collections.',
            style: AppText.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: AppText.button.copyWith(color: AppColors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Log out',
                style: AppText.button.copyWith(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AuthController>().logout();
      if (context.mounted) context.go(AppRoutes.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user!;
    final c = context.watch<CollectionController>();
    final rc = context.watch<RewardController>();
    final unread =
        context.watch<NotificationController>().unreadCount(user.id);
    final isOperator = user.role == UserRole.operator;

    final List<(IconData, String, String)> stats;
    if (isOperator) {
      final jobs = c.forOperator(user.id);
      final done = jobs.where((j) =>
          PickupStatus.flow.indexOf(j.status) >=
          PickupStatus.flow.indexOf(PickupStatus.collected));
      stats = [
        (Icons.assignment_outlined, '${jobs.length}', 'Jobs'),
        (Icons.task_alt_rounded, '${done.length}', 'Collected'),
        (
          Icons.scale_outlined,
          Fmt.kg(done.fold<double>(0, (s, j) => s + j.effectiveKg)),
          'Weight'
        ),
      ];
    } else {
      final s = c.statsFor(user.id);
      stats = [
        (Icons.recycling_rounded, '${s.totalRequests}', 'Activities'),
        (Icons.stars_rounded, Fmt.points(rc.balance(user.id)), 'Points'),
        (Icons.scale_outlined, Fmt.kg(s.totalKg), 'Recycled'),
      ];
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.md, AppSpacing.page, kNavClearance),
          children: [
            Text('Profile', style: AppText.h1),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: Stack(
                children: [
                  UserAvatar(user: user, size: 96),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: () => context.push(AppRoutes.editProfile),
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppColors.darkGreen,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: AppColors.offWhite, width: 3),
                        ),
                        child: const Icon(Icons.edit_rounded,
                            size: 15, color: AppColors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(user.fullName,
                style: AppText.h2, textAlign: TextAlign.center),
            const SizedBox(height: 2),
            Text(user.email,
                style: AppText.bodyMuted, textAlign: TextAlign.center),
            Text(user.phone,
                style: AppText.caption, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: Pill(
                isOperator
                    ? 'Collection Operator'
                    : 'Member since ${Fmt.date(user.joinedAt)}',
                background: AppColors.softGreen,
                foreground: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                for (var i = 0; i < stats.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: StatTile(
                      icon: stats[i].$1,
                      value: stats[i].$2,
                      label: stats[i].$3,
                      tint: i == 1 ? AppColors.softYellow : AppColors.softGreen,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Edit Profile',
                    onTap: () => context.push(AppRoutes.editProfile),
                  ),
                  if (isOperator)
                    _MenuTile(
                      icon: Icons.assignment_outlined,
                      label: 'My Assigned Jobs',
                      onTap: () => context.go(AppRoutes.operatorJobs),
                    )
                  else ...[
                    _MenuTile(
                      icon: Icons.history_rounded,
                      label: 'My Collection History',
                      onTap: () => context.go(AppRoutes.collections),
                    ),
                    _MenuTile(
                      icon: Icons.card_giftcard_outlined,
                      label: 'My Rewards',
                      onTap: () => context.go(AppRoutes.rewards),
                    ),
                  ],
                  _MenuTile(
                    icon: Icons.notifications_none_rounded,
                    label: 'Notifications',
                    trailing: unread > 0 ? '$unread new' : null,
                    onTap: () => context.push(AppRoutes.notifications),
                  ),
                  _MenuTile(
                    icon: Icons.settings_outlined,
                    label: 'Settings',
                    onTap: () => context.push(AppRoutes.settings),
                    last: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: _MenuTile(
                icon: Icons.logout_rounded,
                label: 'Logout',
                danger: true,
                last: true,
                onTap: () => _logout(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailing;
  final bool danger;
  final bool last;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.danger = false,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.forestBlack;
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: danger ? AppColors.softDanger : AppColors.offWhite,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon,
                size: 20, color: danger ? AppColors.danger : AppColors.darkGreen),
          ),
          title: Text(label, style: AppText.label.copyWith(color: color)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (trailing != null)
                Pill(trailing!,
                    background: AppColors.warmYellow,
                    foreground: AppColors.forestBlack),
              if (!danger)
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.grey),
            ],
          ),
        ),
        if (!last)
          const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
      ],
    );
  }
}
