// lib/models/photo_data.dart

class PhotoData {
  final String path;
  final double latitude;
  final double longitude;
  final DateTime timestamp;

  PhotoData({
    required this.path,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });
}