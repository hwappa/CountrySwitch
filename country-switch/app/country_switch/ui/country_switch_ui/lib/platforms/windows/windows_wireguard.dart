import 'dart:io';
import '../../core/models/country.dart';
import '../../core/storage/file_paths.dart';
import '../platform_vpn.dart';

class WindowsWireGuardVpn implements PlatformVpn {
  /// IMPORTANT :
  /// - On préfère utiliser WireGuard officiel installé (Program Files).
  /// - En fallback, tu peux aussi embarquer wireguard.exe dans assets et le copier au runtime.
  static const String defaultWireGuardExe = r'C:\Program Files\WireGuard\wireguard.exe';

  Future<String> _resolveWireGuardExe() async {
    final f = File(defaultWireGuardExe);
    if (await f.exists()) return defaultWireGuardExe;
    throw Exception('wireguard.exe introuvable. Installe WireGuard for Windows, ou place wireguard.exe dans C:\\Program Files\\WireGuard\\');
  }

  @override
  Future<String> connect({required String baseFolder, required Country country}) async {
    final exe = await _resolveWireGuardExe();
    final confFile = FilePaths.confFileFromBase(baseFolder, country.clientConfFilename);
    if (!await confFile.exists()) {
      throw Exception('Fichier conf introuvable: ${confFile.path}');
    }

    // Windows : nécessite souvent des droits admin.
    final args = ['/installtunnelservice', confFile.path];
    final result = await Process.run(exe, args);

    if (result.exitCode != 0) {
      throw Exception('WireGuard connect failed (exit ${result.exitCode}): ${result.stderr}');
    }
    return 'Tunnel installé: ${country.tunnelName}';
  }

  @override
  Future<String> disconnect({required String baseFolder, required Country? activeCountry}) async {
    final exe = await _resolveWireGuardExe();
    if (activeCountry == null) {
      return 'Aucun tunnel actif (état déjà local).';
    }
    final args = ['/uninstalltunnelservice', activeCountry.tunnelName];
    final result = await Process.run(exe, args);

    if (result.exitCode != 0) {
      throw Exception('WireGuard disconnect failed (exit ${result.exitCode}): ${result.stderr}');
    }
    return 'Tunnel désinstallé: ${activeCountry.tunnelName}';
  }

  @override
  Future<String> nativeStatus() async {
    return 'WindowsWireGuardVpn: status non implémenté V1';
  }
}