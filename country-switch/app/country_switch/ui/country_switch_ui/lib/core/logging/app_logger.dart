import 'dart:io';
import 'package:path_provider/path_provider.dart';

class AppLogger {
  Future<File> _logFile() async {
    final dir = await getApplicationSupportDirectory();

    // Crée un sous-dossier spécifique à ton app
    final appDir = Directory('${dir.path}${Platform.pathSeparator}CountrySwitch');

    if (!await appDir.exists()) {
      await appDir.create(recursive: true);
    }

    final file = File(
      '${appDir.path}${Platform.pathSeparator}country_switch.log.txt',
    );

    if (!await file.exists()) {
      await file.create(recursive: true);
    }

    return file;
  }

  Future<void> log(String line) async {
    final f = await _logFile();
    final ts = DateTime.now().toIso8601String();
    await f.writeAsString(
      '[$ts] $line\n',
      mode: FileMode.append,
      flush: true,
    );
  }
}
