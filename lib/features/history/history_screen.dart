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
import '../../shared/widgets/widgets.dart';
import '../dashboard/member_shell.dart';

enum _StatusFilter { all, active, completed, rejected }

enum _DateFilter {
  all('All time'),
  week('Last 7 days'),
  month('Last 30 days'),
  quarter('Last 90 days'),
  custom('Custom range');

  final String label;
  const _DateFilter(this.label);
}

/// Collection tab: recycling history with status and date filters (Screen 13).
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _StatusFilter _status = _StatusFilter.all;
  _DateFilter _date = _DateFilter.all;
  DateTimeRange? _range;

  bool _matchStatus(PickupRequest p) => switch (_status) {
        _StatusFilter.all => true,
        _StatusFilter.active => p.status.isActive,
        _StatusFilter.completed => p.status == PickupStatus.completed,
        _StatusFilter.rejected => p.status == PickupStatus.rejected,
      };

  bool _matchDate(PickupRequest p) {
    final now = DateTime.now();
    final d = p.scheduledDate;
    return switch (_date) {
      _DateFilter.all => true,
      _DateFilter.week => d.isAfter(now.subtract(const Duration(days: 7))),
      _DateFilter.month => d.isAfter(now.subtract(const Duration(days: 30))),
      _DateFilter.quarter => d.isAfter(now.subtract(const Duration(days: 90))),
      _DateFilter.custom => _range == null ||
          (!d.isBefore(_range!.start) &&
              d.isBefore(_range!.end.add(const Duration(days: 1)))),
    };
  }

  Future<void> _pickDate() async {
    final choice = await showModalBottomSheet<_DateFilter>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Filter by date', style: AppText.h3),
              const SizedBox(height: AppSpacing.sm),
              for (final f in _DateFilter.values)
                ListTile(
                  title: Text(f.label, style: AppText.body),
                  trailing: f == _date
                      ? const Icon(Icons.check_rounded,
                          color: AppColors.darkGreen)
                      : null,
                  onTap: () => Navigator.pop(ctx, f),
                ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == _DateFilter.custom) {
      final now = DateTime.now();
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(now.year - 2),
        lastDate: DateTime(now.year + 1),
        initialDateRange: _range,
      );
      if (range == null) return;
      setState(() {
        _date = choice;
        _range = range;
      });
    } else {
      setState(() => _date = choice);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user!;
    final c = context.watch<CollectionController>();
    final all = c.forMember(user.id);
    final list = all.where((p) => _matchStatus(p) && _matchDate(p)).toList();
    final count = {
      _StatusFilter.all: all.length,
      _StatusFilter.active: all.where((p) => p.status.isActive).length,
      _StatusFilter.completed:
          all.where((p) => p.status == PickupStatus.completed).length,
      _StatusFilter.rejected:
          all.where((p) => p.status == PickupStatus.rejected).length,
    };
    final dateLabel = _date == _DateFilter.custom && _range != null
        ? '${Fmt.shortDate(_range!.start)} – ${Fmt.shortDate(_range!.end)}'
        : _date.label;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page, AppSpacing.md, AppSpacing.page, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('My Collections', style: AppText.h1),
                        Text('Track requests and recycling history',
                            style: AppText.bodyMuted),
                      ],
                    ),
                  ),
                  FloatingActionButton.small(
                    heroTag: 'book',
                    elevation: 0,
                    backgroundColor: AppColors.darkGreen,
                    foregroundColor: AppColors.white,
                    onPressed: () => context.push(AppRoutes.book()),
                    child: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 40,
              child: ListView(
                padding: AppSpacing.pagePadding,
                scrollDirection: Axis.horizontal,
                children: [
                  for (final f in _StatusFilter.values) ...[
                    ChoiceChip(
                      label: Text(
                          '${f.name[0].toUpperCase()}${f.name.substring(1)} (${count[f]})'),
                      selected: _status == f,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _status = f),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page, AppSpacing.sm, AppSpacing.page, 0),
              child: Row(
                children: [
                  Text('${list.length} records', style: AppText.caption),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _pickDate,
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.darkGreen),
                    icon: const Icon(Icons.calendar_month_outlined, size: 18),
                    label: Text(dateLabel,
                        style: AppText.label
                            .copyWith(color: AppColors.darkGreen)),
                  ),
                  if (_date != _DateFilter.all)
                    IconButton(
                      tooltip: 'Clear date filter',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => setState(() {
                        _date = _DateFilter.all;
                        _range = null;
                      }),
                    ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.darkGreen,
                onRefresh: c.load,
                child: list.isEmpty
                    ? ListView(children: [
                        EmptyStateWidget(
                          icon: Icons.inbox_outlined,
                          title: 'No collections found',
                          message: all.isEmpty
                              ? 'Your recycling history will appear here.'
                              : 'Try another status or date range.',
                          actionLabel: all.isEmpty ? 'Book a collection' : null,
                          onAction: () => context.push(AppRoutes.book()),
                        ),
                      ])
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                            AppSpacing.sm, AppSpacing.page, kNavClearance),
                        itemCount: list.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (_, i) {
                          final r = list[i];
                          return CollectionRequestCard(
                            request: r,
                            primaryCategory:
                                c.category(r.items.first.categoryId),
                            categoryNames: c.categoryNames(r),
                            onTap: () => context.push(AppRoutes.track(r.id)),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
