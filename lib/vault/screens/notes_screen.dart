import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/note_item.dart';
import '../services/vault_storage.dart';

/// LW11: notes list saved to disk as one JSON string.
/// Add (prepend), toggle and delete all re-save the whole list.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  late final VaultStorage _storage;
  final TextEditingController _noteController = TextEditingController();
  List<NoteItem> _notes = [];

  @override
  void initState() {
    super.initState();
    _storage = context.read<VaultStorage>();
    _notes = _storage.loadNotes(); // already in memory since main()
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  /// Every change: update the list -> redraw -> write the whole list to disk.
  void _updateNotes(List<NoteItem> newNotes) {
    setState(() => _notes = newNotes);
    _storage.saveNotes(newNotes);
  }

  void _addNote() {
    final title = _noteController.text.trim();
    if (title.isEmpty) return;

    final now = DateTime.now();
    final note = NoteItem(
      id: now.microsecondsSinceEpoch.toString(),
      title: title,
      dateText: _formatDate(now),
    );

    _updateNotes([note, ..._notes]); // prepend: newest first
    _noteController.clear();
  }

  void _toggleNote(NoteItem note) {
    _updateNotes([
      for (final n in _notes)
        n.id == note.id ? n.copyWith(isCompleted: !n.isCompleted) : n,
    ]);
  }

  void _deleteNote(NoteItem note) {
    _updateNotes(_notes.where((n) => n.id != note.id).toList());
  }

  static String _formatDate(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)}.${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text('My notes (${_notes.length})')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('note-field'),
                    controller: _noteController,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addNote(),
                    decoration: const InputDecoration(
                      hintText: 'New note...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filled(
                  key: const ValueKey('note-add'),
                  tooltip: 'Add note',
                  onPressed: _addNote,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          Expanded(
            child: _notes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.sticky_note_2_outlined,
                            size: 64, color: theme.colorScheme.outline),
                        const SizedBox(height: 12),
                        const Text('No notes yet'),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: _notes.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final note = _notes[index];
                      return CheckboxListTile(
                        key: ValueKey('note-${note.id}'),
                        controlAffinity: ListTileControlAffinity.leading,
                        value: note.isCompleted,
                        onChanged: (_) => _toggleNote(note),
                        title: Text(
                          note.title,
                          style: TextStyle(
                            decoration: note.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color:
                                note.isCompleted ? theme.disabledColor : null,
                          ),
                        ),
                        subtitle: Text(note.dateText),
                        secondary: IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(Icons.delete_outline),
                          color: theme.colorScheme.error,
                          onPressed: () => _deleteNote(note),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
