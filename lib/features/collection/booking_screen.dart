import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/formatters.dart';
import '../../data/mock_data.dart';
import '../../models/pickup_request_model.dart';
import '../../providers/auth_controller.dart';
import '../../providers/collection_controller.dart';
import '../../services/maps_service.dart';
import '../../shared/utils/image_pick.dart';
import '../../shared/widgets/widgets.dart';

/// Five-step collection booking (Screen 8).
class BookingScreen extends StatefulWidget {
  final String? initialCategoryId;
  const BookingScreen({super.key, this.initialCategoryId});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const _titles = [
    'Materials',
    'Photos',
    'Address',
    'Schedule',
    'Review',
  ];

  int _step = 0;
  final Map<String, double> _weights = {};
  final List<String> _photos = [];
  late final _address = TextEditingController(
      text: context.read<AuthController>().user?.address ?? '');
  final _notes = TextEditingController();
  double? _lat;
  double? _lng;
  bool _locating = false;
  DateTime? _date;
  String? _slot;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategoryId != null) {
      _weights[widget.initialCategoryId!] = 2;
    }
  }

  @override
  void dispose() {
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  double get _totalKg => _weights.values.fold(0, (a, b) => a + b);

  List<PickupItem> get _items => _weights.entries
      .where((e) => e.value > 0)
      .map((e) => PickupItem(categoryId: e.key, estimatedKg: e.value))
      .toList();

  String? _validate() {
    switch (_step) {
      case 0:
        if (_items.isEmpty) return 'Select at least one material.';
        if (_totalKg < AppConstants.minPickupKg) {
          return 'Minimum pickup is ${Fmt.kg(AppConstants.minPickupKg)} in total.';
        }
      case 2:
        if (_address.text.trim().length < 10) {
          return 'Enter a complete collection address.';
        }
      case 3:
        if (_date == null || _slot == null) {
          return 'Choose a date and a time slot.';
        }
    }
    return null;
  }

  void _next() {
    final err = _validate();
    if (err != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    if (_step < _titles.length - 1) {
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  void _back() {
    if (_step == 0) {
      context.pop();
    } else {
      setState(() => _step--);
    }
  }

  Future<void> _submit() async {
    final user = context.read<AuthController>().user!;
    final req = await context.read<CollectionController>().submit(
          member: user,
          items: _items,
          localPhotos: _photos,
          address: _address.text.trim(),
          latitude: _lat,
          longitude: _lng,
          date: _date!,
          timeSlot: _slot!,
          notes: _notes.text.trim(),
        );
    if (!mounted) return;
    context.pushReplacement(AppRoutes.bookingSuccess(req.id));
  }

  Future<void> _useLocation() async {
    setState(() => _locating = true);
    final maps = context.read<MapsService>();
    final p = await maps.getCurrentLocation();
    final addr = await maps.reverseGeocode(p);
    if (!mounted) return;
    setState(() {
      _locating = false;
      _lat = p.latitude;
      _lng = p.longitude;
      if (_address.text.trim().isEmpty) _address.text = addr;
    });
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<CollectionController>().isBusy;
    final last = _step == _titles.length - 1;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: ecoAppBar(context, 'Book Collection'),
        body: Column(
          children: [
            _StepIndicator(step: _step, titles: _titles),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: switch (_step) {
                    0 => _materialsStep(),
                    1 => _photosStep(),
                    2 => _addressStep(),
                    3 => _scheduleStep(),
                    _ => _reviewStep(),
                  },
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.md),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.lightBorder)),
            ),
            child: Row(
              children: [
                if (_step > 0) ...[
                  Expanded(
                    flex: 2,
                    child: SecondaryButton(label: 'Back', onPressed: _back),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  flex: 3,
                  child: PrimaryButton(
                    label: last ? 'Submit Request' : 'Continue',
                    icon: last ? Icons.check_rounded : Icons.arrow_forward_rounded,
                    loading: busy,
                    onPressed: _next,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------ step 1
  Widget _materialsStep() {
    final c = context.watch<CollectionController>();
    final pts = c.estimatePoints(_items);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text('What are you recycling?', style: AppText.h2),
        const SizedBox(height: AppSpacing.xs),
        Text('Select one or more materials and estimate the weight.',
            style: AppText.bodyMuted),
        const SizedBox(height: AppSpacing.lg),
        for (final cat in c.categories) ...[
          _MaterialTile(
            name: cat.name,
            subtitle: '${cat.pointsPerKg} pts/kg',
            thumb: CategoryThumb(category: cat, size: 46),
            weight: _weights[cat.id],
            onToggle: () => setState(() {
              _weights.containsKey(cat.id)
                  ? _weights.remove(cat.id)
                  : _weights[cat.id] = 1;
            }),
            onChanged: (v) => setState(() => _weights[cat.id] = v),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.sm),
        _EstimateBar(kg: _totalKg, points: pts),
      ],
    );
  }

  // ------------------------------------------------------------ step 2
  Widget _photosStep() {
    final full = _photos.length >= AppConstants.maxPhotos;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text('Add photos', style: AppText.h2),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Photos help our team verify your materials faster. '
          'Up to ${AppConstants.maxPhotos} images (optional).',
          style: AppText.bodyMuted,
        ),
        const SizedBox(height: AppSpacing.lg),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
          children: [
            for (var i = 0; i < _photos.length; i++)
              Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: LocalImage(_photos[i]),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () => setState(() => _photos.removeAt(i)),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.forestBlack,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded,
                            size: 14, color: AppColors.white),
                      ),
                    ),
                  ),
                ],
              ),
            if (!full)
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () async {
                  final picked = await pickImages(context,
                      limit: AppConstants.maxPhotos - _photos.length);
                  if (picked.isNotEmpty) {
                    setState(() => _photos.addAll(picked));
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.softGreen,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.primaryGreen),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_a_photo_outlined,
                          color: AppColors.darkGreen),
                      const SizedBox(height: 6),
                      Text('Add photo',
                          style: AppText.caption
                              .copyWith(color: AppColors.darkGreen)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          color: AppColors.offWhite,
          child: Row(
            children: [
              const Icon(Icons.cloud_upload_outlined,
                  color: AppColors.darkGreen),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Photos are uploaded securely to cloud storage when you '
                  'submit the request.',
                  style: AppText.caption,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ step 3
  Widget _addressStep() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text('Collection address', style: AppText.h2),
        const SizedBox(height: AppSpacing.xs),
        Text('Where should the operator pick up your recyclables?',
            style: AppText.bodyMuted),
        const SizedBox(height: AppSpacing.lg),
        MapPlaceholder(height: 180, pinMode: true),
        const SizedBox(height: AppSpacing.md),
        SecondaryButton(
          label: _locating ? 'Locating…' : 'Use my current location',
          icon: Icons.my_location_rounded,
          onPressed: _locating ? null : _useLocation,
        ),
        const SizedBox(height: AppSpacing.lg),
        CustomTextField(
          label: 'Full address',
          hint: 'House no., street, area, postcode',
          controller: _address,
          prefixIcon: Icons.home_outlined,
          maxLines: 3,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: _ReadOnlyField(
                  label: 'Latitude', value: _lat?.toStringAsFixed(5)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _ReadOnlyField(
                  label: 'Longitude', value: _lng?.toStringAsFixed(5)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        CustomTextField(
          label: 'Notes for the operator (optional)',
          hint: 'e.g. Bags are at the front gate',
          controller: _notes,
          prefixIcon: Icons.sticky_note_2_outlined,
          maxLines: 2,
        ),
      ],
    );
  }

  // ------------------------------------------------------------ step 4
  Widget _scheduleStep() {
    final today = DateTime.now();
    final dates = <DateTime>[];
    for (var i = 1; dates.length < 12; i++) {
      final d = DateTime(today.year, today.month, today.day + i);
      if (d.weekday != DateTime.sunday) dates.add(d);
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text('Pick a schedule', style: AppText.h2),
        const SizedBox(height: AppSpacing.xs),
        Text('Collections run Monday to Saturday.', style: AppText.bodyMuted),
        const SizedBox(height: AppSpacing.lg),
        Text('Date', style: AppText.label),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 86,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: dates.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (_, i) {
              final d = dates[i];
              final sel = _date != null && Fmt.sameDay(_date!, d);
              return GestureDetector(
                onTap: () => setState(() => _date = d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 64,
                  decoration: BoxDecoration(
                    color: sel ? AppColors.darkGreen : AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                        color:
                            sel ? AppColors.darkGreen : AppColors.lightBorder),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(DateFormat('EEE').format(d),
                          style: AppText.caption.copyWith(
                              color: sel
                                  ? AppColors.primaryGreen
                                  : AppColors.grey)),
                      Text('${d.day}',
                          style: AppText.h2.copyWith(
                              color: sel
                                  ? AppColors.white
                                  : AppColors.forestBlack)),
                      Text(DateFormat('MMM').format(d),
                          style: AppText.caption.copyWith(
                              color: sel
                                  ? AppColors.primaryGreen
                                  : AppColors.grey)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Time slot', style: AppText.label),
        const SizedBox(height: AppSpacing.sm),
        for (final slot in MockData.timeSlots) ...[
          _SlotTile(
            slot: slot,
            selected: slot == _slot,
            onTap: () => setState(() => _slot = slot),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }

  // ------------------------------------------------------------ step 5
  Widget _reviewStep() {
    final c = context.watch<CollectionController>();
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text('Review your request', style: AppText.h2),
        const SizedBox(height: AppSpacing.xs),
        Text('Check everything before submitting.', style: AppText.bodyMuted),
        const SizedBox(height: AppSpacing.lg),
        _ReviewSection(
          title: 'Materials',
          onEdit: () => setState(() => _step = 0),
          child: Column(
            children: [
              for (final item in _items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      CategoryThumb(
                          category: c.category(item.categoryId), size: 34),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(c.category(item.categoryId).name,
                            style: AppText.label),
                      ),
                      Text(Fmt.kg(item.estimatedKg),
                          style: AppText.label
                              .copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        _ReviewSection(
          title: 'Photos',
          onEdit: () => setState(() => _step = 1),
          child: _photos.isEmpty
              ? Text('No photos added', style: AppText.caption)
              : SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _photos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (_, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                          width: 56, child: LocalImage(_photos[i])),
                    ),
                  ),
                ),
        ),
        _ReviewSection(
          title: 'Address',
          onEdit: () => setState(() => _step = 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_address.text.trim(), style: AppText.body),
              if (_lat != null)
                Text('${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}',
                    style: AppText.caption),
              if (_notes.text.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('Note: ${_notes.text.trim()}', style: AppText.caption),
              ],
            ],
          ),
        ),
        _ReviewSection(
          title: 'Schedule',
          onEdit: () => setState(() => _step = 3),
          child: Text('${Fmt.dayDate(_date!)}\n$_slot', style: AppText.body),
        ),
        const SizedBox(height: AppSpacing.sm),
        _EstimateBar(kg: _totalKg, points: c.estimatePoints(_items)),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Final points are based on the weight verified by our operator.',
          style: AppText.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- pieces
class _StepIndicator extends StatelessWidget {
  final int step;
  final List<String> titles;
  const _StepIndicator({required this.step, required this.titles});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.page, AppSpacing.xs, AppSpacing.page, AppSpacing.sm),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < titles.length; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: 6,
                    decoration: BoxDecoration(
                      color: i <= step
                          ? AppColors.darkGreen
                          : AppColors.lightBorder,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                if (i < titles.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text('Step ${step + 1} of ${titles.length}',
                  style: AppText.caption),
              const Spacer(),
              Text(titles[step],
                  style: AppText.caption.copyWith(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MaterialTile extends StatelessWidget {
  final String name;
  final String subtitle;
  final Widget thumb;
  final double? weight;
  final VoidCallback onToggle;
  final ValueChanged<double> onChanged;

  const _MaterialTile({
    required this.name,
    required this.subtitle,
    required this.thumb,
    required this.weight,
    required this.onToggle,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = weight != null;
    return AppCard(
      onTap: onToggle,
      padding: const EdgeInsets.all(AppSpacing.md),
      borderColor: selected ? AppColors.darkGreen : AppColors.lightBorder,
      child: Column(
        children: [
          Row(
            children: [
              thumb,
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: AppText.label
                            .copyWith(fontWeight: FontWeight.w600)),
                    Text(subtitle, style: AppText.caption),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? AppColors.darkGreen : AppColors.lightBorder,
              ),
            ],
          ),
          if (selected) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Text('Estimated weight', style: AppText.caption),
                const Spacer(),
                _RoundBtn(
                  icon: Icons.remove_rounded,
                  onTap: weight! > 0.5 ? () => onChanged(weight! - 0.5) : null,
                ),
                SizedBox(
                  width: 72,
                  child: Text(Fmt.kg(weight!),
                      textAlign: TextAlign.center,
                      style: AppText.label
                          .copyWith(fontWeight: FontWeight.w600)),
                ),
                _RoundBtn(
                  icon: Icons.add_rounded,
                  onTap: weight! < 100 ? () => onChanged(weight! + 0.5) : null,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _RoundBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null ? AppColors.offWhite : AppColors.softGreen,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon,
              size: 18,
              color: onTap == null ? AppColors.grey : AppColors.darkGreen),
        ),
      ),
    );
  }
}

class _EstimateBar extends StatelessWidget {
  final double kg;
  final int points;
  const _EstimateBar({required this.kg, required this.points});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.forestBlack,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Estimated weight',
                    style: AppText.caption.copyWith(color: AppColors.grey)),
                Text(Fmt.kg(kg),
                    style: AppText.h2.copyWith(color: AppColors.white)),
              ],
            ),
          ),
          Container(width: 1, height: 36, color: AppColors.grey),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Estimated points',
                    style: AppText.caption.copyWith(color: AppColors.grey)),
                Text('+${Fmt.points(points)}',
                    style: AppText.h2.copyWith(color: AppColors.warmYellow)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final String? value;
  const _ReadOnlyField({required this.label, this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.offWhite,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.lightBorder),
          ),
          child: Text(value ?? 'Not set',
              style: value == null ? AppText.bodyMuted : AppText.body),
        ),
      ],
    );
  }
}

class _SlotTile extends StatelessWidget {
  final String slot;
  final bool selected;
  final VoidCallback onTap;
  const _SlotTile(
      {required this.slot, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      color: selected ? AppColors.softGreen : AppColors.white,
      borderColor: selected ? AppColors.darkGreen : AppColors.lightBorder,
      child: Row(
        children: [
          Icon(Icons.schedule_rounded,
              color: selected ? AppColors.darkGreen : AppColors.grey),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(slot, style: AppText.label)),
          if (selected)
            const Icon(Icons.check_circle_rounded, color: AppColors.darkGreen),
        ],
      ),
    );
  }
}

class _ReviewSection extends StatelessWidget {
  final String title;
  final VoidCallback onEdit;
  final Widget child;
  const _ReviewSection(
      {required this.title, required this.onEdit, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: AppText.h3)),
                GestureDetector(
                  onTap: onEdit,
                  child: Text('Edit',
                      style: AppText.label
                          .copyWith(color: AppColors.darkGreen)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            child,
          ],
        ),
      ),
    );
  }
}
