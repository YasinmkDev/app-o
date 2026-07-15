import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:process_run/shell.dart';

class HardwareInfoService {
  static final HardwareInfoService _instance = HardwareInfoService._internal();
  factory HardwareInfoService() => _instance;
  HardwareInfoService._internal();

  Future<Map<String, String?>> getHardwareInfo() async {
    Map<String, String?> info = {};

    if (defaultTargetPlatform == TargetPlatform.windows) {
      info = await _getWindowsHardwareInfo();
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      info = await _getAndroidHardwareInfo();
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      info = await _getIOSHardwareInfo();
    } else if (defaultTargetPlatform == TargetPlatform.macOS) {
      info = await _getMacOSHardwareInfo();
    } else if (defaultTargetPlatform == TargetPlatform.linux) {
      info = await _getLinuxHardwareInfo();
    }

    return info;
  }

  Future<String> getUniqueHardwareId() async {
    final info = await getHardwareInfo();
    final combined = info.values.where((v) => v != null && v.isNotEmpty).join('|');
    final bytes = utf8.encode(combined);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  Future<Map<String, String?>> _getWindowsHardwareInfo() async {
    final shell = Shell();

    // CPU ID
    String? cpuId;
    try {
      final result = await shell.run('wmic cpu get ProcessorId /value');
      cpuId = result.outText.split('=').lastOrNull?.trim();
    } catch (e) {
      cpuId = null;
    }

    // Motherboard ID
    String? motherboardId;
    try {
      final result = await shell.run('wmic baseboard get SerialNumber /value');
      motherboardId = result.outText.split('=').lastOrNull?.trim();
    } catch (e) {
      motherboardId = null;
    }

    // Hard Drive ID
    String? hardDriveId;
    try {
      final result = await shell.run('wmic diskdrive get SerialNumber /value');
      hardDriveId = result.outText.split('=').lastOrNull?.trim();
    } catch (e) {
      hardDriveId = null;
    }

    // Network ID (MAC address)
    String? networkId;
    try {
      final result = await shell.run('wmic nic where PhysicalAdapter=true get MACAddress /value');
      networkId = result.outText.split('=').lastOrNull?.trim();
    } catch (e) {
      networkId = null;
    }

    // User Profile ID
    String? userProfileId;
    try {
      final result = await shell.run('echo %USERNAME%');
      userProfileId = result.outText.trim();
    } catch (e) {
      userProfileId = null;
    }

    // Also get device info from device_info_plus for fallback
    final deviceInfo = DeviceInfoPlugin();
    final windowsInfo = await deviceInfo.windowsInfo;

    return {
      'cpuId': cpuId,
      'motherboardId': motherboardId,
      'hardDriveId': hardDriveId,
      'networkId': networkId,
      'userProfileId': userProfileId,
      'deviceId': windowsInfo.deviceId,
      'computerName': windowsInfo.computerName,
    };
  }

  Future<Map<String, String?>> _getAndroidHardwareInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    return {
      'cpuId': androidInfo.hardware,
      'motherboardId': androidInfo.board,
      'hardDriveId': androidInfo.id,
      'networkId': androidInfo.id,
      'userProfileId': androidInfo.device,
      'deviceId': androidInfo.id,
      'computerName': androidInfo.model,
    };
  }

  Future<Map<String, String?>> _getIOSHardwareInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final iosInfo = await deviceInfo.iosInfo;
    return {
      'cpuId': iosInfo.utsname.machine,
      'motherboardId': iosInfo.identifierForVendor,
      'hardDriveId': iosInfo.identifierForVendor,
      'networkId': iosInfo.identifierForVendor,
      'userProfileId': iosInfo.name,
      'deviceId': iosInfo.identifierForVendor,
      'computerName': iosInfo.model,
    };
  }

  Future<Map<String, String?>> _getMacOSHardwareInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final macOsInfo = await deviceInfo.macOsInfo;
    return {
      'cpuId': macOsInfo.arch,
      'motherboardId': macOsInfo.systemGUID,
      'hardDriveId': macOsInfo.systemGUID,
      'networkId': macOsInfo.systemGUID,
      'userProfileId': macOsInfo.computerName,
      'deviceId': macOsInfo.systemGUID,
      'computerName': macOsInfo.computerName,
    };
  }

  Future<Map<String, String?>> _getLinuxHardwareInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final linuxInfo = await deviceInfo.linuxInfo;
    return {
      'cpuId': linuxInfo.machineId,
      'motherboardId': linuxInfo.machineId,
      'hardDriveId': linuxInfo.machineId,
      'networkId': linuxInfo.machineId,
      'userProfileId': linuxInfo.name,
      'deviceId': linuxInfo.machineId,
      'computerName': linuxInfo.name,
    };
  }
}
