import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';

class IpCheckService {
  Future<String> fetchPublicIp() async {
    final uri = Uri.parse(AppConstants.ipCheckUrl);
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('IP check failed: HTTP ${res.statusCode}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final ip = (data['ip'] ?? '').toString().trim();
    if (ip.isEmpty) throw Exception('IP check returned empty ip');
    return ip;
  }
}