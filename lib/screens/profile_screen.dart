import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/vault_provider.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _revealPassCode = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vault = context.read<VaultProvider>();
      if (!vault.hasCampusPass) {
        vault.loadVipToken();
      }
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'NS';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final vault = context.watch<VaultProvider>();
    final theme = Theme.of(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Student Identity Header
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppTheme.narxozCrimson,
                      child: Text(
                        _initials(vault.userName),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            vault.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            vault.hasCampusPass
                                ? 'Narxoz Campus Pass • 15% Off Active'
                                : 'Narxoz University Member',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: vault.hasCampusPass
                                  ? const Color(0xFF16A34A)
                                  : theme.colorScheme.onSurfaceVariant,
                              fontWeight: vault.hasCampusPass
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Edit name',
                      onPressed: () => _showEditNameSheet(context, vault),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Digital Narxoz Campus Pass (encrypted via flutter_secure_storage)
            _CampusPassCard(
              userName: vault.userName,
              passCode: vault.vipToken,
              isLoading: vault.isTokenLoading,
              revealCode: _revealPassCode,
              onToggleReveal: () =>
                  setState(() => _revealPassCode = !_revealPassCode),
              onActivate: () => _showCampusPassSheet(context, vault),
              onQuickDemoPass: () async {
                await context.read<VaultProvider>().saveVipToken(
                  'NRX-2026-VIP-8841',
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('Campus Pass activated • 15% discount unlocked'),
                  ),
                );
              },
              onRemove: () async {
                await context.read<VaultProvider>().deleteVipToken();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    behavior: SnackBarBehavior.floating,
                    content: Text('Campus Pass removed from device'),
                  ),
                );
              },
            ),
            const SizedBox(height: 18),

            // 3. Preferences Group
            Text(
              'PREFERENCES',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: Icon(
                      isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                    ),
                    title: const Text(
                      'Dark Appearance',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    value: isDark,
                    activeThumbColor: AppTheme.narxozCrimson,
                    onChanged: (value) =>
                        context.read<ThemeProvider>().setDarkMode(value),
                  ),
                  Divider(
                    height: 1,
                    indent: 56,
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.4,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.share_outlined),
                    title: const Text(
                      'Share Featured Drop',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text('narxoz://store/product/1'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Copy link',
                          onPressed: () {
                            const uri = 'narxoz://store/product/1';
                            Clipboard.setData(const ClipboardData(text: uri));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: Text('Copied $uri'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 18),
                        ),
                        IconButton(
                          tooltip: 'Open link',
                          onPressed: () => context.push('/store/product/1'),
                          icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 4. Shopping Reminders / Wishlist Notes (persisted as JSON)
            Text(
              'SHOPPING LIST',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _noteController,
                            decoration: InputDecoration(
                              hintText: 'Add a size or gift reminder...',
                              filled: true,
                              fillColor: isDark
                                  ? AppTheme.darkSurfaceElevated
                                  : AppTheme.lightBg,
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onSubmitted: (_) => _addNote(context),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.narxozCrimson,
                            foregroundColor: Colors.white,
                          ),
                          tooltip: 'Add note',
                          onPressed: () => _addNote(context),
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (vault.notes.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Keep track of sizes or merch you want to pick up on campus.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      ...vault.notes.map(
                        (note) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          leading: Checkbox(
                            activeColor: AppTheme.narxozCrimson,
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

  Future<void> _showEditNameSheet(
    BuildContext context,
    VaultProvider vault,
  ) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final updatedName = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditNameSheet(initialName: vault.userName),
    );
    if (updatedName != null && context.mounted) {
      await context.read<VaultProvider>().updateUserName(updatedName);
    }
  }

  Future<void> _showCampusPassSheet(
    BuildContext context,
    VaultProvider vault,
  ) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final newCode = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CampusPassSheet(initialCode: vault.vipToken ?? ''),
    );
    if (newCode != null && context.mounted) {
      await context.read<VaultProvider>().saveVipToken(newCode);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Campus Pass saved securely • 15% off active'),
          ),
        );
    }
  }
}

class _EditNameSheet extends StatefulWidget {
  final String initialName;

  const _EditNameSheet({required this.initialName});

  @override
  State<_EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<_EditNameSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Edit Display Name',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Your Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().length < 2) {
                  return 'Enter at least 2 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  Navigator.of(context).pop(_controller.text.trim());
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampusPassSheet extends StatefulWidget {
  final String initialCode;

  const _CampusPassSheet({required this.initialCode});

  @override
  State<_CampusPassSheet> createState() => _CampusPassSheetState();
}

class _CampusPassSheetState extends State<_CampusPassSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialCode);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Activate Narxoz Campus Pass',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Enter your student ID or pass code to unlock 15% off across the store. Saved securely in your device Keychain/KeyStore.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Student Pass Code',
                hintText: 'e.g. NRX-2026-8841',
                prefixIcon: Icon(Icons.verified_user_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.length < 4) {
                  return 'Pass code must be at least 4 characters';
                }
                if (!RegExp(r'^[A-Za-z0-9\-_]{4,32}$').hasMatch(trimmed)) {
                  return 'Use letters, numbers, or dashes (e.g. NRX-2026-8841)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  Navigator.of(context).pop(_controller.text.trim());
                }
              },
              icon: const Icon(Icons.lock_outline_rounded, size: 18),
              label: const Text('Save Pass'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampusPassCard extends StatelessWidget {
  final String userName;
  final String? passCode;
  final bool isLoading;
  final bool revealCode;
  final VoidCallback onToggleReveal;
  final VoidCallback onActivate;
  final VoidCallback onQuickDemoPass;
  final VoidCallback onRemove;

  const _CampusPassCard({
    required this.userName,
    required this.passCode,
    required this.isLoading,
    required this.revealCode,
    required this.onToggleReveal,
    required this.onActivate,
    required this.onQuickDemoPass,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final active = passCode != null && passCode!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: active
              ? const [
                  Color(0xFF14151D),
                  Color(0xFF3E101C),
                  Color(0xFFC41935),
                ]
              : const [
                  Color(0xFF191C26),
                  Color(0xFF262A38),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: (active ? AppTheme.narxozCrimson : Colors.black).withValues(
              alpha: 0.22,
            ),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'N',
                  style: TextStyle(
                    color: AppTheme.narxozCrimson,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'NARXOZ CAMPUS PASS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFF16A34A)
                      : Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      active
                          ? Icons.verified_user_rounded
                          : Icons.lock_outline_rounded,
                      color: Colors.white,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      active ? '15% OFF' : 'INACTIVE',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (isLoading)
            const LinearProgressIndicator(color: Colors.white)
          else if (active) ...[
            Text(
              'ENCRYPTED STUDENT PASS',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.65),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    revealCode ? passCode! : 'NRX •••• •••• ••••',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'monospace',
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: revealCode ? 'Hide pass code' : 'Show pass code',
                  onPressed: onToggleReveal,
                  icon: Icon(
                    revealCode
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white70,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    userName.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  onPressed: onActivate,
                  child: const Text('Update'),
                ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: Colors.white70),
                  onPressed: onRemove,
                  child: const Text('Remove'),
                ),
              ],
            ),
          ] else ...[
            const Text(
              'Unlock 15% Student Discount',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Link your Narxoz student pass. Stored encrypted in your phone\'s secure vault.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: onActivate,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF14151D),
                  ),
                  child: const Text('Enter Pass Code'),
                ),
                OutlinedButton(
                  onPressed: onQuickDemoPass,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Quick Activate'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
