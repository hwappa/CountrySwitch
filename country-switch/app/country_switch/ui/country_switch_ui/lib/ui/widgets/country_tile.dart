import 'package:flutter/material.dart';
import '../../core/models/country.dart';

class CountryTile extends StatelessWidget {
  final Country country;
  final bool isActive;
  final VoidCallback? onConnect;

  const CountryTile({
    super.key,
    required this.country,
    required this.isActive,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    final deployed = country.isDeployed;
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(country.id)),
        title: Text('${country.name} (${country.id})'),
        subtitle: Text('Status: ${country.status} | Profil: ${country.clientConfFilename}'),
        trailing: ElevatedButton(
          onPressed: deployed ? onConnect : null,
          child: Text(isActive ? 'Active' : 'Connect'),
        ),
      ),
    );
  }
}