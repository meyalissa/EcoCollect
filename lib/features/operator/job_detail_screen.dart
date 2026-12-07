import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/pickup_request_model.dart';
import '../../providers/collection_controller.dart';
import '../../shared/widgets/widgets.dart';

/// Collection details for the operator.
class JobDetailScreen extends StatelessWidget {
  final String jobId;
  const JobDetailScreen({super.key, required this.jobId});

  Future<void> _updateStatus(BuildContext context, PickupRequest job) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.xl, AppSpacing.page, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Update status', style: AppText.h2),
              const SizedBox(height: AppSpacing.xs),
              Text('Current: ${job.status.label}', style: AppText.caption),
              const SizedBox(height: AppSpacing.lg),
              _OptionTile(
                icon: Icons.inventory_2_outlined,
                title: 'Mark as collected',
                subtitle: 'Weigh materials and upload a verification photo',
                onTap: () => Navigator.pop(ctx, 'collect'),
              ),
              const SizedBox(height: AppSpacing.sm),
              _OptionTile(
                icon: Icons.report_gmailerrorred_outlined,
                title: 'Unable to collect',
                subtitle: 'Customer absent, wrong materials, etc.',
                danger: true,
                onTap: () => Navigator.pop(ctx, 'fail'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'collect') {
      context.push(AppRoutes.completeJob(job.id));
      return;
    }
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Reason'),
        children: [
          for (final r in const [
            'Customer not available at the address.',
            'Materials not accepted or contaminated.',
            'Address could not be found.',
            'Below the minimum collection weight.',
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, r),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(r, style: AppText.body),
              ),
            ),
        ],
      ),
    );
    if (reason == null || !context.mounted) return;
    await context.read<CollectionController>().reject(job.id, reason);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job marked as unsuccessful')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CollectionController>();
    final job = c.byId(jobId);
    if (job == null) {
      return Scaffold(
        appBar: ecoAppBar(context, 'Collection'),
        body: const EmptyStateWidget(
          icon: Icons.search_off_rounded,
          title: 'Job not found',
          message: 'It may have been reassigned.',
        ),
      );
    }
    final canAct = job.status == PickupStatus.assigned;

    return Scaffold(
      appBar: ecoAppBar(context, 'Collection ${job.id}'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
        children: [
          AppCard(
            child: Row(
              children: [
                UserAvatar(
                    size: 52,
                    initials: job.memberName
                        .split(' ')
                        .take(2)
                        .map((s) => s[0])
                        .join()),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Customer', style: AppText.caption),
                      Text(job.memberName, style: AppText.h3),
                      Text(job.memberPhone, style: AppText.caption),
                    ],
                  ),
                ),
                CircleIconButton(
                  icon: Icons.call_outlined,
                  background: AppColors.softGreen,
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: job.memberPhone));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Customer number ${job.memberPhone} copied')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          MapPlaceholder(
            height: 170,
            markers: [
              MapMarker(job.id, job.latitude ?? 3.0733,
                  job.longitude ?? 101.5185, job.address),
            ],
            selectedId: job.id,
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.flag_outlined,
                  label: 'Status',
                  value: job.status.description,
                  trailing: StatusBadge(job.status),
                ),
                InfoRow(
                    icon: Icons.place_outlined,
                    label: 'Collection address',
                    value: job.address),
                InfoRow(
                    icon: Icons.schedule_rounded,
                    label: 'Schedule',
                    value:
                        '${Fmt.dayDate(job.scheduledDate)}, ${job.timeSlot}'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Materials', style: AppText.h3)),
                    Text(
                      job.actualKg != null
                          ? '${Fmt.kg(job.actualKg!)} verified'
                          : '${Fmt.kg(job.estimatedKg)} est.',
                      style: AppText.label
                          .copyWith(color: AppColors.darkGreen),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                for (final i in job.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      children: [
                        CategoryThumb(
                            category: c.category(i.categoryId), size: 38),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                            child: Text(c.category(i.categoryId).name,
                                style: AppText.label)),
                        Text(Fmt.kg(i.estimatedKg), style: AppText.label),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            color: AppColors.softYellow,
            borderColor: AppColors.softYellow,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.sticky_note_2_outlined,
                    color: AppColors.forestBlack),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Customer notes',
                          style: AppText.label
                              .copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(job.notes.isEmpty ? 'No notes provided.' : job.notes,
                          style: AppText.body),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (job.photoPaths.isNotEmpty ||
              job.verificationPhotoPath != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text('Photos', style: AppText.h3),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 88,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final p in [
                    ...job.photoPaths,
                    if (job.verificationPhotoPath != null)
                      job.verificationPhotoPath!,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        child: SizedBox(width: 88, child: LocalImage(p)),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (job.rejectionReason != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              color: AppColors.softDanger,
              borderColor: AppColors.softDanger,
              child: Text('Unsuccessful: ${job.rejectionReason}',
                  style: AppText.body.copyWith(color: AppColors.danger)),
            ),
          ],
        ],
      ),
      bottomNavigationBar: canAct
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                    AppSpacing.sm, AppSpacing.page, AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Update Status',
                        onPressed: () => _updateStatus(context, job),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Collect',
                        icon: Icons.photo_camera_outlined,
                        onPressed: () =>
                            context.push(AppRoutes.completeJob(job.id)),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: danger ? AppColors.softDanger : AppColors.softGreen,
              borderRadius: BorderRadius.circular(AppRadius.sm + 2),
            ),
            child: Icon(icon,
                color: danger ? AppColors.danger : AppColors.darkGreen),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppText.label.copyWith(
                        fontWeight: FontWeight.w600,
                        color: danger
                            ? AppColors.danger
                            : AppColors.forestBlack)),
                Text(subtitle, style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
