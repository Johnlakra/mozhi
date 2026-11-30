import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// "Is there any network right now?" — used only by the online voice engines
/// so airplane mode falls through instantly instead of waiting on a timeout.
abstract class NetworkStatus {
  Future<bool> isOnline();

  /// Fires on connectivity changes (so availability can be re-probed).
  Stream<void> get changes;
}

/// connectivity_plus-backed status. Lazily touches the plugin; any error or a
/// slow answer counts as offline.
class ConnectivityNetworkStatus implements NetworkStatus {
  ConnectivityNetworkStatus({Connectivity? connectivity}) : _given = connectivity;

  final Connectivity? _given;
  Connectivity? _c;
  Connectivity get _connectivity => _c ??= _given ?? Connectivity();

  @override
  Future<bool> isOnline() async {
    try {
      final result = await _connectivity.checkConnectivity().timeout(const Duration(seconds: 1));
      return result.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<void> get changes {
    try {
      return _connectivity.onConnectivityChanged.map<void>((_) {}).handleError((Object _) {});
    } catch (_) {
      return const Stream<void>.empty();
    }
  }
}

/// Fixed answer — for tests and for "offline only" wiring.
class FixedNetworkStatus implements NetworkStatus {
  const FixedNetworkStatus({required this.online});
  final bool online;
  @override
  Future<bool> isOnline() async => online;
  @override
  Stream<void> get changes => const Stream<void>.empty();
}
