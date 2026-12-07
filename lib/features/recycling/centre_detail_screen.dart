import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../providers/collection_controller.dart';
import '../../services/maps_service.dart';
import '../../shared/widgets/widgets.dart';

class CentreDetailScreen extends StatelessWidget {
  final String centreId;
  const CentreDetailScreen({super.key, required this.centreId});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CollectionController>();
    final centre = c.centre(centreId);
    if (centre == null) {
      return Scaffold(
        appBar: ecoAppBar(context, 'Centre'),
        body: const EmptyStateWidget(
          icon: Icons.location_off_outlined,
          title: 'Centre not found',
          message: 'It may have been removed.',
        ),
      );
    }
    final maps = context.read<MapsService>();
    final home = MockMapsService.home;

    return Scaffold(
      appBar: ecoAppBar(context, 'Centre Details'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
        children: [
          MapPlaceholder(
            height: 200,
            userLat: home.latitude,
            userLng: home.longitude,
            selectedId: centre.id,
            markers: [
              MapMarker(centre.id, centre.latitude, centre.longitude,
                  centre.name),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(centre.name, style: AppText.h2),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              Pill(centre.isOpenNow ? 'Open now' : 'Closed',
                  background: centre.isOpenNow
                      ? AppColors.softGreen
                      : AppColors.softDanger,
                  foreground: centre.isOpenNow
                      ? AppColors.darkGreen
                      : AppColors.danger),
              Pill('${centre.rating} rating', icon: Icons.star_rounded),
              Pill('${centre.distanceKm.toStringAsFixed(1)} km away',
                  background: AppColors.offWhite,
                  icon: Icons.near_me_outlined),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              children: [
                InfoRow(
                    icon: Icons.place_outlined,
                    label: 'Address',
                    value: centre.address),
                InfoRow(
                    icon: Icons.schedule_rounded,
                    label: 'Opening hours',
                    value: centre.openingHours),
                InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: centre.phone,
                  trailing: IconButton(
                    tooltip: 'Copy number',
                    icon: const Icon(Icons.copy_rounded,
                        size: 18, color: AppColors.grey),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: centre.phone));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Phone number copied')),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Accepted materials', style: AppText.h3),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final id in centre.acceptedCategoryIds)
                ActionChip(
                  avatar: Icon(c.category(id).icon,
                      size: 18, color: AppColors.darkGreen),
                  label: Text(c.category(id).name),
                  onPressed: () => context.push(AppRoutes.category(id)),
                ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Book Pickup',
                  onPressed: () => context.push(AppRoutes.book()),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: PrimaryButton(
                  label: 'Directions',
                  icon: Icons.directions_rounded,
                  onPressed: () {
                    final uri = maps.directionsUri(
                        LatLngPoint(centre.latitude, centre.longitude));
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Directions'),
                        content: Text(
                          'Turn-by-turn directions open in Google Maps once '
                          'the Maps Platform is connected (Phase 2).\n\n$uri',
                          style: AppText.body,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Clipboard.setData(
                                  ClipboardData(text: uri.toString()));
                              Navigator.pop(ctx);
                            },
                            child: const Text('Copy link'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
