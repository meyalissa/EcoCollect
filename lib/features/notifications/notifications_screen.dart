import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/notification_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_controller.dart';
import '../../providers/notification_controller.dart';
import '../../shared/widgets/widgets.dart';

/// Notifications (Screen 15).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static (IconData, Color) _style(NotificationType t) => switch (t) {
        NotificationType.approved => (Icons.thumb_up_alt_outlined, AppColors.softInfo),
        NotificationType.assigned => (Icons.local_shipping_outlined, AppColors.softInfo),
        NotificationType.collected => (Icons.inventory_2_outlined, AppColors.softGreen),
        NotificationType.completed => (Icons.task_alt_rounded, AppColors.softGreen),
        NotificationType.pointsCredited => (Icons.stars_rounded, AppColors.softYellow),
        NotificationType.redemption => (Icons.card_giftcard_rounded, AppColors.softYellow),
        NotificationType.general => (Icons.notifications_none_rounded, AppColors.offWhite),
      };

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user!;
    final nc = context.watch<NotificationController>();
    final items = nc.forUser(user.id);
    final now = DateTime.now();
    final today = items.where((n) => Fmt.sameDay(n.createdAt, now)).toList();
    final earlier = items.where((n) => !Fmt.sameDay(n.createdAt, now)).toList();

    void open(AppNotification n) {
      nc.markRead(n.id);
      if (n.requestId != null) {
        context.push(user.role == UserRole.operator
            ? AppRoutes.job(n.requestId!)
            : AppRoutes.track(n.requestId!));
      } else if (n.type == NotificationType.redemption) {
        context.go(AppRoutes.rewards);
      }
    }

    return Scaffold(
      appBar: ecoAppBar(context, 'Notifications', actions: [
        if (nc.unreadCount(user.id) > 0)
          TextButton(
            onPressed: () => nc.markAllRead(user.id),
            child: Text('Mark all read',
                style: AppText.label.copyWith(color: AppColors.darkGreen)),
          ),
        const SizedBox(width: AppSpacing.sm),
      ]),
      body: items.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.notifications_off_outlined,
              title: 'All caught up',
              message: 'Updates about your collections will appear here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                  AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
              children: [
                if (today.isNotEmpty) ...[
                  Text('Today', style: AppText.caption),
                  const SizedBox(height: AppSpacing.sm),
                  for (final n in today) _tile(n, open),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (earlier.isNotEmpty) ...[
                  Text('Earlier', style: AppText.caption),
                  const SizedBox(height: AppSpacing.sm),
                  for (final n in earlier) _tile(n, open),
                ],
              ],
            ),
    );
  }

  Widget _tile(AppNotification n, void Function(AppNotification) open) {
    final (icon, tint) = _style(n.type);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: () => open(n),
        padding: const EdgeInsets.all(AppSpacing.md),
        color: n.isRead ? AppColors.white : const Color(0xFFFBFDF8),
        borderColor: n.isRead ? AppColors.lightBorder : AppColors.primaryGreen,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(AppRadius.sm + 2),
              ),
              child: Icon(icon, size: 20, color: AppColors.darkGreen),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(n.title,
                            style: AppText.label.copyWith(
                                fontWeight: n.isRead
                                    ? FontWeight.w500
                                    : FontWeight.w600)),
                      ),
                      Text(Fmt.relative(n.createdAt),
                          style: AppText.caption.copyWith(fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(n.message, style: AppText.caption),
                ],
              ),
            ),
            if (!n.isRead) ...[
              const SizedBox(width: AppSpacing.sm),
              Container(
                margin: const EdgeInsets.only(top: 6),
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.darkGreen,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
