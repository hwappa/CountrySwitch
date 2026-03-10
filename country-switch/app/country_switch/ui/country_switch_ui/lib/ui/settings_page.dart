import 'package:flutter/material.dart';
import '../core/storage/settings_store.dart';
import '../core/logging/app_logger.dart';
import 'theme.dart';
import 'ui_kit.dart';

class SettingsPage extends StatefulWidget {
  final SettingsStore settings;
  final AppLogger logger;

  const SettingsPage({
    super.key,
    required this.settings,
    required this.logger,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _ctrl = TextEditingController();
  String status = '—';
  bool busy = false;

  @override
  void initState() {
    super.initState();
    _loadCurrent();
  }

  Future<void> _loadCurrent() async {
    setState(() {
      busy = true;
      status = 'Loading…';
    });

    final current = await widget.settings.getBaseFolder();
    _ctrl.text = current ?? '';
    setState(() {
      busy = false;
      status = current == null || current.isEmpty ? 'Aucun Base Folder défini' : 'Chargé';
    });
  }

  Future<void> _save() async {
    final path = _ctrl.text.trim();
    if (path.isEmpty) {
      setState(() => status = '❌ Chemin vide');
      return;
    }

    setState(() {
      busy = true;
      status = 'Saving…';
    });

    try {
      await widget.settings.setBaseFolder(path);
      await widget.logger.log('SETTINGS base_folder set="$path"');
      setState(() => status = '✅ Sauvegardé');
    } catch (e) {
      setState(() => status = '❌ Erreur: $e');
    } finally {
      setState(() => busy = false);
    }
  }

  Future<void> _reset() async {
    setState(() {
      busy = true;
      status = 'Reset…';
    });

    try {
      await widget.settings.clearBaseFolder();
      await widget.logger.log('SETTINGS base_folder cleared');
      _ctrl.text = '';
      setState(() => status = '✅ Réinitialisé');
    } catch (e) {
      setState(() => status = '❌ Erreur: $e');
    } finally {
      setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.build(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Settings'),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: Column(
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Base Folder Path', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        'Le dossier racine qui contient infra/, app/, secret/, docs/.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _ctrl,
                        enabled: !busy,
                        decoration: InputDecoration(
                          hintText: r'Ex: C:\ClipFoundry\CountrySwitch\country-switch',
                          filled: true,
                          fillColor: AppTheme.surface2.withOpacity(0.55),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppTheme.stroke),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppTheme.stroke),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: AppTheme.amber.withOpacity(0.9), width: 1.2),
                          ),
                        ),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      Text(status, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: GhostButton(
                        text: 'Reset',
                        icon: Icons.restart_alt_rounded,
                        onPressed: busy ? null : _reset,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AmberButton(
                        text: 'Save',
                        icon: Icons.save_rounded,
                        loading: busy,
                        onPressed: busy ? null : _save,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GhostButton(
                  text: 'Reload current value',
                  icon: Icons.refresh_rounded,
                  onPressed: busy ? null : _loadCurrent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
