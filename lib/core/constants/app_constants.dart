class AppConstants {
  AppConstants._();

  static const appName = 'EcoCollect';
  static const fullTitle = 'Smart Community Recycling & Collection Management';
  static const tagline = 'Recycle Today, Sustain Tomorrow.';

  /// Minimum combined weight accepted for a doorstep collection.
  static const minPickupKg = 2.0;
  static const maxPhotos = 5;

  /// Phase 2 configuration placeholders (read from --dart-define later).
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );
  static const s3Bucket = String.fromEnvironment('S3_BUCKET');
}
