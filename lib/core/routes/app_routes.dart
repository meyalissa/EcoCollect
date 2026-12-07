/// Every route path in one place.
class AppRoutes {
  AppRoutes._();

  // Onboarding & auth
  static const splash = '/';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';

  // Member shell tabs
  static const home = '/home';
  static const explore = '/explore';
  static const collections = '/collections';
  static const rewards = '/rewards';
  static const profile = '/profile';

  // Member pushed screens
  static String category(String id) => '/category/$id';
  static String book({String? categoryId}) =>
      categoryId == null ? '/book' : '/book?category=$categoryId';
  static String bookingSuccess(String id) => '/booking-success/$id';
  static const centres = '/centres';
  static String centre(String id) => '/centres/$id';
  static String track(String id) => '/track/$id';
  static String reward(String id) => '/reward/$id';
  static String redemptionSuccess(String txId) => '/redeemed/$txId';
  static const notifications = '/notifications';
  static const editProfile = '/edit-profile';
  static const settings = '/settings';
  static const scan = '/scan';

  // Operator shell tabs
  static const operatorHome = '/operator';
  static const operatorJobs = '/operator/jobs';
  static const operatorProfile = '/operator/profile';

  // Operator pushed screens
  static String job(String id) => '/job/$id';
  static String completeJob(String id) => '/job/$id/complete';
  static String jobDone(String id) => '/job/$id/done';

  static const public = {splash, welcome, login, register};
}
