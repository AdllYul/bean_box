import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;
import 'package:provider/provider.dart';

import '../../widgets/bean_loader.dart';
import '../formatters.dart';
import '../models/diary_entry.dart';
import '../services/diary_storage.dart';
import '../services/location_service.dart';
import '../services/photo_service.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/diary_entry_card.dart';
import 'diary_entry_screen.dart';

/// LW13: Narxoz Geotagged Photo Diary.
/// A travel / places journal: photo + caption + where and when.
class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final PhotoService _photos = PhotoService();
  final LocationService _location = LocationService();
  final TextEditingController _captionController = TextEditingController();
  late final DiaryStorage _storage;

  XFile? _photo;
  DateTime? _capturedAt;
  Position? _position;
  String? _placeName;
  bool _gpsLoading = false;
  bool _placeLoading = false;
  bool _saving = false;
  List<DiaryEntry> _entries = [];

  @override
  void initState() {
    super.initState();
    _storage = context.read<DiaryStorage>();
    _entries = _storage.load();
    if (!kIsWeb) _recoverLostPhoto();
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- photo
  Future<void> _recoverLostPhoto() async {
    final photo = await _photos.retrieveLostPhoto();
    if (photo != null && mounted) _setPhoto(photo);
  }

  Future<void> _takePhoto() async {
    final access = await _photos.ensureCameraPermission();
    if (!mounted) return;

    switch (access) {
      case CameraAccess.granted:
        await _pick(ImageSource.camera);
      case CameraAccess.denied:
        _showSnack('Camera permission denied.');
      case CameraAccess.permanentlyDenied:
        await _showSettingsDialog(
          title: 'Camera access blocked',
          message: 'You chose "Don\'t ask again", so Android will not show '
              'the permission dialog any more. Allow the camera in the app '
              'settings.',
          buttonText: 'Open app settings',
          openSettings: openAppSettings,
        );
    }
  }

  Future<void> _pickFromGallery() => _pick(ImageSource.gallery);

  Future<void> _pick(ImageSource source) async {
    try {
      final photo = await _photos.pick(source);
      if (photo == null || !mounted) return; // user cancelled
      _setPhoto(photo);
    } on PlatformException catch (e) {
      final what = source == ImageSource.camera ? 'camera' : 'gallery';
      _showSnack('Could not open the $what: ${e.message ?? e.code}');
    }
  }

  void _setPhoto(XFile photo) {
    setState(() {
      _photo = photo;
      _capturedAt = DateTime.now();
      _position = null;
      _placeName = null;
    });
    _fetchLocation(); // automatically geotag the new photo
  }

  // ------------------------------------------------------------------ GPS
  Future<void> _fetchLocation() async {
    if (_gpsLoading) return;
    setState(() => _gpsLoading = true);

    try {
      final position = await _location.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _position = position;
        _placeName = null;
      });
      _lookUpPlace(position);
    } on LocationException catch (e) {
      if (!mounted) return;
      switch (e.problem) {
        case LocationProblem.serviceDisabled:
          await _showSettingsDialog(
            title: 'Turn on GPS',
            message: e.message,
            buttonText: 'Open location settings',
            openSettings: Geolocator.openLocationSettings,
          );
        case LocationProblem.deniedForever:
          await _showSettingsDialog(
            title: 'Location access blocked',
            message: 'Location permission is permanently denied '
                '("Don\'t ask again"). Allow it in the app settings.',
            buttonText: 'Open app settings',
            openSettings: openAppSettings,
          );
        case LocationProblem.denied:
        case LocationProblem.timeout:
        case LocationProblem.unknown:
          _showSnack(e.message);
      }
    } finally {
      if (mounted) setState(() => _gpsLoading = false);
    }
  }

  /// Coordinates -> "Almaty, Kazakhstan" (people read places, not numbers).
  Future<void> _lookUpPlace(Position position) async {
    setState(() => _placeLoading = true);
    final name =
        await _location.placeNameFor(position.latitude, position.longitude);
    if (!mounted || _position != position) return; // a newer fix arrived
    setState(() {
      _placeName = name;
      _placeLoading = false;
    });
  }

  // ---------------------------------------------------------------- diary
  Future<void> _saveEntry() async {
    final photo = _photo;
    if (photo == null) {
      _showSnack('Take or pick a photo first.');
      return;
    }

    setState(() => _saving = true);
    try {
      final id = DateTime.now().microsecondsSinceEpoch.toString();
      final path = await _photos.savePermanently(photo, id);
      final caption = _captionController.text.trim();

      final entry = DiaryEntry(
        id: id,
        photoPath: path,
        caption: caption.isEmpty ? 'Untitled moment' : caption,
        latitude: _position?.latitude,
        longitude: _position?.longitude,
        accuracy: _position?.accuracy,
        altitude: _position?.altitude,
        placeName: _placeName,
        timestamp: _capturedAt ?? DateTime.now(),
      );

      final updated = [entry, ..._entries]; // newest first
      await _storage.save(updated);
      if (!mounted) return;

      setState(() {
        _entries = updated;
        _photo = null;
        _capturedAt = null;
        _position = null;
        _placeName = null;
        _captionController.clear();
      });
      FocusScope.of(context).unfocus();
      _showSnack('Entry saved to diary.');
    } catch (e) {
      _showSnack('Could not save the entry: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteEntry(DiaryEntry entry) async {
    final updated = _entries.where((e) => e.id != entry.id).toList();
    setState(() => _entries = updated);
    await _storage.save(updated);
    await _photos.deletePhoto(entry.photoPath);
    if (mounted) _showSnack('Entry deleted.');
  }

  Future<void> _confirmAndDelete(DiaryEntry entry) async {
    if (await confirmDeleteEntry(context)) await _deleteEntry(entry);
  }

  Future<void> _openEntry(DiaryEntry entry) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DiaryEntryScreen(entry: entry)),
    );
    if (deleted == true && mounted) await _deleteEntry(entry);
  }

  // -------------------------------------------------------------- helpers
  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ));
  }

  Future<void> _showSettingsDialog({
    required String title,
    required String message,
    required String buttonText,
    required Future<bool> Function() openSettings,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.settings_outlined),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              openSettings();
            },
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------- UI
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(title: const Text('Photo Diary')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'The photo diary needs a real camera, GPS and file system.\n'
              'Run the app on an Android or iOS device.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final busy = _gpsLoading || _saving;
    final canSave = _photo != null && !busy && !_placeLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Photo Diary')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _PhotoPreview(photo: _photo),
          const SizedBox(height: 12),
          _LocationCard(
            position: _position,
            placeName: _placeName,
            gpsLoading: _gpsLoading,
            placeLoading: _placeLoading,
            capturedAt: _capturedAt,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: busy ? null : _takePhoto,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Take Photo'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: busy ? null : _pickFromGallery,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: busy ? null : _fetchLocation,
            icon: _gpsLoading
                ? const BeanLoader(size: 20)
                : const Icon(Icons.my_location),
            label: Text(_gpsLoading ? 'Locating...' : 'Update location'),
          ),
          const Divider(height: 32),
          TextField(
            controller: _captionController,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Caption',
              hintText: 'Campus Quad at Narxoz',
              prefixIcon: Icon(Icons.edit_note),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: canSave ? _saveEntry : null,
            icon: _saving
                ? const BeanLoader(size: 20)
                : const Icon(Icons.save_outlined),
            label: Text(_gpsLoading || _placeLoading
                ? 'Waiting for location...'
                : 'Save to Diary'),
          ),
          const SizedBox(height: 28),
          Text('My places (${_entries.length})',
              style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (_entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Icon(Icons.photo_album_outlined,
                      size: 56, color: theme.colorScheme.outline),
                  const SizedBox(height: 8),
                  const Text(
                    'Take a photo of a place you want to remember.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          for (final entry in _entries)
            Dismissible(
              key: ValueKey(entry.id),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) => confirmDeleteEntry(context),
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                color: theme.colorScheme.error,
                child: Icon(Icons.delete, color: theme.colorScheme.onError),
              ),
              onDismissed: (_) => _deleteEntry(entry),
              child: DiaryEntryCard(
                entry: entry,
                onTap: () => _openEntry(entry),
                onDelete: () => _confirmAndDelete(entry),
              ),
            ),
        ],
      ),
    );
  }
}

/// Big photo preview, or a placeholder camera icon.
class _PhotoPreview extends StatelessWidget {
  final XFile? photo;

  const _PhotoPreview({required this.photo});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: photo == null
            ? Container(
                color: theme.colorScheme.surfaceContainerHighest,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_camera_outlined,
                        size: 64, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(height: 8),
                    Text('No photo yet',
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              )
            : Image.file(File(photo!.path), fit: BoxFit.cover),
      ),
    );
  }
}

/// Where and when: place name first; raw GPS numbers only in "GPS details".
class _LocationCard extends StatelessWidget {
  final Position? position;
  final String? placeName;
  final bool gpsLoading;
  final bool placeLoading;
  final DateTime? capturedAt;

  const _LocationCard({
    required this.position,
    required this.placeName,
    required this.gpsLoading,
    required this.placeLoading,
    required this.capturedAt,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = position;

    if (gpsLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              BeanLoader(size: 32),
              SizedBox(width: 16),
              Text('Getting GPS fix...'),
            ],
          ),
        ),
      );
    }

    if (p == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.location_off_outlined),
          title: const Text('No location yet'),
          subtitle: Text(capturedAt == null
              ? 'Take a photo to tag where you are'
              : 'Tap "Update location" to try again'),
        ),
      );
    }

    final title = placeName ??
        (placeLoading ? 'Finding place name...' : 'Location saved');
    final time = capturedAt == null ? '' : ' · ${formatTimestamp(capturedAt!)}';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.place, color: theme.colorScheme.primary),
            title: Text(title, style: theme.textTheme.titleMedium),
            subtitle: Text('± ${p.accuracy.toStringAsFixed(0)} m$time'),
            trailing: placeLoading ? const BeanLoader(size: 24) : null,
          ),
          ExpansionTile(
            title: const Text('GPS details'),
            leading: const Icon(Icons.gps_fixed),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              _InfoRow(label: 'Latitude', value: p.latitude.toStringAsFixed(6)),
              _InfoRow(
                  label: 'Longitude', value: p.longitude.toStringAsFixed(6)),
              _InfoRow(
                  label: 'Accuracy',
                  value: '± ${p.accuracy.toStringAsFixed(1)} m'),
              _InfoRow(
                  label: 'Altitude',
                  value: '${p.altitude.toStringAsFixed(1)} m'),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text('$label:', style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
