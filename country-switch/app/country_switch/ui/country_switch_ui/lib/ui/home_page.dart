import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../core/services/vpn_controller.dart';
import '../core/models/country.dart';
import '../core/models/vpn_state.dart';
import '../core/storage/settings_store.dart';
import '../core/logging/app_logger.dart';

import 'theme.dart';
import 'ui_kit.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final SettingsStore settings;
  late final AppLogger logger;
  late final VpnController controller;

  List<Country> countries = [];
  bool loadingCountries = false;
  bool switching = false;

  String publicIp = '-';
  String statusLine = 'Ready';

  @override
  void initState() {
    super.initState();
    settings = SettingsStore();
    logger = AppLogger();
    controller = VpnController(settings: settings, logger: logger);

    _bootstrap();
  }

  Future<void> _bootstrap() async {
    setState(() => statusLine = 'Bootstrap…');
    await _refreshIp();

    final base = await settings.getBaseFolder();
    if (base != null && base.trim().isNotEmpty) {
      await _loadCountries();
    } else {
      setState(() => statusLine = 'Base folder non défini (Settings)');
    }
  }

  Future<void> _openSettings() async {
    if (switching) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsPage(settings: settings, logger: logger),
      ),
    );

    // ✅ Quand on revient des Settings : on recharge automatiquement
    final base = await settings.getBaseFolder();
    if (base != null && base.trim().isNotEmpty) {
      await _loadCountries();
      setState(() => statusLine = 'Settings updated ✓');
    } else {
      setState(() {
        countries = [];
        statusLine = 'Base folder non défini (Settings)';
      });
    }
  }

  Future<void> _loadCountries() async {
    setState(() {
      loadingCountries = true;
      statusLine = 'Loading inventory…';
    });

    try {
      final base = await settings.getBaseFolder();
      if (base == null || base.trim().isEmpty) {
        setState(() => statusLine = 'Base folder non défini');
        return;
      }

      final inventoryPath = '$base\\infra\\inventory.json';
      final f = File(inventoryPath);
      if (!await f.exists()) {
        throw Exception('inventory.json introuvable: $inventoryPath');
      }

      final raw = await f.readAsString();
      final jsonData = jsonDecode(raw);

      final parsed = _parseCountries(jsonData);
      setState(() {
        countries = parsed;
        statusLine = 'Inventory loaded (${countries.length})';
      });
    } catch (e) {
      setState(() => statusLine = 'Inventory error: $e');
    } finally {
      setState(() => loadingCountries = false);
    }
  }

  List<Country> _parseCountries(dynamic jsonData) {
    // Supporte plusieurs formats:
    // - { "countries": [ ... ] }
    // - { "pays": [ ... ] }
    // - [ ... ]
    dynamic list = jsonData;

    if (jsonData is Map) {
      if (jsonData['countries'] is List) list = jsonData['countries'];
      if (jsonData['pays'] is List) list = jsonData['pays'];
      if (jsonData['items'] is List) list = jsonData['items'];
    }

    if (list is! List) return [];

    final out = <Country>[];
    for (final item in list) {
      if (item is! Map) continue;

      final id = (item['id'] ?? item['code'] ?? item['country_code'] ?? '').toString();
      if (id.trim().isEmpty) continue;

      final name = (item['name'] ?? item['label'] ?? id).toString();

      // Format "wireguard.client_conf_filename"
      String? conf;
      if (item['wireguard'] is Map) {
        conf = (item['wireguard']['client_conf_filename'] ?? item['wireguard']['client_conf'] ?? '').toString();
      }

      // Formats alternatifs
      conf ??= (item['clientConfFilename'] ?? item['client_conf_filename'] ?? item['profile_conf'] ?? '').toString();

      // statut / deployed
      final deployed = (item['deployed'] == true) ||
          (item['status']?.toString().toUpperCase() == 'DEPLOYED');

      out.add(Country(
        id: id,
        name: name,
        status: deployed ? 'DEPLOYED' : 'NOT_DEPLOYED',
        clientConfFilename: conf ?? '',
      ));
    }

    return out;
  }

  Future<void> _refreshIp() async {
    try {
      final res = await http.get(Uri.parse('https://api.ipify.org?format=json'));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final data = jsonDecode(res.body);
      setState(() => publicIp = (data['ip'] ?? '-').toString());
    } catch (e) {
      setState(() => statusLine = 'IP check error: $e');
    }
  }

  Future<void> _connect(Country c) async {
    if (switching) return;

    setState(() {
      switching = true;
      statusLine = 'Switching → ${c.id}…';
    });

    try {
      final msg = await controller.connect(c);
      await logger.log('UI connect ok msg="$msg"');
      await _refreshIp();
      setState(() => statusLine = 'Connected: ${c.id}');
    } catch (e) {
      setState(() => statusLine = 'Connect error: $e');
    } finally {
      setState(() => switching = false);
    }
  }

  Future<void> _disconnect() async {
    if (switching) return;

    setState(() {
      switching = true;
      statusLine = 'Disconnecting…';
    });

    try {
      final msg = await controller.disconnect();
      await logger.log('UI disconnect ok msg="$msg"');
      await _refreshIp();
      setState(() => statusLine = 'Local');
    } catch (e) {
      setState(() => statusLine = 'Disconnect error: $e');
    } finally {
      setState(() => switching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = controller.state;

    return Theme(
      data: AppTheme.build(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Country Switch'),
          actions: [
            // ✅ Bouton Settings
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_rounded),
              onPressed: switching ? null : _openSettings,
            ),

            // ✅ Pills état (LOCAL/VPN)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: StatusPill(
                  label: state.isVpn ? 'VPN • ${state.activeCountryId}' : 'LOCAL',
                  dot: state.isVpn ? AppTheme.ok : AppTheme.amber,
                  borderColor: state.isVpn
                      ? AppTheme.ok.withOpacity(0.45)
                      : AppTheme.amber.withOpacity(0.45),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            child: Column(
              children: [
                _HeaderPanel(
                  statusLine: statusLine,
                  publicIp: publicIp,
                  onRefreshIp: switching ? null : _refreshIp,
                  onReloadCountries: switching ? null : _loadCountries,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: loadingCountries
                      ? const Center(child: CircularProgressIndicator())
                      : countries.isEmpty
                          ? _EmptyState(onReload: _loadCountries)
                          : _CountryGrid(
                              countries: countries,
                              state: state,
                              busy: switching,
                              onConnect: _connect,
                            ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: GhostButton(
                        text: 'Disconnect',
                        icon: Icons.link_off_rounded,
                        onPressed: switching ? null : _disconnect,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AmberButton(
                        text: 'Quick IP Check',
                        icon: Icons.public_rounded,
                        loading: switching,
                        onPressed: switching ? null : _refreshIp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderPanel extends StatelessWidget {
  final String statusLine;
  final String publicIp;
  final VoidCallback? onRefreshIp;
  final VoidCallback? onReloadCountries;

  const _HeaderPanel({
    required this.statusLine,
    required this.publicIp,
    required this.onRefreshIp,
    required this.onReloadCountries,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Status', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(statusLine, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 14),
          _InfoTile(
            label: 'Public IP',
            value: publicIp,
            icon: Icons.public_rounded,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GhostButton(
                  text: 'Reload Inventory',
                  icon: Icons.refresh_rounded,
                  onPressed: onReloadCountries,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GhostButton(
                  text: 'Refresh IP',
                  icon: Icons.speed_rounded,
                  onPressed: onRefreshIp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface2.withOpacity(0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.stroke, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppTheme.amber.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.amber.withOpacity(0.25)),
            ),
            child: Icon(icon, color: AppTheme.amber, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _CountryGrid extends StatelessWidget {
  final List<Country> countries;
  final VpnState state;
  final bool busy;
  final Future<void> Function(Country) onConnect;

  const _CountryGrid({
    required this.countries,
    required this.state,
    required this.busy,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = [...countries]..sort((a, b) => a.id.compareTo(b.id));

    return GridView.builder(
      padding: EdgeInsets.zero,
      itemCount: sorted.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.15,
      ),
      itemBuilder: (context, i) {
        final c = sorted[i];
        final isActive = state.isVpn && state.activeCountryId == c.id;
        final canTap = !busy && c.isDeployed;

        return _CountryCard(
          country: c,
          active: isActive,
          disabled: !canTap,
          onTap: canTap ? () => onConnect(c) : null,
        );
      },
    );
  }
}

class _CountryCard extends StatelessWidget {
  final Country country;
  final bool active;
  final bool disabled;
  final VoidCallback? onTap;

  const _CountryCard({
    required this.country,
    required this.active,
    required this.disabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final border = active ? AppTheme.amber.withOpacity(0.55) : AppTheme.stroke;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface2.withOpacity(0.85),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 1.2),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppTheme.amber.withOpacity(0.12),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Opacity(
          opacity: disabled ? 0.5 : 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _FlagBubble(code: country.id),
                  const Spacer(),
                  StatusPill(
                    label: active ? 'ACTIVE' : (country.isDeployed ? 'READY' : 'LOCKED'),
                    dot: active ? AppTheme.ok : (country.isDeployed ? AppTheme.text2 : AppTheme.warn),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                country.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(country.id, style: Theme.of(context).textTheme.bodySmall),
              const Spacer(),
              Container(
                height: 38,
                decoration: BoxDecoration(
                  color: active ? AppTheme.amber.withOpacity(0.12) : AppTheme.surface.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.stroke, width: 1),
                ),
                child: Center(
                  child: Text(
                    active ? 'Active' : 'Connect',
                    style: TextStyle(
                      color: active ? AppTheme.amber : AppTheme.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlagBubble extends StatelessWidget {
  final String code;
  const _FlagBubble({required this.code});

  @override
  Widget build(BuildContext context) {
    final label = code.toUpperCase();
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: AppTheme.amber.withOpacity(0.14),
        border: Border.all(color: AppTheme.amber.withOpacity(0.25)),
      ),
      child: Center(
        child: Text(
          label.length > 3 ? label.substring(0, 3) : label,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 0.6,
            color: AppTheme.amber,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final Future<void> Function() onReload;
  const _EmptyState({required this.onReload});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.folder_open_rounded, size: 34, color: AppTheme.amber),
          const SizedBox(height: 10),
          Text('Aucun pays chargé', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Définis le Base Folder puis recharge l’inventaire.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: 220,
            child: AmberButton(
              text: 'Reload Inventory',
              icon: Icons.refresh_rounded,
              onPressed: () => onReload(),
            ),
          ),
        ],
      ),
    );
  }
}
