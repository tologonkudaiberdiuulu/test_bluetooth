import 'dart:convert';
import 'dart:typed_data';

/// One of a user's bank accounts.
class Account {
  const Account({required this.number, required this.currency});
  final String number;
  final String currency;

  Map<String, dynamic> toJson() => {'n': number, 'c': currency};
  factory Account.fromJson(Map<String, dynamic> j) =>
      Account(number: j['n'] as String, currency: j['c'] as String);
}

/// A user's public transfer profile, exchanged over BLE. Kept compact (short
/// JSON keys) so it fits in a single BLE notification.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.accounts,
  });

  final String id;
  final String username;
  final List<Account> accounts;

  Map<String, dynamic> toJson() => {
        'id': id,
        'u': username,
        'a': accounts.map((e) => e.toJson()).toList(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: j['id'] as String,
        username: j['u'] as String,
        accounts: (j['a'] as List)
            .map((e) => Account.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
      );

  /// UTF-8 JSON bytes to send over BLE.
  Uint8List encode() => Uint8List.fromList(utf8.encode(jsonEncode(toJson())));

  /// Best-effort decode; returns null if [bytes] aren't a complete profile.
  static UserProfile? tryDecode(List<int> bytes) {
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map) return null;
      return UserProfile.fromJson(decoded.cast<String, dynamic>());
    } catch (_) {
      return null;
    }
  }
}
