import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:uuid/uuid.dart';
import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../services/api_services.dart';
import '../../services/hardware_info_service.dart';
import '../../services/hive_services.dart';
import '../../widgets/custom_button.dart';
import '../splash_screen.dart';

class ValidateLicense extends StatefulWidget {
  const ValidateLicense({super.key});
  @override
  _ValidateLicenseState createState() => _ValidateLicenseState();
}

class _ValidateLicenseState extends State<ValidateLicense> {
  final TextEditingController _textController = TextEditingController();
  static final DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
  Map<String, dynamic> _deviceData = <String, dynamic>{};
  String? deviceId;
  String? _hardwareId;
  Map<String, String?>? _hardwareInfo;

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  Future getDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    if (defaultTargetPlatform == TargetPlatform.android) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      deviceId = androidInfo.id;
    } else {
      final rawId = _deviceData["deviceId"]?.toString() ?? "";
      if ((rawId.startsWith('{') && rawId.endsWith('}')) ||
          (rawId.startsWith('"') && rawId.endsWith('"')) ||
          (rawId.startsWith("'") && rawId.endsWith("'"))) {
        deviceId = rawId.substring(1, rawId.length - 1);
      } else {
        deviceId = rawId.isEmpty ? null : rawId;
      }
    }
  }

  Future<void> initPlatformState() async {
    Map<String, dynamic>? deviceData = <String, dynamic>{};
    try {
      deviceData = switch (defaultTargetPlatform) {
        TargetPlatform.android =>
          _readAndroidBuildData(await deviceInfoPlugin.androidInfo),
        TargetPlatform.iOS =>
          _readIosDeviceInfo(await deviceInfoPlugin.iosInfo),
        TargetPlatform.windows =>
          _readWindowsDeviceInfo(await deviceInfoPlugin.windowsInfo),
        TargetPlatform.macOS =>
          _readMacOsDeviceInfo(await deviceInfoPlugin.macOsInfo),

        // TODO: Handle this case.
        TargetPlatform.fuchsia => null,
        TargetPlatform.linux =>
          _readLinuxDeviceInfo(await deviceInfoPlugin.linuxInfo),
      };
    } on PlatformException {
      deviceData = <String, dynamic>{
        'Error:': 'Failed to get platform version.'
      };
    }

    if (!mounted) return;
    setState(() {
      _deviceData = deviceData!;
    });
    await getDeviceId();
    await _getHardwareInfo();
  }

  Future<void> _getHardwareInfo() async {
    final hardwareInfoService = HardwareInfoService();
    final hardwareInfo = await hardwareInfoService.getHardwareInfo();
    final uniqueId = await hardwareInfoService.getUniqueHardwareId();
    if (mounted) {
      setState(() {
        _hardwareInfo = hardwareInfo;
        _hardwareId = uniqueId;
      });
    }
  }

  // String encryptData(String plainText) {
  //   final encrypter = Encrypter(AES(key));
  //   final encrypted = encrypter.encrypt(plainText, iv: iv);
  //   return encrypted.base64; // Return the encrypted data as a Base64 string
  // }

  // String decryptData(String encryptedText) {
  //   final encrypter = Encrypter(AES(key));
  //   final decrypted = encrypter.decrypt64(encryptedText, iv: iv);
  //   return decrypted; // Return the decrypted plain text
  // }
  Map<String, dynamic> _readLinuxDeviceInfo(LinuxDeviceInfo data) {
    return <String, dynamic>{
      'name': data.name,
      'prettyName': data.prettyName,
      'id': data.id,
      'idLike': data.idLike,
      'version': data.version,
      'versionId': data.versionId,
      'versionCodename': data.versionCodename,
      'buildId': data.buildId,
      'variant': data.variant,
      'variantId': data.variantId,
      'machineId': data.machineId,
      'deviceId': data.machineId,
      'computerName': data.name,
      'model': data.prettyName,
    };
  }

  Map<String, dynamic> _readMacOsDeviceInfo(MacOsDeviceInfo data) {
    return <String, dynamic>{
      'computerName': data.computerName,
      'hostName': data.hostName,
      'arch': data.arch,
      'model': data.model,
      'kernelVersion': data.kernelVersion,
      'majorVersion': data.majorVersion,
      'minorVersion': data.minorVersion,
      'patchVersion': data.patchVersion,
      'osRelease': data.osRelease,
      'activeCPUs': data.activeCPUs,
      'memorySize': data.memorySize,
      'cpuFrequency': data.cpuFrequency,
      'systemGUID': data.systemGUID,
    };
  }

  Map<String, dynamic> _readWindowsDeviceInfo(WindowsDeviceInfo data) {
    return <String, dynamic>{
      'numberOfCores': data.numberOfCores,
      'computerName': data.computerName,
      'systemMemoryInMegabytes': data.systemMemoryInMegabytes,
      'userName': data.userName,
      'majorVersion': data.majorVersion,
      'minorVersion': data.minorVersion,
      'buildNumber': data.buildNumber,
      'platformId': data.platformId,
      'csdVersion': data.csdVersion,
      'servicePackMajor': data.servicePackMajor,
      'servicePackMinor': data.servicePackMinor,
      'suitMask': data.suitMask,
      'productType': data.productType,
      'reserved': data.reserved,
      'buildLab': data.buildLab,
      'buildLabEx': data.buildLabEx,
      'digitalProductId': data.digitalProductId,
      'displayVersion': data.displayVersion,
      'editionId': data.editionId,
      'installDate': data.installDate,
      'productId': data.productId,
      'productName': data.productName,
      'registeredOwner': data.registeredOwner,
      'releaseId': data.releaseId,
      'deviceId': data.deviceId,
    };
  }

  Map<String, dynamic> _readAndroidBuildData(AndroidDeviceInfo build) {
    return <String, dynamic>{
      'version.securityPatch': build.version.securityPatch,
      'version.sdkInt': build.version.sdkInt,
      'version.release': build.version.release,
      'version.previewSdkInt': build.version.previewSdkInt,
      'version.incremental': build.version.incremental,
      'version.codename': build.version.codename,
      'version.baseOS': build.version.baseOS,
      'board': build.board,
      'bootloader': build.bootloader,
      'brand': build.brand,
      'device': build.device,
      'display': build.display,
      'fingerprint': build.fingerprint,
      'hardware': build.hardware,
      'host': build.host,
      'id': build.id,
      'manufacturer': build.manufacturer,
      'model': build.model,
      'product': build.product,
      'supported32BitAbis': build.supported32BitAbis,
      'supported64BitAbis': build.supported64BitAbis,
      'supportedAbis': build.supportedAbis,
      'tags': build.tags,
      'type': build.type,
      'isPhysicalDevice': build.isPhysicalDevice,
      'systemFeatures': build.systemFeatures,
      // 'serialNumber': build.serialNumber,
    };
  }

  Map<String, dynamic> _readIosDeviceInfo(IosDeviceInfo data) {
    return <String, dynamic>{
      'name': data.name,
      'systemName': data.systemName,
      'systemVersion': data.systemVersion,
      'model': data.model,
      'localizedModel': data.localizedModel,
      'identifierForVendor': data.identifierForVendor,
      'isPhysicalDevice': data.isPhysicalDevice,
      'utsname.sysname:': data.utsname.sysname,
      'utsname.nodename:': data.utsname.nodename,
      'utsname.release:': data.utsname.release,
      'utsname.version:': data.utsname.version,
      'utsname.machine:': data.utsname.machine,
    };
  }

  bool _isValidating = false;

  Future<void> _validateLicense() async {
    if (_isValidating) return;

    final code = _textController.text.trim();
    if (code.isEmpty) {
      showError("Please enter a license!", context);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isValidating = true);

    try {
      final hardwareId = _hardwareId ?? deviceId ?? const Uuid().v1();
      final status = await checkMobileLicense(
        code,
        hardwareId,
        _deviceData["model"] ?? _deviceData["computerName"],
        "9",
      );

      if (status == "Success") {
        // License info is already saved by checkMobileLicense; persist the
        // key as well for backward compatibility.
        await HiveService().updateLicenseKey(code);
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => SplashScreen()),
          (route) => false,
        );
        return;
      }
      if (mounted) showErrorSnackBar(context, "Invalid license");
    } catch (error) {
      String message;
      try {
        message = (error as dynamic).message?.toString() ?? error.toString();
      } catch (_) {
        message = error.toString();
      }
      if (mounted) showError(message, context);
    } finally {
      if (mounted) setState(() => _isValidating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: kPrimaryGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(kPaddingLarge),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: kPaddingLarge,
                    vertical: 32,
                  ),
                  decoration: BoxDecoration(
                    color: kWhiteColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: kBlackColor.withValues(alpha: 0.18),
                        blurRadius: 40,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Brand badge
                      Center(
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: kPrimaryGradient,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: kBlueColor.withValues(alpha: 0.35),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.vpn_key_rounded,
                            color: kWhiteColor,
                            size: 34,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "CIZARO",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: kBlackColor,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          fontFamily: appFontFamily,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        Locales.string(context, "Enter License Code"),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: kGreyColor,
                          fontSize: 14,
                          fontFamily: appFontFamily,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // License field
                      TextField(
                        controller: _textController,
                        enabled: !_isValidating,
                        autocorrect: false,
                        textInputAction: TextInputAction.go,
                        textCapitalization: TextCapitalization.characters,
                        onSubmitted: (_) => _validateLicense(),
                        style: TextStyle(
                          color: kBlackColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                          fontFamily: appFontFamily,
                        ),
                        decoration: InputDecoration(
                          hintText:
                              Locales.string(context, "Enter License Code"),
                          hintStyle: TextStyle(
                            color: kGreyColor.withValues(alpha: 0.7),
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0,
                          ),
                          prefixIcon: Icon(
                            Icons.confirmation_number_outlined,
                            color: kGreyColor,
                          ),
                          filled: true,
                          fillColor: kBackgroundColor,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 18,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: kLabelColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: kBlueColor, width: 1.6),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: kLabelColor),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Validate button
                      CustomButton(
                        width: double.infinity,
                        onTap: _validateLicense,
                        widget: _isValidating
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      kWhiteColor),
                                ),
                              )
                            : LocaleText(
                                "Validate",
                                style: textNormalWhiteStyle,
                              ),
                      ),

                      if (_hardwareId != null) ...[
                        const SizedBox(height: 24),
                        _DeviceIdChip(deviceLabel: _hardwareId!),
                      ],

                      if (_hardwareInfo != null) ...[
                        const SizedBox(height: 16),
                        _HardwareInfoDetails(hardwareInfo: _hardwareInfo!),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Subtle, copyable device identifier shown under the form — handy when a user
/// needs to share it with support to activate a license.
class _DeviceIdChip extends StatelessWidget {
  const _DeviceIdChip({required this.deviceLabel});

  final String deviceLabel;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        Clipboard.setData(ClipboardData(text: deviceLabel));
        showErrorSnackBar(context, "Device ID copied");
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: kBackgroundColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: kLabelColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.devices_other_outlined, size: 16, color: kGreyColor),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                deviceLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: kGreyColor,
                  fontSize: 12,
                  fontFamily: appFontFamily,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.copy_rounded, size: 14, color: kGreyColor),
          ],
        ),
      ),
    );
  }
}

class _HardwareInfoDetails extends StatelessWidget {
  const _HardwareInfoDetails({required this.hardwareInfo});

  final Map<String, String?> hardwareInfo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kBackgroundColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kLabelColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Hardware Details",
            style: TextStyle(
              color: kBlackColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFamily: appFontFamily,
            ),
          ),
          const SizedBox(height: 8),
          ...hardwareInfo.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 100,
                    child: Text(
                      "${entry.key}:",
                      style: TextStyle(
                        color: kGreyColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        fontFamily: appFontFamily,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      entry.value ?? "N/A",
                      style: TextStyle(
                        color: kBlackColor,
                        fontSize: 12,
                        fontFamily: appFontFamily,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
