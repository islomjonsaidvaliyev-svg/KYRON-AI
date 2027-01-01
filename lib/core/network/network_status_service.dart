import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum InternetState { checking, online, offline, unsupported }

class NetworkSnapshot {
  const NetworkSnapshot({
    required this.state,
    this.transport = 'unknown',
    this.metered = false,
  });

  final InternetState state;
  final String transport;
  final bool metered;

  String get label => switch (state) {
        InternetState.online => 'INTERNET',
        InternetState.offline => 'OFFLINE',
        InternetState.checking => 'CHECK',
        InternetState.unsupported => 'LOCAL',
      };
}

class NetworkStatusService {
  NetworkStatusService._();

  static const MethodChannel _channel = MethodChannel('kyron/network');
  static final ValueNotifier<NetworkSnapshot> status =
      ValueNotifier<NetworkSnapshot>(
    const NetworkSnapshot(state: InternetState.checking),
  );

  static Timer? _timer;
  static bool _checking = false;

  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static void start() {
    if (!_supported) {
      status.value = const NetworkSnapshot(state: InternetState.unsupported);
      return;
    }
    refresh();
    _timer ??= Timer.periodic(const Duration(seconds: 20), (_) => refresh());
  }

  static void stop() {
    _timer?.cancel();
    _timer = null;
  }

  static Future<void> refresh() async {
    if (!_supported || _checking) return;
    _checking = true;
    try {
      final result = await _channel
          .invokeMapMethod<String, dynamic>('getNetworkStatus')
          .timeout(const Duration(seconds: 4));
      final validated = result?['validated'] == true;
      status.value = NetworkSnapshot(
        state: validated ? InternetState.online : InternetState.offline,
        transport: result?['transport'] as String? ?? 'unknown',
        metered: result?['metered'] == true,
      );
    } on PlatformException {
      status.value = const NetworkSnapshot(state: InternetState.offline);
    } on MissingPluginException {
      status.value = const NetworkSnapshot(state: InternetState.unsupported);
    } on TimeoutException {
      status.value = const NetworkSnapshot(state: InternetState.offline);
    } finally {
      _checking = false;
    }
  }
}
