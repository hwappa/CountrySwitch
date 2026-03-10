import 'package:flutter/foundation.dart';

class AppConstants {
  static const String appName = 'Country Switch';
  static const String settingsBaseFolderKey = 'base_folder_path';

  /// Dans ton repo, les profils sont ici : infra/wireguard/profiles
  /// L'app cherchera ce chemin à partir d'un "base folder" que tu définis dans l'UI.
  static const String relativeInventoryPath = 'infra/inventory.json';
  static const String relativeProfilesDir = 'infra/wireguard/profiles';

  static const String ipCheckUrl = 'https://api.ipify.org?format=json';

  static bool get isWindows => defaultTargetPlatform == TargetPlatform.windows;
  static bool get isIOS => defaultTargetPlatform == TargetPlatform.iOS;
}