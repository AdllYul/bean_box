import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../formatters.dart';
import '../models/diary_entry.dart';
import '../widgets/confirm_delete_dialog.dart';

/// Full view of one diary entry. Pops `true` if the user deleted it.
class DiaryEntryScreen extends StatelessWidget {
  final DiaryEntry entry;

  const DiaryEntryScreen({super.key, required this.entry});

  Future<void> _delete(BuildContext context) async {
    if (await confirmDeleteEntry(context) && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _openMaps(BuildContext context) async {
    final uri = entry.mapsUri;
    if (uri == null) return;
    final opened =
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open maps.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diary entry'),
        actions: [
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Hero(
            tag: 'diary_photo_${entry.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.file(
                  File(entry.photoPath),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.broken_image_outlined, size: 48),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(entry.caption, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              entry.hasLocation ? Icons.place : Icons.location_off_outlined,
              color: theme.colorScheme.primary,
            ),
            title: Text(entry.locationLabel),
            subtitle: Text(formatTimestamp(entry.timestamp)),
          ),
          if (entry.hasLocation) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                leading: const Icon(Icons.gps_fixed),
                title: const Text('GPS details'),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  _DetailRow('Latitude', entry.latitude!.toStringAsFixed(6)),
                  _DetailRow('Longitude', entry.longitude!.toStringAsFixed(6)),
                  if (entry.accuracy != null)
                    _DetailRow('Accuracy',
                        '± ${entry.accuracy!.toStringAsFixed(1)} m'),
                  if (entry.altitude != null)
                    _DetailRow('Altitude',
                        '${entry.altitude!.toStringAsFixed(1)} m'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _openMaps(context),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Open in Maps'),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: theme.textTheme.bodyMedium),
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
