import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class LiveCaptureBridge {
  LiveCaptureBridge._();

  static const MethodChannel _channel = MethodChannel('kyron/live_capture');
  static final ValueNotifier<bool> isActive = ValueNotifier<bool>(false);
  static final ValueNotifier<bool> overlayEnabled = ValueNotifier<bool>(false);

  static bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<bool> refreshStatus() async {
    if (!isSupported) return false;
    try {
      final active = await _channel.invokeMethod<bool>('getStatus') ?? false;
      isActive.value = active;
      return active;
    } on PlatformException {
      isActive.value = false;
      return false;
    } on MissingPluginException {
      isActive.value = false;
      return false;
    }
  }

  static Future<bool> start() async {
    if (!isSupported) return false;
    try {
      final started = await _channel.invokeMethod<bool>('startCapture') ?? false;
      isActive.value = started;
      return started;
    } on PlatformException {
      await refreshStatus();
      rethrow;
    }
  }

  static Future<void> stop() async {
    if (!isSupported) {
      isActive.value = false;
      return;
    }
    try {
      await _channel.invokeMethod<bool>('stopCapture');
    } on PlatformException {
      // The platform may already have stopped the session.
    } on MissingPluginException {
      // Web and test environments have no native capture channel.
    } finally {
      isActive.value = false;
    }
  }

  static Future<bool> hasOverlayPermission() async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('hasOverlayPermission') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<bool> requestOverlayPermission() async {
    if (!isSupported) return false;
    try {
      return await _channel.invokeMethod<bool>('requestOverlayPermission') ?? false;
    } on PlatformException {
      return false;
    }
  }

  static Future<bool> refreshOverlayStatus() async {
    if (!isSupported) {
      overlayEnabled.value = false;
      return false;
    }
    try {
      final active = await _channel.invokeMethod<bool>('getOverlayStatus') ?? false;
      overlayEnabled.value = active;
      return active;
    } on PlatformException {
      overlayEnabled.value = false;
      return false;
    } on MissingPluginException {
      overlayEnabled.value = false;
      return false;
    }
  }

  static Future<bool> startIslandOverlay() async {
    if (!isSupported) return false;
    try {
      final started = await _channel.invokeMethod<bool>('startIslandOverlay') ?? false;
      overlayEnabled.value = started;
      return started;
    } on PlatformException {
      overlayEnabled.value = false;
      return false;
    }
  }

  static Future<void> stopIslandOverlay() async {
    if (!isSupported) {
      overlayEnabled.value = false;
      return;
    }
    try {
      await _channel.invokeMethod<bool>('stopIslandOverlay');
    } on PlatformException {
      // The overlay may already be closed.
    } on MissingPluginException {
      // Non-Android builds do not have the native overlay service.
    } finally {
      overlayEnabled.value = false;
    }
  }

  static Future<String?> recognizeLatestFrame() async {
    if (!isSupported) return null;
    try {
      return await _channel.invokeMethod<String>('recognizeLatestFrame');
    } on PlatformException {
      rethrow;
    } on MissingPluginException {
      return null;
    }
  }

  static Future<Uint8List?> latestFrame() async {
    if (!isSupported) return null;
    try {
      return await _channel.invokeMethod<Uint8List>('getLatestFrame');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
