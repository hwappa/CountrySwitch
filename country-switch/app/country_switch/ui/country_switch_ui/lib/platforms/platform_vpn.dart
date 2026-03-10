import '../core/models/country.dart';

abstract class PlatformVpn {
  /// Connecter le pays. Retourne un message lisible (succès).
  Future<String> connect({required String baseFolder, required Country country});

  /// Déconnecter (retour local). Retourne un message lisible (succès).
  Future<String> disconnect({required String baseFolder, required Country? activeCountry});

  /// Optionnel : statut natif (non utilisé V1).
  Future<String> nativeStatus();
}
