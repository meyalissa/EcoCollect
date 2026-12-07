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
import '../../shared/widgets/widgets.dart';
import '../dashboard/member_shell.dart';

class OperatorDashboardScreen extends StatelessWidget {
  const OperatorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user!;
    final c = context.watch<CollectionController>();
    final unread =
        context.watch<NotificationController>().unreadCount(user.id);
    if (c.isLoading) {
      return const Scaffold(body: LoadingWidget(message: 'Loading jobs…'));
    }

    final jobs = c.forOperator(user.id);
    final now = DateTime.now();
    final pending = jobs.where((j) => j.status == PickupStatus.assigned).toList();
    final today = pending
        .where((j) =>
            Fmt.sameDay(j.scheduledDate, now) || j.scheduledDate.isBefore(now))
        .toList();
    final upcoming = pending.where((j) => !today.contains(j)).toList();
    final collected = jobs
        .where((j) =>
            PickupStatus.flow.indexOf(j.status) >=
            PickupStatus.flow.indexOf(PickupStatus.collected))
        .toList();
    final next = today.isNotEmpty
        ? today.first
        : (upcoming.isNotEmpty ? upcoming.first : null);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.darkGreen,
          onRefresh: c.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.md, AppSpacing.page, kNavClearance),
            children: [
              Row(
                children: [
                  UserAvatar(user: user, size: 48),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${Fmt.greeting()},', style: AppText.caption),
                        Text(user.firstName, style: AppText.h2),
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
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(Fmt.dayDate(now),
                              style: AppText.caption
                                  .copyWith(color: AppColors.primaryGreen)),
                          const SizedBox(height: 4),
                          Text(
                            today.isEmpty
                                ? 'No pickups due today'
                                : '${today.length} pickup${today.length == 1 ? '' : 's'} today',
                            style:
                                AppText.h2.copyWith(color: AppColors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${Fmt.kg(today.fold<double>(0, (s, j) => s + j.estimatedKg))} estimated load',
                            style: AppText.caption
                                .copyWith(color: AppColors.grey),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.local_shipping_rounded,
                        size: 56, color: AppColors.primaryGreen),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      icon: Icons.assignment_outlined,
                      value: '${jobs.length}',
                      label: 'Assigned',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: StatTile(
                      icon: Icons.pending_actions_outlined,
                      value: '${pending.length}',
                      label: 'Pending',
                      tint: AppColors.softYellow,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: StatTile(
                      icon: Icons.task_alt_rounded,
                      value: '${collected.length}',
                      label: 'Completed',
                    ),
                  ),
                ],
              ),
              if (next != null) ...[
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(title: 'Next Pickup'),
                const SizedBox(height: AppSpacing.sm),
                _NextJobCard(
                  job: next,
                  materials: c.categoryNames(next),
                  onOpen: () => context.push(AppRoutes.job(next.id)),
                  onStart: () => context.push(AppRoutes.completeJob(next.id)),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: "Today's Schedule",
                actionLabel: 'All jobs',
                onAction: () => context.go(AppRoutes.operatorJobs),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (today.isEmpty)
                const EmptyStateWidget(
                  icon: Icons.event_available_outlined,
                  title: 'Schedule clear',
                  message: 'No more pickups due today.',
                )
              else
                for (final j in today)
                  _ScheduleRow(
                    job: j,
                    materials: c.categoryNames(j),
                    onTap: () => context.push(AppRoutes.job(j.id)),
                  ),
              if (upcoming.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Upcoming'),
                const SizedBox(height: AppSpacing.sm),
                for (final j in upcoming)
                  _ScheduleRow(
                    job: j,
                    materials: c.categoryNames(j),
                    onTap: () => context.push(AppRoutes.job(j.id)),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NextJobCard extends StatelessWidget {
  final PickupRequest job;
  final String materials;
  final VoidCallback onOpen;
  final VoidCallback onStart;
  const _NextJobCard({
    required this.job,
    required this.materials,
    required this.onOpen,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(job.memberName,
                    style: AppText.h3, overflow: TextOverflow.ellipsis),
              ),
              Pill(job.id,
                  background: AppColors.softGreen,
                  foreground: AppColors.darkGreen),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          InfoRow(
              icon: Icons.place_outlined, label: 'Address', value: job.address),
          InfoRow(
              icon: Icons.schedule_rounded,
              label: 'Slot',
              value: '${Fmt.shortDate(job.scheduledDate)} · ${job.timeSlot}'),
          InfoRow(
              icon: Icons.recycling_rounded,
              label: 'Materials',
              value: '$materials · ${Fmt.kg(job.estimatedKg)}'),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Start Collection',
            icon: Icons.play_arrow_rounded,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  final PickupRequest job;
  final String materials;
  final VoidCallback onTap;
  const _ScheduleRow(
      {required this.job, required this.materials, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final time = job.timeSlot.split('–').first.trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 64,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.softYellow,
                borderRadius: BorderRadius.circular(AppRadius.sm + 2),
              ),
              child: Column(
                children: [
                  Text(time.split(' ').first,
                      style: AppText.h3.copyWith(fontSize: 15)),
                  Text(time.split(' ').last, style: AppText.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(job.memberName,
                      style:
                          AppText.label.copyWith(fontWeight: FontWeight.w600)),
                  Text(job.address,
                      style: AppText.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text('$materials · ${Fmt.kg(job.estimatedKg)}',
                      style: AppText.caption.copyWith(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.grey),
          ],
        ),
      ),
    );
  }
}
