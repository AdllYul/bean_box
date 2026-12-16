import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/auth/auth_cubit.dart';
import '../blocs/auth/auth_state.dart';
import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../providers/settings_provider.dart';
import '../rewards/rewards_cubit.dart';
import '../rewards/screens/rewards_screen.dart';
import '../rewards/widgets/rewards_card.dart';
import '../vault/screens/notes_screen.dart';
import '../vault/services/vault_storage.dart';
import 'login_screen.dart';

/// Profile: who is signed in, settings, notes, log out.
/// The name and theme are saved to disk (LW11) and restored on launch.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final VaultStorage _storage;
  String _userName = VaultStorage.defaultUserName;
  int _notesCount = 0;

  @override
  void initState() {
    super.initState();
    _storage = context.read<VaultStorage>();
    // Synchronous: SharedPreferences was already loaded in main()
    _userName = _storage.loadUserName();
    _notesCount = _storage.loadNotes().length;
  }

  // ---------- name ----------
  Future<void> _editName() async {
    final current =
        _userName == VaultStorage.defaultUserName ? '' : _userName;

    // The sheet returns the typed name, or null if it was dismissed.
    final typed = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true, // move up together with the keyboard
      showDragHandle: true,
      builder: (_) => _EditNameSheet(initialName: current),
    );
    if (typed == null || !mounted) return;

    final newName =
        typed.trim().isEmpty ? VaultStorage.defaultUserName : typed.trim();
    setState(() => _userName = newName);
    await _storage.saveUserName(newName);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Name saved')),
    );
  }

  // ---------- notes ----------
  Future<void> _openNotes() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotesScreen()),
    );
    if (!mounted) return;
    setState(() => _notesCount = _storage.loadNotes().length);
  }

  // ---------- auth ----------
  void _logout() {
    context.read<AuthCubit>().logout();
    context.read<CartBloc>().add(const ClearCartEvent());
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false, // remove every screen below
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // watch in build (listen), read in callbacks (just call a method)
    final isDarkMode = context.watch<SettingsProvider>().isDarkMode;
    final rewards = context.watch<RewardsCubit>().state;
    final initial = _userName.trim().isEmpty
        ? '?'
        : _userName.trim().characters.first.toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---- Header card ----
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: colors.primary,
                    child: Text(
                      initial,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(color: colors.onPrimary),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userName,
                          key: const ValueKey('header-name'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        BlocBuilder<AuthCubit, AuthState>(
                          builder: (context, auth) => Text(
                            auth is AuthSuccess ? auth.email : 'Not signed in',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    key: const ValueKey('edit-name'),
                    tooltip: 'Edit name',
                    onPressed: _editName,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ---- Rewards (cashback card) ----
          RewardsCard(
            state: rewards,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RewardsScreen()),
            ),
          ),
          const SizedBox(height: 24),

          // ---- Settings ----
          const _SectionTitle('Settings'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              key: const ValueKey('dark-mode-switch'),
              secondary: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
              title: const Text('Dark mode'),
              subtitle: const Text('Remembered on this device'),
              value: isDarkMode,
              onChanged: (value) =>
                  context.read<SettingsProvider>().setDarkMode(value),
            ),
          ),
          const SizedBox(height: 24),

          // ---- My stuff ----
          const _SectionTitle('My stuff'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('open-notes'),
                  leading: const Icon(Icons.sticky_note_2_outlined),
                  title: const Text('My notes'),
                  subtitle: Text(_notesCount == 1
                      ? '1 note'
                      : '$_notesCount notes'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _openNotes,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ---- Log out ----
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              key: const ValueKey('logout'),
              leading: Icon(Icons.logout, color: colors.error),
              title: Text('Log out', style: TextStyle(color: colors.error)),
              onTap: _logout,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall
            ?.copyWith(color: theme.colorScheme.primary),
      ),
    );
  }
}

/// Bottom sheet with a name field and a Save button (LW11 requirement).
/// It owns its TextEditingController, so the controller is disposed
/// only after the sheet's closing animation has finished.
class _EditNameSheet extends StatefulWidget {
  final String initialName;

  const _EditNameSheet({required this.initialName});

  @override
  State<_EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<_EditNameSheet> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _controller.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom, // keyboard
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Edit name', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('name-field'),
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: const InputDecoration(
              labelText: 'Your name',
              helperText: 'Leave empty to show "Guest User"',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('name-save'),
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
