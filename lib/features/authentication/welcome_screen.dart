import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../shared/widgets/widgets.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _page = PageController();
  int _index = 0;

  static const _slides = [
    (
      IllustrationKind.recycle,
      'Recycle smarter,\nright from home',
      'Book a doorstep collection for plastic, paper, glass, metal and e-waste in under a minute.',
    ),
    (
      IllustrationKind.collection,
      'Track every pickup\nin real time',
      'Follow your request from approval to verification and know exactly when your operator arrives.',
    ),
    (
      IllustrationKind.rewards,
      'Earn points,\nredeem rewards',
      'Every verified kilogram earns points you can swap for vouchers and eco-friendly products.',
    ),
  ];

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page, AppSpacing.md, AppSpacing.sm, 0),
              child: Row(
                children: [
                  const EcoLogo(size: 36),
                  const Spacer(),
                  if (!last)
                    TextButton(
                      onPressed: () => _page.animateToPage(
                        _slides.length - 1,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                      ),
                      child: Text('Skip',
                          style: AppText.label
                              .copyWith(color: AppColors.grey)),
                    ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _page,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) {
                  final (kind, title, body) = _slides[i];
                  return LayoutBuilder(builder: (context, box) {
                    final art = (box.maxHeight * 0.55).clamp(160.0, 290.0);
                    return SingleChildScrollView(
                      padding: AppSpacing.pagePadding,
                      child: ConstrainedBox(
                        constraints:
                            BoxConstraints(minHeight: box.maxHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            EcoIllustration(size: art, kind: kind),
                            const SizedBox(height: AppSpacing.xxl),
                            Text(title,
                                style: AppText.h1,
                                textAlign: TextAlign.center),
                            const SizedBox(height: AppSpacing.md),
                            Text(body,
                                style: AppText.bodyMuted,
                                textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    );
                  });
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final active = i == _index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 26 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active ? AppColors.darkGreen : AppColors.lightBorder,
                    borderRadius: BorderRadius.circular(100),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page,
                  AppSpacing.xxl, AppSpacing.page, AppSpacing.lg),
              child: Column(
                children: [
                  PrimaryButton(
                    label: last ? 'Get Started' : 'Next',
                    icon: Icons.arrow_forward_rounded,
                    onPressed: () => last
                        ? context.push(AppRoutes.register)
                        : _page.nextPage(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOut),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(
                    label: 'I already have an account',
                    onPressed: () => context.push(AppRoutes.login),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
