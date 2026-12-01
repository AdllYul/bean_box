import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bean_box/diary/formatters.dart';
import 'package:bean_box/diary/models/diary_entry.dart';
import 'package:bean_box/diary/services/diary_storage.dart';

void main() {
  final entry = DiaryEntry(
    id: '1',
    photoPath: '/data/photos/1.jpg',
    caption: 'Campus Quad at Narxoz',
    latitude: 43.238949,
    longitude: 76.889709,
    accuracy: 12.4,
    altitude: 820,
    placeName: 'Almaty, Kazakhstan',
    timestamp: DateTime(2026, 11, 24, 14, 30, 15),
  );

  group('DiaryEntry JSON', () {
    test('toJson -> fromJson round trip', () {
      final copy = DiaryEntry.fromJson(entry.toJson());
      expect(copy.caption, 'Campus Quad at Narxoz');
      expect(copy.latitude, 43.238949);
      expect(copy.accuracy, 12.4);
      expect(copy.timestamp, DateTime(2026, 11, 24, 14, 30, 15));
      expect(copy.hasLocation, isTrue);
      expect(copy.placeName, 'Almaty, Kazakhstan');
      expect(copy.locationLabel, 'Almaty, Kazakhstan');
      expect(copy.mapsUri.toString(), contains('query=43.238949,76.889709'));
    });

    test('int coordinates and missing fields are handled', () {
      final copy = DiaryEntry.fromJson({'id': 2, 'latitude': 43, 'longitude': 76});
      expect(copy.latitude, 43.0);
      expect(copy.caption, 'Untitled moment');
      expect(copy.accuracy, isNull);
    });

    test('entry without GPS has no location', () {
      final copy = DiaryEntry.fromJson({'id': '3', 'caption': 'Indoors'});
      expect(copy.hasLocation, isFalse);
      expect(copy.locationLabel, 'No location');
      expect(copy.mapsUri, isNull);
    });
  });

  test('DiaryStorage saves and restores entries', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = DiaryStorage(await SharedPreferences.getInstance());
    expect(storage.load(), isEmpty);

    await storage.save([entry]);
    final restored = DiaryStorage(await SharedPreferences.getInstance()).load();
    expect(restored, hasLength(1));
    expect(restored.first.longitude, 76.889709);
  });

  test('formatters', () {
    expect(formatTimestamp(DateTime(2026, 11, 24, 14, 30, 5)),
        '2026-11-24 14:30:05');
    expect(formatCoordinate(43.238949, isLatitude: true), '43.2389° N');
    expect(formatCoordinate(76.889709, isLatitude: false), '76.8897° E');
    expect(formatCoordinate(-33.8688, isLatitude: true), '33.8688° S');
  });
}
