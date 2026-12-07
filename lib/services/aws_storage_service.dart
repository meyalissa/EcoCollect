/// Image storage contract (Amazon S3).
///
/// Phase 2 flow for every upload:
///   1. Ask the Laravel API for a short-lived presigned PUT URL
///      (`POST /api/uploads/presign` → { upload_url, object_url }).
///   2. PUT the file bytes from Flutter directly to S3 using that URL.
///   3. Save `object_url` on the pickup record via the Laravel API.
/// The file itself never passes through Laravel.
enum UploadFolder { recyclables, verification, avatars }

abstract class AwsStorageService {
  /// Uploads a local file and returns the URL to store on the record.
  Future<String> uploadImage(String localPath, {required UploadFolder folder});
}

class MockAwsStorageService implements AwsStorageService {
  @override
  Future<String> uploadImage(String localPath,
      {required UploadFolder folder}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    // Phase 1 keeps the local path so previews keep working.
    return localPath;
  }
}
