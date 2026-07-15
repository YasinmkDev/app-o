import 'dart:io';
import 'package:flutter/services.dart';

/// Device Detection Service
/// Detects device model for Credibanco compatibility
class DeviceDetectionService {
  static const MethodChannel _channel = MethodChannel('device_detection');

  static String? _cachedDeviceModel;
  static bool? _cachedCredibancoSupport;

  /// Get current device model
  static Future<String> getDeviceModel() async {
    if (_cachedDeviceModel != null) {
      return _cachedDeviceModel!;
    }

    try {
      if (Platform.isAndroid) {
        final result = await _channel.invokeMethod('getDeviceModel');
        _cachedDeviceModel = result as String? ?? 'Unknown';
      } else if (Platform.isWindows) {
        _cachedDeviceModel = 'Windows POS';
      } else if (Platform.isLinux) {
        _cachedDeviceModel = 'Linux POS';
      } else {
        _cachedDeviceModel = 'Unknown';
      }
    } catch (e) {
      print('Error detecting device model: $e');
      _cachedDeviceModel = 'Unknown';
    }

    return _cachedDeviceModel!;
  }

  /// Check if current device supports Credibanco
  static Future<bool> isCredibancoSupported() async {
    if (_cachedCredibancoSupport != null) {
      return _cachedCredibancoSupport!;
    }

    final deviceModel = await getDeviceModel();
    _cachedCredibancoSupport = _isCredibancoCompatibleDevice(deviceModel);

    return _cachedCredibancoSupport!;
  }

  /// Check if device model is compatible with Credibanco
  static bool _isCredibancoCompatibleDevice(String deviceModel) {
    const supportedDevices = [
      'Nexgo N86',
      'Nexgo N6',
      'Nexgo UN20',
    ];

    return supportedDevices.any(
        (device) => deviceModel.toLowerCase().contains(device.toLowerCase()));
  }

  /// Get device capabilities
  static Future<Map<String, bool>> getDeviceCapabilities() async {
    final deviceModel = await getDeviceModel();

    return {
      'credibanco': _isCredibancoCompatibleDevice(deviceModel),
      'bluetooth': await _hasBluetooth(),
      'nfc': await _hasNFC(),
      'camera': await _hasCamera(),
      'printer': await _hasPrinter(),
    };
  }

  /// Check if device has Bluetooth
  static Future<bool> _hasBluetooth() async {
    try {
      if (Platform.isAndroid) {
        final result = await _channel.invokeMethod('hasBluetooth');
        return result as bool? ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Check if device has NFC
  static Future<bool> _hasNFC() async {
    try {
      if (Platform.isAndroid) {
        final result = await _channel.invokeMethod('hasNFC');
        return result as bool? ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Check if device has camera
  static Future<bool> _hasCamera() async {
    try {
      if (Platform.isAndroid) {
        final result = await _channel.invokeMethod('hasCamera');
        return result as bool? ?? false;
      }
      return true; // Assume desktop has camera
    } catch (e) {
      return true;
    }
  }

  /// Check if device has printer
  static Future<bool> _hasPrinter() async {
    try {
      if (Platform.isAndroid) {
        final result = await _channel.invokeMethod('hasPrinter');
        return result as bool? ?? false;
      }
      return true; // Assume desktop has printer
    } catch (e) {
      return true;
    }
  }

  /// Get device information summary
  static Future<Map<String, dynamic>> getDeviceInfo() async {
    final deviceModel = await getDeviceModel();
    final capabilities = await getDeviceCapabilities();

    return {
      'model': deviceModel,
      'platform': Platform.operatingSystem,
      'capabilities': capabilities,
      'credibancoSupported': capabilities['credibanco'] ?? false,
    };
  }

  /// Clear cached device information
  static void clearCache() {
    _cachedDeviceModel = null;
    _cachedCredibancoSupport = null;
  }
}
