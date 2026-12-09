import 'dart:async';
import 'dart:io';

abstract interface class NetworkChecker {
  Future<bool> hasConnection();
}

/// Lightweight connectivity probe using DNS lookup so turning off internet on
/// a real device or emulator produces authentic offline behavior without extra plugins.
class IoNetworkChecker implements NetworkChecker {
  const IoNetworkChecker({this.timeout = const Duration(milliseconds: 2500)});

  final Duration timeout;

  @override
  Future<bool> hasConnection() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(timeout);
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    }
  }
}
