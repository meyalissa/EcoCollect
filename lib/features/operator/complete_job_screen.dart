import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/pickup_request_model.dart';
import '../../providers/collection_controller.dart';
import '../../shared/utils/image_pick.dart';
import '../../shared/widgets/widgets.dart';

/// Collection completion: weigh, photograph, submit.
class CompleteJobScreen extends StatefulWidget {
  final String jobId;
  const CompleteJobScreen({super.key, required this.jobId});

  @override
  State<CompleteJobScreen> createState() => _CompleteJobScreenState();
}

class _CompleteJobScreenState extends State<CompleteJobScreen> {
  final _form = GlobalKey<FormState>();
  final Map<String, TextEditingController> _weights = {};
  String? _photo;
  bool _confirmed = false;

  /// Prefills weights from the estimates once the job is available (it may
  /// still be loading when the screen opens from a deep link).
  void _ensureWeights(PickupRequest job) {
    for (final i in job.items) {
      _weights.putIfAbsent(
        i.categoryId,
        () => TextEditingController(text: i.estimatedKg.toStringAsFixed(1)),
      );
    }
  }

  @override
  void dispose() {
    for (final c in _weights.values) {
      c.dispose();
    }
    super.dispose();
  }

  double get _total => _weights.values
      .fold(0, (s, c) => s + (double.tryParse(c.text.trim()) ?? 0));

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!_confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Confirm the materials were collected.')));
      return;
    }
    if (_photo == null) {
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('No verification photo'),
          content: Text(
              'A photo helps the admin verify this collection faster. '
              'Submit without one?',
              style: AppText.body),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Add photo')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Submit anyway')),
          ],
        ),
      );
      if (go != true) return;
    }
    if (!mounted) return;
    await context
        .read<CollectionController>()
        .markCollected(widget.jobId, actualKg: _total, localPhoto: _photo);
    if (mounted) context.pushReplacement(AppRoutes.jobDone(widget.jobId));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CollectionController>();
    final job = c.byId(widget.jobId);
    if (job == null) {
      return Scaffold(
        appBar: ecoAppBar(context, 'Complete Collection'),
        body: c.isLoading
            ? const LoadingWidget()
            : const EmptyStateWidget(
                icon: Icons.search_off_rounded,
                title: 'Job not found',
                message: 'It may have been reassigned.',
              ),
      );
    }
    _ensureWeights(job);

    return Scaffold(
      appBar: ecoAppBar(context, 'Complete Collection'),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
          children: [
            Text('${job.id} · ${job.memberName}', style: AppText.caption),
            const SizedBox(height: AppSpacing.xs),
            Text('Weigh each material', style: AppText.h2),
            const SizedBox(height: AppSpacing.lg),
            for (final item in job.items) ...[
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    CategoryThumb(
                        category: c.category(item.categoryId), size: 44),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.category(item.categoryId).name,
                              style: AppText.label
                                  .copyWith(fontWeight: FontWeight.w600)),
                          Text('Estimated ${Fmt.kg(item.estimatedKg)}',
                              style: AppText.caption),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 108,
                      child: TextFormField(
                        controller: _weights[item.categoryId],
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}')),
                        ],
                        textAlign: TextAlign.end,
                        validator: Validators.weight,
                        onChanged: (_) => setState(() {}),
                        style: AppText.label
                            .copyWith(fontWeight: FontWeight.w600),
                        decoration: const InputDecoration(
                          suffixText: 'kg',
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              color: AppColors.forestBlack,
              borderColor: AppColors.forestBlack,
              child: Row(
                children: [
                  Expanded(
                    child: Text('Total collected',
                        style: AppText.body.copyWith(color: AppColors.grey)),
                  ),
                  Text(Fmt.kg(_total),
                      style: AppText.h2.copyWith(color: AppColors.white)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Verification photo', style: AppText.h3),
            const SizedBox(height: AppSpacing.xs),
            Text('Photograph the materials on the scale or in the truck.',
                style: AppText.caption),
            const SizedBox(height: AppSpacing.md),
            AspectRatio(
              aspectRatio: 16 / 10,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                onTap: () async {
                  final p = await pickImages(context, multiple: false);
                  if (p.isNotEmpty) setState(() => _photo = p.first);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.softGreen,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.primaryGreen),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _photo != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            LocalImage(_photo!),
                            Positioned(
                              right: 10,
                              bottom: 10,
                              child: Pill('Tap to retake',
                                  background: AppColors.white,
                                  icon: Icons.refresh_rounded),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_a_photo_outlined,
                                size: 36, color: AppColors.darkGreen),
                            const SizedBox(height: AppSpacing.sm),
                            Text('Upload verification photo',
                                style: AppText.label
                                    .copyWith(color: AppColors.darkGreen)),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            CheckboxListTile(
              value: _confirmed,
              onChanged: (v) => setState(() => _confirmed = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text(
                'I confirm these materials were collected from the customer.',
                style: AppText.body,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
          child: PrimaryButton(
            label: 'Submit Collection',
            icon: Icons.check_rounded,
            loading: c.isBusy,
            onPressed: _submit,
          ),
        ),
      ),
    );
  }
}
