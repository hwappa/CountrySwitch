class Country {
  final String id; // ex: "US"
  final String name; // ex: "United States"
  final String status; // DEPLOYED / NOT_DEPLOYED
  final String clientConfFilename; // ex: "US-trafic.conf"

  Country({
    required this.id,
    required this.name,
    required this.status,
    required this.clientConfFilename,
  });

  bool get isDeployed => status.toUpperCase() == 'DEPLOYED';

  String get tunnelName {
    // "US-trafic.conf" -> "US-trafic"
    final fn = clientConfFilename;
    if (fn.toLowerCase().endsWith('.conf')) {
      return fn.substring(0, fn.length - 5);
    }
    return fn;
  }

  factory Country.fromJson(Map<String, dynamic> json) {
    final wg = (json['wireguard'] as Map?) ?? {};
    final filename = (wg['client_conf_filename'] ?? json['client_conf_filename'])?.toString() ?? '';
    if (filename.isEmpty) {
      throw FormatException('Country ${json['id']} has no wireguard.client_conf_filename');
    }
    return Country(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? (json['id'] ?? '')).toString(),
      status: (json['status'] ?? 'NOT_DEPLOYED').toString(),
      clientConfFilename: filename,
    );
  }
}