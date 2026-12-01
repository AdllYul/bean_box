/// One saved moment: photo + caption + where and when it was taken.
class DiaryEntry {
  final String id;
  final String photoPath; // file in the app's documents folder
  final String caption;
  final double? latitude;
  final double? longitude;
  final double? accuracy; // meters
  final double? altitude; // meters
  final String? placeName; // e.g. "Almaty, Kazakhstan"
  final DateTime timestamp;

  const DiaryEntry({
    required this.id,
    required this.photoPath,
    required this.caption,
    required this.timestamp,
    this.latitude,
    this.longitude,
    this.accuracy,
    this.altitude,
    this.placeName,
  });

  bool get hasLocation => latitude != null && longitude != null;

  /// What people see: the place name, or a short fallback.
  String get locationLabel {
    if (placeName != null && placeName!.isNotEmpty) return placeName!;
    return hasLocation ? 'Location saved' : 'No location';
  }

  /// Google Maps link for "Open in Maps".
  Uri? get mapsUri => hasLocation
      ? Uri.parse('https://www.google.com/maps/search/?api=1'
          '&query=$latitude,$longitude')
      : null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'photoPath': photoPath,
        'caption': caption,
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'altitude': altitude,
        'placeName': placeName,
        'timestamp': timestamp.toIso8601String(),
      };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    // num? -> toDouble(): accepts both 43 and 43.2389
    double? toDouble(Object? value) => (value as num?)?.toDouble();

    return DiaryEntry(
      id: json['id']?.toString() ?? '',
      photoPath: json['photoPath'] as String? ?? '',
      caption: json['caption'] as String? ?? 'Untitled moment',
      latitude: toDouble(json['latitude']),
      longitude: toDouble(json['longitude']),
      accuracy: toDouble(json['accuracy']),
      altitude: toDouble(json['altitude']),
      placeName: json['placeName'] as String?,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
