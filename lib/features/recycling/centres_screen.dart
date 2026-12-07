import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../models/recycling_centre_model.dart';
import '../../providers/collection_controller.dart';
import '../../services/maps_service.dart';
import '../../shared/widgets/widgets.dart';

/// Find recycling centres (Screen 9).
class CentresScreen extends StatefulWidget {
  const CentresScreen({super.key});

  @override
  State<CentresScreen> createState() => _CentresScreenState();
}

class _CentresScreenState extends State<CentresScreen> {
  String _query = '';
  String? _material;
  String? _selectedId;
  bool _openOnly = false;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CollectionController>();
    final q = _query.toLowerCase();
    final list = c.centres.where((x) {
      if (_openOnly && !x.isOpenNow) return false;
      if (_material != null && !x.acceptedCategoryIds.contains(_material)) {
        return false;
      }
      return q.isEmpty ||
          x.name.toLowerCase().contains(q) ||
          x.address.toLowerCase().contains(q);
    }).toList();
    final home = MockMapsService.home;

    return Scaffold(
      appBar: ecoAppBar(context, 'Recycling Centres'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Search by name or area',
              prefixIcon: Icon(Icons.search_rounded, color: AppColors.grey),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          MapPlaceholder(
            height: 230,
            userLat: home.latitude,
            userLng: home.longitude,
            selectedId: _selectedId,
            markers: [
              for (final x in list)
                MapMarker(x.id, x.latitude, x.longitude, x.name),
            ],
            onMarkerTap: (id) => setState(() => _selectedId = id),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                FilterChip(
                  label: const Text('Open now'),
                  selected: _openOnly,
                  showCheckmark: false,
                  onSelected: (v) => setState(() => _openOnly = v),
                ),
                const SizedBox(width: AppSpacing.sm),
                ChoiceChip(
                  label: const Text('All materials'),
                  selected: _material == null,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _material = null),
                ),
                for (final cat in c.categories) ...[
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: Text(cat.name),
                    selected: _material == cat.id,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _material = cat.id),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('${list.length} centres nearby', style: AppText.h3),
          const SizedBox(height: AppSpacing.md),
          if (list.isEmpty)
            const EmptyStateWidget(
              icon: Icons.location_off_outlined,
              title: 'No centres match',
              message: 'Try clearing the filters or another search.',
            ),
          for (final centre in list) ...[
            CentreCard(
              centre: centre,
              selected: centre.id == _selectedId,
              materials: centre.acceptedCategoryIds
                  .map((id) => c.category(id).name)
                  .toList(),
              onTap: () {
                setState(() => _selectedId = centre.id);
                context.push(AppRoutes.centre(centre.id));
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class CentreCard extends StatelessWidget {
  final RecyclingCentre centre;
  final List<String> materials;
  final bool selected;
  final VoidCallback onTap;

  const CentreCard({
    super.key,
    required this.centre,
    required this.materials,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: selected ? AppColors.darkGreen : AppColors.lightBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(centre.name,
                    style:
                        AppText.label.copyWith(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Pill('${centre.distanceKm.toStringAsFixed(1)} km',
                  background: AppColors.softGreen,
                  foreground: AppColors.darkGreen,
                  icon: Icons.near_me_outlined),
            ],
          ),
          const SizedBox(height: 4),
          Text(centre.address,
              style: AppText.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(Icons.schedule_rounded,
                  size: 14,
                  color:
                      centre.isOpenNow ? AppColors.darkGreen : AppColors.danger),
              const SizedBox(width: 4),
              Text(centre.isOpenNow ? 'Open' : 'Closed',
                  style: AppText.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: centre.isOpenNow
                          ? AppColors.darkGreen
                          : AppColors.danger)),
              Expanded(
                child: Text(' · ${centre.openingHours}',
                    style: AppText.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final m in materials)
                Pill(m,
                    background: AppColors.offWhite,
                    foreground: AppColors.forestBlack),
            ],
          ),
        ],
      ),
    );
  }
}
