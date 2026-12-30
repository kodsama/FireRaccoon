import 'dart:io';

/// The address a request came from, as far as it can be believed.
///
/// [forwardedFor] counts only when [peer] is one of [trustedProxies], and then
/// only its last entry: that one the proxy wrote itself, while everything before
/// it is what the caller sent.
String callerAddress({
  required String peer,
  required String? forwardedFor,
  required List<String> trustedProxies,
}) {
  if (forwardedFor == null) return peer;
  if (!trustedProxies.any((proxy) => _covers(proxy, peer))) return peer;
  final last = forwardedFor.split(',').last.trim();
  return InternetAddress.tryParse(last)?.address ?? peer;
}

/// Whether [range], an address or an IPv4 range, holds [address].
bool _covers(String range, String address) {
  final [network, ...prefix] = range.split('/');
  final bits = prefix.isEmpty ? 32 : int.tryParse(prefix.first);
  final from = _ipv4(network);
  final at = _ipv4(address);
  if (from == null || at == null) return prefix.isEmpty && network == address;
  if (bits == null || bits < 0 || bits > 32) return false;
  return from >> (32 - bits) == at >> (32 - bits);
}

/// [address] as a number, null when it is not IPv4. A socket listening on both
/// families reports an IPv4 caller as `::ffff:10.0.0.1`.
int? _ipv4(String address) {
  final plain = address.startsWith('::ffff:') ? address.substring(7) : address;
  final parsed = InternetAddress.tryParse(plain);
  if (parsed == null || parsed.type != InternetAddressType.IPv4) return null;
  return parsed.rawAddress.fold<int>(0, (sum, byte) => sum << 8 | byte);
}
