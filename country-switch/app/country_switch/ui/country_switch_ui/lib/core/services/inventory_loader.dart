import 'dart:convert';
import 'dart:io';
import '../models/inventory.dart';
import '../storage/file_paths.dart';

class InventoryLoader {
  Future<Inventory> loadFromBaseFolder(String baseFolder) async {
    final inventoryPath = FilePaths.inventoryPathFromBase(baseFolder);
    final f = File(inventoryPath);
    if (!await f.exists()) {
      throw Exception('inventory.json introuvable: $inventoryPath');
    }
    final raw = await f.readAsString();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return Inventory.fromJson(json);
  }
}