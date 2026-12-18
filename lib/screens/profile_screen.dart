import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/vault_provider.dart';
import '../widgets/cart_badge_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameFormKey = GlobalKey<FormState>();
  final _tokenFormKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  final TextEditingController _tokenController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  bool _revealToken = false;

  @override
  void initState() {
    super.initState();
    final vault = context.read<VaultProvider>();
    _nameController = TextEditingController(text: vault.userName);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<VaultProvider>().loadVipToken();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _tokenController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final vault = context.watch<VaultProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Offline Vault'),
        actions: const [
          CartBadgeButton(),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Persistent Dark/Light Theme
            Card(
              margin: EdgeInsets.zero,
              child: SwitchListTile(
                secondary: Icon(
                  themeProvider.isDarkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                ),
                title: const Text(
                  'Dark Theme',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Pre-loaded from SharedPreferences before runApp()',
                ),
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  context.read<ThemeProvider>().setDarkMode(value);
                },
              ),
            ),
            const SizedBox(height: 16),

            // 2. Profile Name (SharedPreferences)
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _nameFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Student Profile',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Display Name',
                          prefixIcon: Icon(Icons.badge_outlined),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 2) {
                            return 'Enter at least 2 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.tonalIcon(
                          onPressed: () {
                            if (_nameFormKey.currentState!.validate()) {
                              context.read<VaultProvider>().updateUserName(
                                _nameController.text,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Profile name saved to disk'),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Save Name'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Hardware-Encrypted Secure Vault (flutter_secure_storage)
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _tokenFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.enhanced_encryption_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Secure Keychain / KeyStore Vault',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Stores your VIP JWT token encrypted via flutter_secure_storage.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (vault.isTokenLoading)
                        const LinearProgressIndicator()
                      else if (vault.vipToken != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _revealToken
                                      ? vault.vipToken!
                                      : '••••••••••••••••••••',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: _revealToken ? 'Hide' : 'Reveal',
                                onPressed: () => setState(
                                  () => _revealToken = !_revealToken,
                                ),
                                icon: Icon(
                                  _revealToken
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete token',
                                onPressed: () {
                                  context.read<VaultProvider>().deleteVipToken();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Token removed from Secure Storage',
                                      ),
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _tokenController,
                        decoration: const InputDecoration(
                          labelText: 'VIP Access Token / API Key',
                          hintText: 'e.g. narxoz_jwt_2026_secure',
                          prefixIcon: Icon(Icons.key_rounded),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 4) {
                            return 'Token must be at least 4 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () async {
                              if (_tokenFormKey.currentState!.validate()) {
                                await context
                                    .read<VaultProvider>()
                                    .saveVipToken(_tokenController.text);
                                _tokenController.clear();
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Encrypted token saved to KeyStore/Keychain',
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.lock_outline_rounded),
                            label: const Text('Encrypt & Save'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              const sample = 'eyJhbGciOiJIUzI1NiJ9.narxoz_vip';
                              await context.read<VaultProvider>().saveVipToken(
                                sample,
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Demo JWT saved securely'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.auto_awesome_rounded),
                            label: const Text('Demo JWT'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 4. Persistent Shopping Notes (JSON in SharedPreferences)
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Offline Shopping Notes',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _noteController,
                            decoration: const InputDecoration(
                              hintText: 'Add a wishlist reminder...',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onSubmitted: (_) => _addNote(context),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          tooltip: 'Add Note',
                          onPressed: () => _addNote(context),
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (vault.notes.isEmpty)
                      Text(
                        'No notes yet. Notes are stored via jsonEncode and restored after app restart.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      ...vault.notes.map(
                        (note) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          leading: Checkbox(
                            value: note.isDone,
                            onChanged: (_) =>
                                context.read<VaultProvider>().toggleNote(
                                  note.id,
                                ),
                          ),
                          title: Text(
                            note.text,
                            style: TextStyle(
                              decoration: note.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () =>
                                context.read<VaultProvider>().deleteNote(
                                  note.id,
                                ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 5. Deep Link Demo Helper
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Deep Linking Support',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Custom URI scheme configured for Android & iOS:\nnarxoz://store/product/:id',
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: () => context.push('/store/product/1'),
                          icon: const Icon(Icons.open_in_new_rounded),
                          label: const Text('Test /store/product/1'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            const uri = 'narxoz://store/product/1';
                            Clipboard.setData(const ClipboardData(text: uri));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Copied $uri')),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded),
                          label: const Text('Copy URI'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addNote(BuildContext context) {
    final text = _noteController.text.trim();
    if (text.isEmpty) return;
    context.read<VaultProvider>().addNote(text);
    _noteController.clear();
  }
}
