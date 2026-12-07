import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../providers/collection_controller.dart';
import '../../shared/widgets/widgets.dart';

class JobDoneScreen extends StatelessWidget {
  final String jobId;
  const JobDoneScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CollectionController>();
    final job = c.byId(jobId);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.xxl),
              const EcoIllustration(
                  size: 200, kind: IllustrationKind.collection),
              const SizedBox(height: AppSpacing.xl),
              Text('Collection submitted',
                  style: AppText.h1, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'The admin team will verify the weight, then the customer '
                'receives their points.',
                style: AppText.bodyMuted,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              if (job != null)
                AppCard(
                  child: Column(
                    children: [
                      InfoRow(
                          icon: Icons.tag_rounded,
                          label: 'Request',
                          value: '${job.id} · ${job.memberName}',
                          trailing: StatusBadge(job.status)),
                      InfoRow(
                          icon: Icons.scale_outlined,
                          label: 'Collected weight',
                          value: Fmt.kg(job.effectiveKg)),
                      InfoRow(
                          icon: Icons.stars_rounded,
                          label: 'Customer points after verification',
                          value:
                              '+${c.estimatePoints(job.items, actualKg: job.effectiveKg)} pts'),
                      InfoRow(
                          icon: Icons.photo_camera_outlined,
                          label: 'Verification photo',
                          value: job.verificationPhotoPath == null
                              ? 'Not provided'
                              : 'Uploaded'),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButton(
                label: 'Back to Jobs',
                onPressed: () => context.go(AppRoutes.operatorJobs),
              ),
              const SizedBox(height: AppSpacing.md),
              SecondaryButton(
                label: 'Today Overview',
                onPressed: () => context.go(AppRoutes.operatorHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
