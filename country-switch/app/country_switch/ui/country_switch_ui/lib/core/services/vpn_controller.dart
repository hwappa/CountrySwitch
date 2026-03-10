import '../logging/app_logger.dart';
import '../models/country.dart';
import '../models/vpn_state.dart';
import '../storage/settings_store.dart';
import '../../platforms/platform_vpn.dart';
import '../../platforms/windows/windows_wireguard.dart';
import '../../platforms/ios/ios_vpn_stub.dart';
import '../constants.dart';

class VpnController {
  final SettingsStore settings;
  final AppLogger logger;

  VpnState _state = VpnState.local();

  VpnController({required this.settings, required this.logger});

  VpnState get state => _state;

  PlatformVpn _platform() {
    if (AppConstants.isWindows) return WindowsWireGuardVpn();
    if (AppConstants.isIOS) return IosVpnStub();
    throw UnsupportedError('Plateforme non supportée en V1');
  }

  // Génère plusieurs variantes de conf pour éviter les erreurs US-trafic vs US_trafic
  List<String> _candidateConfFilenames(String countryId) {
    final id = countryId.trim();
    final upper = id.toUpperCase();
    final lower = id.toLowerCase();

    return <String>[
      '${upper}-trafic.conf',
      '${upper}_trafic.conf',
      '${lower}-trafic.conf',
      '${lower}_trafic.conf',
      '${id}-trafic.conf',
      '${id}_trafic.conf',
    ].toSet().toList();
  }

  Future<String> connect(Country country) async {
    if (!country.isDeployed) {
      throw Exception('Pays ${country.id} non déployé (NOT_DEPLOYED).');
    }

    final base = await settings.getBaseFolder();
    if (base == null || base.trim().isEmpty) {
      throw Exception('Base folder non défini. Va dans Settings et définis le dossier "construction".');
    }

    // Si déjà connecté au même pays : ne rien faire
    if (_state.isVpn && _state.activeCountryId == country.id) {
      await logger.log('CONNECT noop already on country=${country.id}');
      return 'Déjà connecté à ${country.id}.';
    }

    // ✅ SWITCH DIRECT : si connecté à un autre pays, on déconnecte puis on attend un court délai.
    if (_state.isVpn && _state.activeCountryId != null && _state.activeCountryId != country.id) {
      final from = _state.activeCountryId!;
      await logger.log('SWITCH start from=$from to=${country.id}');

      // Déconnexion robuste
      await disconnect();

      // Pause courte pour laisser Windows libérer le service WireGuard
      await logger.log('SWITCH wait after disconnect (windows service release)');
      await Future.delayed(const Duration(milliseconds: 1200));
    }

    await logger.log('CONNECT start country=${country.id}');
    final msg = await _platform().connect(baseFolder: base, country: country);

    _state = VpnState.vpn(country.id);
    await logger.log('CONNECT ok country=${country.id} msg="$msg"');

    return msg;
  }

  Future<String> disconnect({Country? activeCountry}) async {
    // Si déjà LOCAL : OK (et UI doit rester en LOCAL)
    if (!_state.isVpn) {
      _state = VpnState.local();
      return 'Déjà en LOCAL.';
    }

    final base = await settings.getBaseFolder();
    if (base == null || base.trim().isEmpty) {
      // Sans baseFolder on ne peut pas retrouver les conf => on ne force pas une fausse déconnexion
      throw Exception('Base folder non défini : impossible de déconnecter proprement.');
    }

    // Pays actif : soit fourni, soit via _state
    final activeId = activeCountry?.id ?? _state.activeCountryId;

    await logger.log('DISCONNECT start active=${activeId ?? "unknown"}');

    // 1) Si on a un Country complet, on tente direct
    if (activeCountry != null) {
      final msg = await _platform().disconnect(baseFolder: base, activeCountry: activeCountry);
      _state = VpnState.local();
      await logger.log('DISCONNECT ok msg="$msg"');
      return msg;
    }

    // 2) Sinon : on tente plusieurs variantes de conf (US-trafic vs US_trafic)
    if (activeId != null && activeId.trim().isNotEmpty) {
      Exception? lastError;

      for (final conf in _candidateConfFilenames(activeId)) {
        try {
          final candidate = Country(
            id: activeId,
            name: activeId,
            status: 'DEPLOYED',
            clientConfFilename: conf,
          );

          await logger.log('DISCONNECT try conf="$conf"');
          final msg = await _platform().disconnect(baseFolder: base, activeCountry: candidate);

          // Si ça a marché => on passe LOCAL
          _state = VpnState.local();
          await logger.log('DISCONNECT ok conf="$conf" msg="$msg"');
          return msg;
        } catch (e) {
          lastError = e is Exception ? e : Exception(e.toString());
          await logger.log('DISCONNECT fail conf="$conf" err="$e"');
        }
      }

      // Rien n’a marché => on NE force PAS LOCAL (sinon l’UI ment)
      throw lastError ?? Exception('Déconnexion impossible : tunnel introuvable.');
    }

    // Aucun activeId => impossible de savoir quel tunnel couper
    throw Exception('Déconnexion impossible : aucun pays actif détecté.');
  }
}
