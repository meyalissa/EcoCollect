import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/authentication/login_screen.dart';
import '../../features/authentication/register_screen.dart';
import '../../features/authentication/splash_screen.dart';
import '../../features/authentication/welcome_screen.dart';
import '../../features/collection/booking_screen.dart';
import '../../features/collection/booking_success_screen.dart';
import '../../features/collection/tracking_screen.dart';
import '../../features/dashboard/home_screen.dart';
import '../../features/dashboard/member_shell.dart';
import '../../features/history/history_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/operator/complete_job_screen.dart';
import '../../features/operator/job_detail_screen.dart';
import '../../features/operator/job_done_screen.dart';
import '../../features/operator/jobs_screen.dart';
import '../../features/operator/operator_dashboard_screen.dart';
import '../../features/operator/operator_shell.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/settings_screen.dart';
import '../../features/recycling/category_detail_screen.dart';
import '../../features/recycling/centre_detail_screen.dart';
import '../../features/recycling/centres_screen.dart';
import '../../features/recycling/explore_screen.dart';
import '../../features/recycling/scan_screen.dart';
import '../../features/rewards/redeem_screen.dart';
import '../../features/rewards/redemption_success_screen.dart';
import '../../features/rewards/rewards_screen.dart';
import '../../models/reward_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_controller.dart';
import '../../providers/reward_controller.dart';
import 'app_routes.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// Routes available to both roles.
const _sharedRoutes = {
  AppRoutes.notifications,
  AppRoutes.editProfile,
  AppRoutes.settings,
};

GoRouter buildRouter(AuthController auth) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: auth,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      // Hold every route at the splash until the session is restored, then
      // resume the requested location (deep links, browser refresh).
      if (!auth.isReady) {
        if (loc == AppRoutes.splash) return null;
        return Uri(path: AppRoutes.splash, queryParameters: {
          'from': state.uri.toString(),
        }).toString();
      }
      if (loc == AppRoutes.splash) return null;

      final user = auth.user;
      final isPublic = AppRoutes.public.contains(loc);
      if (user == null) return isPublic ? null : AppRoutes.welcome;

      final isOperator = user.role == UserRole.operator;
      final home = isOperator ? AppRoutes.operatorHome : AppRoutes.home;
      if (isPublic) return home;
      if (_sharedRoutes.contains(loc)) return null;

      final operatorRoute =
          loc.startsWith('/operator') || loc.startsWith('/job');
      if (isOperator != operatorRoute) return home;
      return null;
    },
    routes: [
      // ---------------------------------------------------- public
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, s) => SplashScreen(from: s.uri.queryParameters['from']),
      ),
      GoRoute(
          path: AppRoutes.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
          path: AppRoutes.register, builder: (_, _) => const RegisterScreen()),

      // ---------------------------------------------- member tabs
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MemberShell(shell: shell),
        branches: [
          _branch(AppRoutes.home, const HomeScreen()),
          _branch(AppRoutes.explore, const ExploreScreen()),
          _branch(AppRoutes.collections, const HistoryScreen()),
          _branch(AppRoutes.rewards, const RewardsScreen()),
          _branch(AppRoutes.profile, const ProfileScreen()),
        ],
      ),

      // ------------------------------------------- member screens
      GoRoute(
        path: '/category/:id',
        builder: (_, s) =>
            CategoryDetailScreen(categoryId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/book',
        builder: (_, s) => BookingScreen(
            initialCategoryId: s.uri.queryParameters['category']),
      ),
      GoRoute(
        path: '/booking-success/:id',
        builder: (_, s) =>
            BookingSuccessScreen(requestId: s.pathParameters['id']!),
      ),
      GoRoute(
          path: AppRoutes.centres, builder: (_, _) => const CentresScreen()),
      GoRoute(
        path: '/centres/:id',
        builder: (_, s) =>
            CentreDetailScreen(centreId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/track/:id',
        builder: (_, s) => TrackingScreen(requestId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/reward/:id',
        builder: (_, s) => RedeemScreen(rewardId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/redeemed/:tx',
        builder: (context, s) {
          if (s.extra case (Reward r, PointsTransaction t)) {
            return RedemptionSuccessScreen(reward: r, tx: t);
          }
          // Fallback when opened without extra (e.g. browser refresh).
          final rc = context.read<RewardController>();
          final tx = rc.txById(s.pathParameters['tx']!);
          return RedemptionSuccessScreen(
            tx: tx,
            reward: tx == null ? null : rc.byName(tx.description),
          );
        },
      ),
      GoRoute(path: AppRoutes.scan, builder: (_, _) => const ScanScreen()),

      // -------------------------------------------- shared screens
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
          path: AppRoutes.settings, builder: (_, _) => const SettingsScreen()),

      // ---------------------------------------------- operator tabs
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => OperatorShell(shell: shell),
        branches: [
          _branch(AppRoutes.operatorHome, const OperatorDashboardScreen()),
          _branch(AppRoutes.operatorJobs, const JobsScreen()),
          _branch(AppRoutes.operatorProfile, const ProfileScreen()),
        ],
      ),

      // ------------------------------------------- operator screens
      GoRoute(
        path: '/job/:id',
        builder: (_, s) => JobDetailScreen(jobId: s.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'complete',
            builder: (_, s) =>
                CompleteJobScreen(jobId: s.pathParameters['id']!),
          ),
          GoRoute(
            path: 'done',
            builder: (_, s) => JobDoneScreen(jobId: s.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
}

StatefulShellBranch _branch(String path, Widget screen) =>
    StatefulShellBranch(routes: [
      GoRoute(path: path, pageBuilder: (_, _) => NoTransitionPage(child: screen)),
    ]);
