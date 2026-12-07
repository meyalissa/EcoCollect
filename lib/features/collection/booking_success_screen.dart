import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../providers/collection_controller.dart';
import '../../shared/widgets/widgets.dart';

class BookingSuccessScreen extends StatelessWidget {
  final String requestId;
  const BookingSuccessScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CollectionController>();
    final r = c.byId(requestId);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.xxl),
              const EcoIllustration(size: 200, kind: IllustrationKind.success),
              const SizedBox(height: AppSpacing.xl),
              Text('Request submitted!',
                  style: AppText.h1, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              Text(
                "We'll review your request and notify you once an operator "
                'is assigned.',
                style: AppText.bodyMuted,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              if (r != null)
                AppCard(
                  child: Column(
                    children: [
                      InfoRow(
                          icon: Icons.tag_rounded,
                          label: 'Request ID',
                          value: r.id,
                          trailing: StatusBadge(r.status)),
                      InfoRow(
                          icon: Icons.recycling_rounded,
                          label: 'Materials',
                          value:
                              '${c.categoryNames(r)} · ${Fmt.kg(r.estimatedKg)}'),
                      InfoRow(
                          icon: Icons.event_outlined,
                          label: 'Schedule',
                          value:
                              '${Fmt.dayDate(r.scheduledDate)}, ${r.timeSlot}'),
                      InfoRow(
                          icon: Icons.stars_rounded,
                          label: 'Estimated points',
                          value: '+${c.estimatePoints(r.items)} pts'),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButton(
                label: 'Track Request',
                icon: Icons.arrow_forward_rounded,
                onPressed: () =>
                    context.pushReplacement(AppRoutes.track(requestId)),
              ),
              const SizedBox(height: AppSpacing.md),
              SecondaryButton(
                label: 'Back to Home',
                onPressed: () => context.go(AppRoutes.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
