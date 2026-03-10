enum VpnMode { local, vpn }

class VpnState {
  final VpnMode mode;
  final String? activeCountryId; // ex "US" if VPN active
  final DateTime updatedAt;

  const VpnState({
    required this.mode,
    required this.activeCountryId,
    required this.updatedAt,
  });

  factory VpnState.local() => VpnState(mode: VpnMode.local, activeCountryId: null, updatedAt: DateTime.now());
  factory VpnState.vpn(String countryId) => VpnState(mode: VpnMode.vpn, activeCountryId: countryId, updatedAt: DateTime.now());

  bool get isVpn => mode == VpnMode.vpn;
}