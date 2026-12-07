import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../models/pickup_request_model.dart';
import '../../providers/auth_controller.dart';
import '../../providers/collection_controller.dart';
import '../../shared/widgets/widgets.dart';
import '../dashboard/member_shell.dart';

enum _JobFilter { toCollect, collected, completed, all }

/// Assigned collections list for operators.
class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  _JobFilter _filter = _JobFilter.toCollect;
  String _query = '';

  static String _label(_JobFilter f) => switch (f) {
        _JobFilter.toCollect => 'To collect',
        _JobFilter.collected => 'Awaiting verification',
        _JobFilter.completed => 'Completed',
        _JobFilter.all => 'All',
      };

  static bool _matches(_JobFilter f, PickupRequest p) => switch (f) {
        _JobFilter.toCollect => p.status == PickupStatus.assigned,
        _JobFilter.collected => p.status == PickupStatus.collected ||
            p.status == PickupStatus.verified,
        _JobFilter.completed => p.status == PickupStatus.completed,
        _JobFilter.all => true,
      };

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user!;
    final c = context.watch<CollectionController>();
    final q = _query.toLowerCase();
    final jobs = c.forOperator(user.id);
    final list = jobs
        .where((p) => _matches(_filter, p))
        .where((p) =>
            q.isEmpty ||
            p.id.toLowerCase().contains(q) ||
            p.memberName.toLowerCase().contains(q) ||
            p.address.toLowerCase().contains(q))
        .toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Assigned Collections', style: AppText.h1),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: const InputDecoration(
                      hintText: 'Search ID, customer or area',
                      prefixIcon:
                          Icon(Icons.search_rounded, color: AppColors.grey),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 40,
              child: ListView(
                padding: AppSpacing.pagePadding,
                scrollDirection: Axis.horizontal,
                children: [
                  for (final f in _JobFilter.values) ...[
                    ChoiceChip(
                      label: Text(
                          '${_label(f)} (${jobs.where((p) => _matches(f, p)).length})'),
                      selected: _filter == f,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: list.isEmpty
                  ? const EmptyStateWidget(
                      icon: Icons.assignment_turned_in_outlined,
                      title: 'Nothing here',
                      message: 'No jobs match this filter.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                          AppSpacing.sm, AppSpacing.page, kNavClearance),
                      itemCount: list.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (_, i) {
                        final j = list[i];
                        return CollectionRequestCard(
                          request: j,
                          operatorView: true,
                          primaryCategory:
                              c.category(j.items.first.categoryId),
                          categoryNames: c.categoryNames(j),
                          onTap: () => context.push(AppRoutes.job(j.id)),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
