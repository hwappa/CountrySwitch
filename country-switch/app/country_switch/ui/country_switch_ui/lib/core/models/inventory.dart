import 'country.dart';

class Inventory {
  final List<Country> countries;

  Inventory({required this.countries});

  factory Inventory.fromJson(Map<String, dynamic> json) {
    final list = (json['countries'] as List?) ?? const [];
    final countries = list.map((e) {
      if (e is! Map) throw FormatException('Invalid country entry in inventory.json');
      return Country.fromJson(Map<String, dynamic>.from(e as Map));
    }).toList();

    countries.sort((a, b) => a.id.compareTo(b.id));
    return Inventory(countries: countries);
  }
}