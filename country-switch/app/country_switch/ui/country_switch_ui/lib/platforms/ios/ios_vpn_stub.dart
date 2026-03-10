import '../platform_vpn.dart';
import '../../core/models/country.dart';

/// Sur iOS, le pilotage WireGuard passe par NetworkExtension (Packet Tunnel).
/// Cette classe est un "stub" côté Dart : le vrai travail se fait en Swift via MethodChannel.
class IosVpnStub implements PlatformVpn {
  @override
  Future<String> connect({required String baseFolder, required Country country}) async {
    throw UnimplementedError('iOS VPN connect doit être implémenté via MethodChannel (Swift).');
  }

  @override
  Future<String> disconnect({required String baseFolder, required Country? activeCountry}) async {
    throw UnimplementedError('iOS VPN disconnect doit être implémenté via MethodChannel (Swift).');
  }

  @override
  Future<String> nativeStatus() async => 'iOS VPN: géré via Swift/NetworkExtension';
}