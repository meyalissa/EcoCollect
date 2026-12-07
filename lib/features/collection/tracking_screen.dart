import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../models/pickup_request_model.dart';
import '../../providers/collection_controller.dart';
import '../../shared/widgets/widgets.dart';

/// Collection tracking with the six-step timeline (Screen 10).
class TrackingScreen extends StatefulWidget {
  final String requestId;
  const TrackingScreen({super.key, required this.requestId});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  bool _advancing = false;

  Future<void> _advance() async {
    setState(() => _advancing = true);
    final updated = await context
        .read<CollectionController>()
        .advance(widget.requestId);
    if (!mounted) return;
    setState(() => _advancing = false);
    if (updated == null) return;
    final msg = updated.status == PickupStatus.completed
        ? 'Completed! +${updated.pointsEarned} points credited.'
        : 'Status updated to ${updated.status.label}.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CollectionController>();
    final r = c.byId(widget.requestId);
    if (r == null) {
      return Scaffold(
        appBar: ecoAppBar(context, 'Track Collection'),
        body: const EmptyStateWidget(
          icon: Icons.search_off_rounded,
          title: 'Request not found',
          message: 'This collection request does not exist.',
        ),
      );
    }

    return Scaffold(
      appBar: ecoAppBar(context, 'Track Collection'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.forestBlack,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Request ${r.id}',
                          style: AppText.caption
                              .copyWith(color: AppColors.primaryGreen)),
                    ),
                    StatusBadge(r.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(Fmt.dayDate(r.scheduledDate),
                    style: AppText.h2.copyWith(color: AppColors.white)),
                Text(r.timeSlot,
                    style: AppText.body.copyWith(color: AppColors.grey)),
                if (r.status != PickupStatus.rejected) ...[
                  const SizedBox(height: AppSpacing.lg),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: (PickupStatus.flow.indexOf(r.status) + 1) /
                          PickupStatus.flow.length,
                      minHeight: 6,
                      color: AppColors.primaryGreen,
                      backgroundColor: AppColors.white.withValues(alpha: .12),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          if (r.status == PickupStatus.rejected)
            AppCard(
              color: AppColors.softDanger,
              borderColor: AppColors.softDanger,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: AppColors.danger),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Request rejected',
                            style: AppText.label.copyWith(
                                color: AppColors.danger,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(r.rejectionReason ?? 'No reason given.',
                            style: AppText.body),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            AppCard(child: _Timeline(request: r)),

          if (r.status == PickupStatus.completed) ...[
            const SizedBox(height: AppSpacing.lg),
            PointsCard(
              title: 'Points earned from this collection',
              points: r.pointsEarned,
              footer: Text(
                '${Fmt.kg(r.effectiveKg)} verified',
                style: AppText.caption.copyWith(color: AppColors.forestBlack),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),

          // Details
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Collection details', style: AppText.h3),
                const SizedBox(height: AppSpacing.sm),
                InfoRow(
                    icon: Icons.place_outlined,
                    label: 'Collection address',
                    value: r.address),
                InfoRow(
                    icon: Icons.event_outlined,
                    label: 'Requested on',
                    value: Fmt.dateTime(r.createdAt)),
                InfoRow(
                  icon: Icons.scale_outlined,
                  label: r.actualKg != null
                      ? 'Verified weight'
                      : 'Estimated weight',
                  value: Fmt.kg(r.effectiveKg),
                ),
                if (r.notes.isNotEmpty)
                  InfoRow(
                      icon: Icons.sticky_note_2_outlined,
                      label: 'Notes',
                      value: r.notes),
                const SizedBox(height: AppSpacing.sm),
                Text('Materials', style: AppText.caption),
                const SizedBox(height: AppSpacing.sm),
                for (final item in r.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      children: [
                        CategoryThumb(
                            category: c.category(item.categoryId), size: 36),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                            child: Text(c.category(item.categoryId).name,
                                style: AppText.label)),
                        Text(Fmt.kg(item.estimatedKg), style: AppText.label),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Operator
          AppCard(
            child: Row(
              children: [
                r.operatorName == null
                    ? Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: AppColors.offWhite,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person_search_outlined,
                            color: AppColors.grey),
                      )
                    : UserAvatar(
                        size: 48,
                        initials: r.operatorName!
                            .split(' ')
                            .take(2)
                            .map((s) => s[0])
                            .join()),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Collection operator', style: AppText.caption),
                      Text(r.operatorName ?? 'Not assigned yet',
                          style: AppText.label
                              .copyWith(fontWeight: FontWeight.w600)),
                      if (r.operatorPhone != null)
                        Text(r.operatorPhone!, style: AppText.caption),
                    ],
                  ),
                ),
                if (r.operatorPhone != null)
                  CircleIconButton(
                    icon: Icons.call_outlined,
                    background: AppColors.softGreen,
                    onTap: () {
                      Clipboard.setData(
                          ClipboardData(text: r.operatorPhone!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(
                                'Operator number ${r.operatorPhone} copied')),
                      );
                    },
                  ),
              ],
            ),
          ),

          if (r.photoPaths.isNotEmpty || r.verificationPhotoPath != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text('Photos', style: AppText.h3),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 88,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final p in [
                    ...r.photoPaths,
                    if (r.verificationPhotoPath != null)
                      r.verificationPhotoPath!,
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

          if (r.status.isActive) ...[
            const SizedBox(height: AppSpacing.xl),
            _DemoPanel(
              next: r.status.next!,
              busy: _advancing,
              onAdvance: _advance,
            ),
          ],
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final PickupRequest request;
  const _Timeline({required this.request});

  @override
  Widget build(BuildContext context) {
    final current = PickupStatus.flow.indexOf(request.status);
    final steps = PickupStatus.flow;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _TimelineRow(
            status: steps[i],
            state: i < current || request.status == PickupStatus.completed
                ? _StepState.done
                : i == current
                    ? _StepState.active
                    : _StepState.upcoming,
            time: request.history[steps[i]],
            isLast: i == steps.length - 1,
          ),
      ],
    );
  }
}

enum _StepState { done, active, upcoming }

class _TimelineRow extends StatelessWidget {
  final PickupStatus status;
  final _StepState state;
  final DateTime? time;
  final bool isLast;

  const _TimelineRow({
    required this.status,
    required this.state,
    required this.time,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final done = state == _StepState.done;
    final active = state == _StepState.active;
    final dotColor = done
        ? AppColors.darkGreen
        : active
            ? AppColors.warmYellow
            : AppColors.white;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done
                          ? AppColors.darkGreen
                          : active
                              ? AppColors.warmYellow
                              : AppColors.lightBorder,
                      width: 2,
                    ),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color:
                                  AppColors.warmYellow.withValues(alpha: .5),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                  child: done
                      ? const Icon(Icons.check_rounded,
                          size: 16, color: AppColors.white)
                      : active
                          ? const Icon(Icons.more_horiz_rounded,
                              size: 16, color: AppColors.forestBlack)
                          : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: done ? AppColors.darkGreen : AppColors.lightBorder,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          status.label,
                          style: AppText.label.copyWith(
                            fontWeight: FontWeight.w600,
                            color: state == _StepState.upcoming
                                ? AppColors.grey
                                : AppColors.forestBlack,
                          ),
                        ),
                      ),
                      if (time != null)
                        Text(Fmt.dateTime(time!),
                            style: AppText.caption.copyWith(fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(status.description, style: AppText.caption),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lets a tester play the back-office role so the full journey can be
/// demonstrated on one device. Removed once the admin dashboard is live.
class _DemoPanel extends StatelessWidget {
  final PickupStatus next;
  final bool busy;
  final VoidCallback onAdvance;
  const _DemoPanel(
      {required this.next, required this.busy, required this.onAdvance});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primaryGreen, width: 1.4),
        color: AppColors.softGreen.withValues(alpha: .4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.science_outlined,
                  size: 18, color: AppColors.darkGreen),
              const SizedBox(width: 6),
              Text('Prototype simulation',
                  style: AppText.label.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Act as the admin / operator to move this request to '
            '"${next.label}". Completing it credits reward points.',
            style: AppText.caption,
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Advance to ${next.label}',
            icon: Icons.fast_forward_rounded,
            loading: busy,
            onPressed: onAdvance,
          ),
        ],
      ),
    );
  }
}
