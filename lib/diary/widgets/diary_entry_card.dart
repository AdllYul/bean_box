import 'dart:io';

import 'package:flutter/material.dart';

import '../formatters.dart';
import '../models/diary_entry.dart';

/// One row of the diary feed: thumbnail, caption, coordinates, time.
class DiaryEntryCard extends StatelessWidget {
  final DiaryEntry entry;

  const DiaryEntryCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final location = entry.hasLocation
        ? '${formatCoordinate(entry.latitude!, isLatitude: true)}, '
            '${formatCoordinate(entry.longitude!, isLatitude: false)}'
        : 'No location';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                File(entry.photoPath),
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                // smaller decoded image = less memory for thumbnails
                cacheWidth: 216,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 72,
                  height: 72,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.broken_image_outlined),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.place_outlined,
                          size: 16, color: theme.colorScheme.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(location, style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.schedule,
                          size: 16, color: theme.colorScheme.primary),
                      const SizedBox(width: 4),
                      Text(formatTimestamp(entry.timestamp),
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
