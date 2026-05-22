import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final s = settings.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // ─── Appearance ──────────────────
          _sectionTitle(context, 'APPEARANCE'),
          _buildCard(context, [
            ListTile(
              leading: _iconBox(
                Icons.brightness_6_rounded,
                theme.colorScheme.primary,
              ),
              title: const Text('Theme'),
              subtitle: Text(_themeName(s.themeMode)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showThemePicker(context, ref, s.themeMode),
            ),
            const Divider(height: 1, indent: 60),
            ListTile(
              leading: _iconBox(Icons.palette_rounded, Colors.orange),
              title: const Text('Accent Color'),
              trailing: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: settings.accentColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: settings.accentColor.withValues(alpha: 0.3),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              onTap:
                  () =>
                      _showAccentColorPicker(context, ref, s.accentColorValue),
            ),
            const Divider(height: 1, indent: 60),
            SwitchListTile(
              secondary: _iconBox(Icons.grid_view_rounded, Colors.teal),
              title: const Text('Grid View'),
              subtitle: const Text('Show notes in grid layout'),
              value: s.isGridView,
              onChanged: (_) => settings.toggleGridView(),
            ),
            const Divider(height: 1, indent: 60),
            SwitchListTile(
              secondary: _iconBox(Icons.density_small_rounded, Colors.indigo),
              title: const Text('Compact Mode'),
              subtitle: const Text('Reduce spacing and padding'),
              value: s.isCompactMode,
              onChanged: (_) => settings.toggleCompactMode(),
            ),
          ]),

          // ─── Editor ──────────────────────
          _sectionTitle(context, 'EDITOR'),
          _buildCard(context, [
            SwitchListTile(
              secondary: _iconBox(Icons.save_rounded, Colors.green),
              title: const Text('Auto-Save'),
              subtitle: const Text('Automatically save while editing'),
              value: s.autoSaveEnabled,
              onChanged: (_) => settings.toggleAutoSave(),
            ),
            const Divider(height: 1, indent: 60),
            ListTile(
              leading: _iconBox(Icons.format_size_rounded, Colors.blue),
              title: const Text('Font Size'),
              subtitle: Text('${s.fontSize.toInt()}px'),
              trailing: SizedBox(
                width: 150,
                child: Slider(
                  value: s.fontSize,
                  min: 12,
                  max: 24,
                  divisions: 12,
                  label: '${s.fontSize.toInt()}px',
                  onChanged: (v) => settings.setFontSize(v),
                ),
              ),
            ),
            const Divider(height: 1, indent: 60),
            SwitchListTile(
              secondary: _iconBox(Icons.spellcheck_rounded, Colors.amber),
              title: const Text('Spell Check'),
              value: s.spellCheckEnabled,
              onChanged: (_) => settings.toggleSpellCheck(),
            ),
          ]),

          // ─── Security ────────────────────
          _sectionTitle(context, 'SECURITY'),
          _buildCard(context, [
            SwitchListTile(
              secondary: _iconBox(Icons.fingerprint_rounded, Colors.red),
              title: const Text('Biometric Lock'),
              subtitle: const Text('Use fingerprint or face ID for vault'),
              value: s.biometricEnabled,
              onChanged: (_) => settings.toggleBiometric(),
            ),
            const Divider(height: 1, indent: 60),
            ListTile(
              leading: _iconBox(Icons.lock_rounded, Colors.deepPurple),
              title: const Text('Vault PIN'),
              subtitle: Text(s.vaultPin != null ? 'PIN is set' : 'No PIN set'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showSetPinDialog(context, ref),
            ),
          ]),

          // ─── About ───────────────────────
          _sectionTitle(context, 'ABOUT'),
          _buildCard(context, [
            ListTile(
              leading: _iconBox(Icons.info_outline_rounded, Colors.grey),
              title: const Text('Version'),
              subtitle: const Text(AppConstants.appVersion),
            ),
            const Divider(height: 1, indent: 60),
            ListTile(
              leading: _iconBox(Icons.description_outlined, Colors.grey),
              title: const Text(AppConstants.appName),
              subtitle: const Text('A powerful, offline-first notepad'),
            ),
          ]),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(children: children),
    );
  }

  Widget _iconBox(IconData icon, Color color) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  String _themeName(int mode) {
    switch (mode) {
      case 1:
        return 'Light';
      case 2:
        return 'Dark';
      default:
        return 'System';
    }
  }

  void _showThemePicker(BuildContext context, WidgetRef ref, int current) {
    showModalBottomSheet(
      context: context,
      builder:
          (ctx) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              const Text(
                'Choose Theme',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.settings_rounded),
                title: const Text('System'),
                trailing:
                    current == 0
                        ? Icon(
                          Icons.check,
                          color: Theme.of(ctx).colorScheme.primary,
                        )
                        : null,
                onTap: () {
                  ref.read(settingsProvider).setThemeMode(0);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.light_mode_rounded),
                title: const Text('Light'),
                trailing:
                    current == 1
                        ? Icon(
                          Icons.check,
                          color: Theme.of(ctx).colorScheme.primary,
                        )
                        : null,
                onTap: () {
                  ref.read(settingsProvider).setThemeMode(1);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode_rounded),
                title: const Text('Dark'),
                trailing:
                    current == 2
                        ? Icon(
                          Icons.check,
                          color: Theme.of(ctx).colorScheme.primary,
                        )
                        : null,
                onTap: () {
                  ref.read(settingsProvider).setThemeMode(2);
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
    );
  }

  void _showAccentColorPicker(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) {
    showModalBottomSheet(
      context: context,
      builder:
          (ctx) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Accent Color',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children:
                      AppTheme.accentColors.map((color) {
                        final isSelected = current == color.toARGB32();
                        return GestureDetector(
                          onTap: () {
                            ref
                                .read(settingsProvider)
                                .setAccentColor(color.toARGB32());
                            Navigator.pop(ctx);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border:
                                  isSelected
                                      ? Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      )
                                      : null,
                              boxShadow:
                                  isSelected
                                      ? [
                                        BoxShadow(
                                          color: color.withValues(alpha: 0.4),
                                          blurRadius: 10,
                                        ),
                                      ]
                                      : null,
                            ),
                            child:
                                isSelected
                                    ? const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                    )
                                    : null,
                          ),
                        );
                      }).toList(),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
    );
  }

  void _showSetPinDialog(BuildContext context, WidgetRef ref) {
    final pinCtrl = TextEditingController();
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Set Vault PIN'),
            content: TextField(
              controller: pinCtrl,
              autofocus: true,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Enter PIN (4-6 digits)',
                prefixIcon: Icon(Icons.lock_rounded),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              if (ref.read(settingsProvider).settings.vaultPin != null)
                TextButton(
                  onPressed: () {
                    ref.read(settingsProvider).setVaultPin(null);
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    'Remove PIN',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              FilledButton(
                onPressed: () {
                  if (pinCtrl.text.length >= 4) {
                    ref.read(settingsProvider).setVaultPin(pinCtrl.text);
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }
}
