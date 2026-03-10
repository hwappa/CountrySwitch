import 'dart:io';
import 'package:path/path.dart' as p;
import '../constants.dart';

class FilePaths {
  /// Base folder = dossier racine "construction" sur la machine
  /// Exemple : C:\ValidationVideosApp\construction (ou autre)
  static String inventoryPathFromBase(String baseFolder) {
    return p.normalize(p.join(baseFolder, AppConstants.relativeInventoryPath));
  }

  static String profilesDirFromBase(String baseFolder) {
    return p.normalize(p.join(baseFolder, AppConstants.relativeProfilesDir));
  }

  static File confFileFromBase(String baseFolder, String clientConfFilename) {
    return File(p.normalize(p.join(profilesDirFromBase(baseFolder), clientConfFilename)));
  }
}