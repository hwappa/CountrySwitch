import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

class SettingsStore {
  /// 🔹 Récupère le dossier racine du projet
  Future<String?> getBaseFolder() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(AppConstants.settingsBaseFolderKey);

    if (value == null || value.trim().isEmpty) {
      return null;
    }

    return _normalizePath(value);
  }

  /// 🔹 Définit le dossier racine du projet
  Future<void> setBaseFolder(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = _normalizePath(path);
    await prefs.setString(AppConstants.settingsBaseFolderKey, normalized);
  }

  /// 🔹 Supprime le dossier racine (reset)
  Future<void> clearBaseFolder() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.settingsBaseFolderKey);
  }

  /// 🔹 Vérifie si un dossier est défini
  Future<bool> hasBaseFolder() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(AppConstants.settingsBaseFolderKey);
    return value != null && value.trim().isNotEmpty;
  }

  /// 🔹 Normalise les chemins Windows
  String _normalizePath(String path) {
    var p = path.trim();

    // Remplace les / par \ pour Windows
    p = p.replaceAll('/', r'\');

    // Supprime le \ final
    if (p.endsWith(r'\')) {
      p = p.substring(0, p.length - 1);
    }

    return p;
  }
}
