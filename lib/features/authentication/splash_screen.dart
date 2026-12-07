import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';
import '../../models/user_model.dart';
import '../../providers/auth_controller.dart';
import '../../shared/widgets/widgets.dart';

class SplashScreen extends StatefulWidget {
  /// Location requested before the session was restored, if any.
  final String? from;
  const SplashScreen({super.key, this.from});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final auth = context.read<AuthController>();
    await Future.wait([
      auth.bootstrap(),
      Future.delayed(const Duration(milliseconds: 2000)),
    ]);
    if (!mounted) return;
    final user = auth.user;
    final resume = widget.from;
    if (user == null) {
      context.go(AppRoutes.welcome);
    } else if (resume != null && resume != AppRoutes.splash) {
      // The router redirect still applies role checks to this location.
      context.go(resume);
    } else {
      context.go(user.role == UserRole.operator
          ? AppRoutes.operatorHome
          : AppRoutes.home);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            children: [
              const Spacer(flex: 2),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.85, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutBack,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: const EcoIllustration(size: 230),
              ),
              const SizedBox(height: AppSpacing.xxxl),
              const EcoLogo(size: 48),
              const SizedBox(height: AppSpacing.md),
              Text(AppConstants.tagline,
                  style: AppText.bodyMuted, textAlign: TextAlign.center),
              const Spacer(flex: 2),
              _LoadingDots(animation: _anim),
              const SizedBox(height: AppSpacing.xxl),
              Text(AppConstants.fullTitle,
                  style: AppText.caption, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingDots extends AnimatedWidget {
  const _LoadingDots({required Animation<double> animation})
      : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final phase = (t - i * 0.18) % 1.0;
        final lift = max(0.0, sin(phase * pi * 2)) * 8;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Transform.translate(
            offset: Offset(0, -lift),
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: i == 1 ? AppColors.warmYellow : AppColors.darkGreen,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      }),
    );
  }
}
