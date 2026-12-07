import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../models/recycling_category_model.dart';
import '../../providers/collection_controller.dart';
import '../../shared/utils/image_pick.dart';
import '../../shared/widgets/widgets.dart';

/// Scan recyclables: pick a photo and get a (simulated) material suggestion.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  String? _photo;
  bool _analysing = false;
  RecyclingCategory? _result;
  int _confidence = 0;

  Future<void> _capture({bool sample = false}) async {
    String? path;
    if (!sample) {
      final paths = await pickImages(context, multiple: false);
      if (paths.isEmpty) return;
      path = paths.first;
    }
    setState(() {
      _photo = path;
      _analysing = true;
      _result = null;
    });
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    final cats = context.read<CollectionController>().categories;
    // Deterministic pseudo-classification until an ML model is connected.
    final seed = (path ?? 'sample').hashCode.abs();
    setState(() {
      _analysing = false;
      _result = cats[seed % cats.length];
      _confidence = 82 + seed % 15;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<CollectionController>().categories;
    return Scaffold(
      appBar: ecoAppBar(context, 'Scan Recyclables'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
        children: [
          _Viewfinder(photo: _photo, analysing: _analysing),
          const SizedBox(height: AppSpacing.lg),
          if (_result == null && !_analysing) ...[
            Text('Identify your item', style: AppText.h2),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Take a photo of a recyclable and we will suggest its '
              'category and how many points it earns.',
              style: AppText.bodyMuted,
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Take or Choose Photo',
              icon: Icons.photo_camera_outlined,
              onPressed: _capture,
            ),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              label: 'Try with a sample item',
              onPressed: () => _capture(sample: true),
            ),
          ],
          if (_analysing)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.lg),
              child: LoadingWidget(message: 'Analysing material…'),
            ),
          if (_result != null) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CategoryThumb(category: _result!, size: 56),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Looks like', style: AppText.caption),
                            Text(_result!.name, style: AppText.h2),
                          ],
                        ),
                      ),
                      Pill('$_confidence% match',
                          background: AppColors.softGreen,
                          foreground: AppColors.darkGreen),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(_result!.shortDescription, style: AppText.bodyMuted),
                  const SizedBox(height: AppSpacing.md),
                  Pill('Earns ${_result!.pointsPerKg} pts per kg',
                      icon: Icons.stars_rounded),
                  const SizedBox(height: AppSpacing.md),
                  Text('Tip: ${_result!.preparation.first}',
                      style: AppText.body),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Not right? Choose the material', style: AppText.label),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final cat in cats)
                  ChoiceChip(
                    label: Text(cat.name),
                    selected: cat.id == _result!.id,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _result = cat;
                      _confidence = 100;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Book ${_result!.name} Collection',
              icon: Icons.arrow_forward_rounded,
              onPressed: () =>
                  context.push(AppRoutes.book(categoryId: _result!.id)),
            ),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              label: 'Scan another item',
              icon: Icons.refresh_rounded,
              onPressed: () => setState(() {
                _photo = null;
                _result = null;
              }),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Phase 1 uses a simulated classifier. Image recognition can be '
              'added later without changing this screen.',
              style: AppText.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _Viewfinder extends StatelessWidget {
  final String? photo;
  final bool analysing;
  const _Viewfinder({this.photo, required this.analysing});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.15,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: AppColors.forestBlack),
            if (photo != null)
              Opacity(opacity: analysing ? .6 : 1, child: LocalImage(photo!))
            else
              Center(
                child: Icon(Icons.recycling_rounded,
                    size: 90,
                    color: AppColors.primaryGreen.withValues(alpha: .25)),
              ),
            const Padding(
              padding: EdgeInsets.all(28),
              child: CustomPaint(painter: _CornerPainter()),
            ),
            if (analysing)
              const Align(
                alignment: Alignment.center,
                child: _ScanLine(),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScanLine extends StatefulWidget {
  const _ScanLine();
  @override
  State<_ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<_ScanLine>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => FractionallySizedBox(
        widthFactor: .8,
        child: Transform.translate(
          offset: Offset(0, (_c.value - .5) * 200),
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.primaryGreen,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGreen.withValues(alpha: .6),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = AppColors.primaryGreen
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const l = 30.0;
    for (final (o, dx, dy) in [
      (Offset.zero, 1.0, 1.0),
      (Offset(s.width, 0), -1.0, 1.0),
      (Offset(0, s.height), 1.0, -1.0),
      (Offset(s.width, s.height), -1.0, -1.0),
    ]) {
      canvas.drawLine(o, o + Offset(l * dx, 0), p);
      canvas.drawLine(o, o + Offset(0, l * dy), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
