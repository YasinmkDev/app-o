// print_repository.dart
// CIZARO – unified printing (Windows + Android)
// Lanes: Windows RAW, Android USB-Serial, TCP9100, (opt) BT, (opt) Sunmi, + PDF via OS driver

import 'dart:convert';
import 'dart:io' show Socket;
import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:platform/platform.dart';
import 'package:image/image.dart' as img;

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:usb_serial/usb_serial.dart' as usb;
import 'package:device_info_plus/device_info_plus.dart';

// ---- Windows FFI
import 'package:win32/win32.dart' as win;
import 'package:ffi/ffi.dart' as ffi;

// ---- Optional: enable when you add the package to pubspec.yaml
// import 'package:sunmi_printer_plus/sunmi_printer_plus.dart' as sunmi;

// ---- Optional: enable BT if you need it
// import 'package:blue_thermal_printer/blue_thermal_printer.dart' as bt;

// ---- PDF via OS drivers (print dialog)
import 'package:printing/printing.dart';

import '../../constants.dart';

/// ------------------------------------------------------------
/// Public entry points
/// ------------------------------------------------------------

Future<void> initAndPrintEscPos(Uint8List escposBytes, BuildContext context) async {
  final ok = await PrinterManager.ensurePrinterAndPrint(
    context: context,
    data: escposBytes,
  );
  if (ok) {
    // ignore: avoid_print
    print('✅ ESC/POS printed');
  } else {
    debugPrint('❌ ESC/POS printing failed.');
  }
}

/// Use for A4/Letter office printers via OS print dialog (HP/Brother/Canon…)
Future<void> printPdfWithSystem(Uint8List pdfBytes) async {
  print("printing with system printer");
  await Printing.layoutPdf(onLayout: (_) async => pdfBytes);
}

/// ------------------------------------------------------------
/// Models
/// ------------------------------------------------------------

enum PrinterType {
  windowsLocal,      // RAW to named printer (driver)
  androidUsb,        // USB-Serial ESC/POS
  androidBluetooth,  // (optional) Bluetooth ESC/POS
  tcp9100,           // Network RAW (Epson/Star/ZKTeco etc.)
  sunmiInternal,     // (optional) Sunmi SDK
  unsupported,
}

class PrinterInfo {
  final PrinterType type;
  final String id;    // Windows: printer name | USB: deviceId | BT: MAC | TCP: host:port | Sunmi: const key
  final String name;  // Friendly
  final Map<String, dynamic>? meta;

  const PrinterInfo({
    required this.type,
    required this.id,
    required this.name,
    this.meta,
  });

  factory PrinterInfo.fromJson(Map<String, dynamic> json) => PrinterInfo(
    type: PrinterType.values[json['type'] as int],
    id: json['id'] as String,
    name: json['name'] as String,
    meta: (json['meta'] as Map?)?.cast<String, dynamic>(),
  );

  Map<String, dynamic> toJson() => {
    'type': type.index,
    'id': id,
    'name': name,
    'meta': meta,
  };
}

/// ------------------------------------------------------------
/// Storage helpers
/// ------------------------------------------------------------

class PrinterStore {
  static const _key = 'selected_printer_v2';

  static Future<void> save(PrinterInfo info) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_key, jsonEncode(info.toJson()));
  }

  static Future<PrinterInfo?> load() async {
    final sp = await SharedPreferences.getInstance();
    final s = sp.getString(_key);
    if (s == null) return null;
    try {
      return PrinterInfo.fromJson(jsonDecode(s));
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_key);
  }
}

/// ------------------------------------------------------------
/// Discovery (Windows / Android USB / Sunmi presence)
/// ------------------------------------------------------------

class Discovery {
  static Future<List<PrinterInfo>> findPrinters() async {
    final platform = const LocalPlatform();
    final list = <PrinterInfo>[];

    if (platform.isWindows) {
      list.addAll(await _windowsPrinters());
      return list;
    }

    if (platform.isAndroid) {
      // 1) USB-Serial devices (generic 58/80mm)
      try {
        final devs = await usb.UsbSerial.listDevices();
        for (final d in devs) {
          list.add(PrinterInfo(
            type: PrinterType.androidUsb,
            id: '${d.deviceId}',
            name: d.productName?.isNotEmpty == true ? d.productName! : 'USB Serial Printer',
            meta: {
              'deviceId': d.deviceId,
              // 'vendorId': d.vendorId,
              // 'productId': d.productId,
            },
          ));
        }
      } catch (_) {}

      // 2) Sunmi model detection (adds a virtual entry)
      try {
        if (await _isSunmi()) {
          list.add(const PrinterInfo(
            type: PrinterType.sunmiInternal,
            id: 'sunmi-internal',
            name: 'Sunmi Internal Printer',
          ));
        }
      } catch (_) {}

      // (BT discovery intentionally off – enable if needed)
      return list;
    }

    return [
      const PrinterInfo(
        type: PrinterType.unsupported,
        id: 'unsupported',
        name: 'Printing not supported on this platform',
      )
    ];
  }

  static Future<List<PrinterInfo>> _windowsPrinters() async {
    final flags = win.PRINTER_ENUM_LOCAL | win.PRINTER_ENUM_CONNECTIONS;
    const level = 4;
    final pcbNeeded = ffi.calloc<Uint32>();
    final pcReturned = ffi.calloc<Uint32>();

    win.EnumPrinters(flags, nullptr, level, nullptr, 0, pcbNeeded, pcReturned);
    final pPrinterEnum = ffi.calloc<Uint8>(pcbNeeded.value);
    final success = win.EnumPrinters(
      flags,
      nullptr,
      level,
      pPrinterEnum,
      pcbNeeded.value,
      pcbNeeded,
      pcReturned,
    );

    final printers = <PrinterInfo>[];
    if (success != 0) {
      final count = pcReturned.value;
      final size = sizeOf<win.PRINTER_INFO_4>();
      for (var i = 0; i < count; i++) {
        final ptr = Pointer<win.PRINTER_INFO_4>.fromAddress(pPrinterEnum.address + (i * size));
        final name = ptr.ref.pPrinterName.toDartString();
        printers.add(PrinterInfo(
          type: PrinterType.windowsLocal,
          id: name,
          name: name,
        ));
      }
    }

    ffi.calloc.free(pcbNeeded);
    ffi.calloc.free(pcReturned);
    ffi.calloc.free(pPrinterEnum);
    return printers;
  }

  static Future<bool> isSunmiDevice() => _isSunmi();


  static Future<bool> _isSunmi() async {
    final info = await DeviceInfoPlugin().androidInfo;
    final brand = (info.brand ?? '').toLowerCase();
    final manu = (info.manufacturer ?? '').toLowerCase();
    return brand.contains('sunmi') || manu.contains('sunmi');
  }
}

/// ------------------------------------------------------------
/// Low-level senders (per lane)
/// ------------------------------------------------------------

class _RawPrint {
  static Future<bool> send(Uint8List data, PrinterInfo target) async {
    switch (target.type) {
      case PrinterType.windowsLocal:
        return _printOnWindowsToName(target.id, data);
      case PrinterType.androidUsb:
        return _printOnAndroidUsb(target, data);
      case PrinterType.androidBluetooth:
      // return _printOnAndroidBt(target, data); // enable if you add BT package
        return false;
      case PrinterType.tcp9100:
        final parts = target.id.split(':');
        final host = parts.first;
        final port = (parts.length > 1) ? int.tryParse(parts[1]) ?? 9100 : 9100;
        return _printOnTcp9100(host, data, port: port);
      case PrinterType.sunmiInternal:
        return _printOnSunmi(data); // requires package to be enabled
      case PrinterType.unsupported:
        return false;
    }
  }

  // WINDOWS: RAW to named printer via win32
  static Future<bool> _printOnWindowsToName(String printerName, Uint8List data) async {
    final hPrinter = ffi.calloc<IntPtr>();
    final prnUtf16 = printerName.toNativeUtf16();
    final okOpen = win.OpenPrinter(prnUtf16, hPrinter, nullptr);
    if (okOpen == 0) {
      ffi.calloc.free(prnUtf16);
      ffi.calloc.free(hPrinter);
      return false;
    }

    final docName = 'CIZARO Receipt'.toNativeUtf16();
    final docInfo = ffi.calloc<win.DOC_INFO_1>()
      ..ref.pDocName = docName
      ..ref.pOutputFile = nullptr
      ..ref.pDatatype = 'RAW'.toNativeUtf16();

    win.StartDocPrinter(hPrinter.value, 1, docInfo.cast());
    win.StartPagePrinter(hPrinter.value);

    final dataPointer = ffi.calloc<Uint8>(data.length);
    dataPointer.asTypedList(data.length).setAll(0, data);
    final written = ffi.calloc<Uint32>();
    final wrote = win.WritePrinter(hPrinter.value, dataPointer.cast(), data.length, written);

    win.EndPagePrinter(hPrinter.value);
    win.EndDocPrinter(hPrinter.value);
    win.ClosePrinter(hPrinter.value);

    // free
    ffi.calloc.free(docInfo.ref.pDatatype);
    ffi.calloc.free(docInfo);
    ffi.calloc.free(hPrinter);
    ffi.calloc.free(prnUtf16);
    ffi.calloc.free(docName);
    ffi.calloc.free(dataPointer);
    ffi.calloc.free(written);

    return wrote != 0;
  }

  // ANDROID: USB-Serial lane (for CDC/ACM printers)
  static Future<bool> _printOnAndroidUsb(PrinterInfo info, Uint8List data) async {
    try {
      final devs = await usb.UsbSerial.listDevices();
      final dev = devs.firstWhere(
            (d) => '${d.deviceId}' == info.id,
        orElse: () => devs.isNotEmpty ? devs.first : throw 'No USB device',
      );

      final port = await dev.create();
      if (port == null) return false;

      // Some plugins require explicit permission flow – handle if exposed.
      // await usb.UsbSerial.requestPermission(); // depends on your plugin fork

      if (await port.open()) {
        // Typical serial params for POS printers:
        await port.setDTR(true);
        await port.setRTS(true);
        // If the API supports it, set baud/etc.
        try {
          // ignore: invalid_use_of_visible_for_testing_member
          await port.setPortParameters(115200, 8, 1, usb.UsbPort.PARITY_NONE);
        } catch (_) {}

        await port.write(data);
        await Future.delayed(const Duration(milliseconds: 200));
        await port.close();
        return true;
      }
    } catch (e) {
      debugPrint('Android USB print error: $e');
    }
    return false;
  }

  // (Optional) ANDROID BT lane
  // static Future<bool> _printOnAndroidBt(PrinterInfo info, Uint8List data) async {
  //   try {
  //     final instance = bt.BlueThermalPrinter.instance;
  //     final isConnected = await instance.isConnected ?? false;
  //     if (!isConnected) {
  //       await instance.connect(info.meta?['address']);
  //       await Future.delayed(const Duration(seconds: 1));
  //     }
  //     instance.writeBytes(data);
  //     return true;
  //   } catch (e) {
  //     debugPrint('Android BT print error: $e');
  //   }
  //   return false;
  // }

  // TCP/IP RAW: host:9100 – great for Epson TM-T88V/VII, Star, ZKTeco etc.
  static Future<bool> _printOnTcp9100(String host, Uint8List data, {int port = 9100}) async {
    try {
      final s = await Socket.connect(host, port, timeout: const Duration(seconds: 3));
      s.add(data);
      await s.flush();
      await s.close();
      return true;
    } catch (e) {
      debugPrint('TCP9100 error: $e');
      return false;
    }
  }

  // Sunmi internal lane – enable the import to make this work
  static Future<bool> _printOnSunmi(Uint8List data) async {
    try {
      // Uncomment after adding dependency:
      // await sunmi.SunmiPrinter.bindingPrinter();
      // await sunmi.SunmiPrinter.rawBytes(data);
      // await sunmi.SunmiPrinter.cut();
      // await sunmi.SunmiPrinter.unbindPrinter();
      return false; // returns true once enabled
    } catch (_) {
      return false;
    }
  }
}

/// ------------------------------------------------------------
/// Manager + Picker UI (with "Add IP:Port" support)
/// ------------------------------------------------------------

class PrinterManager {
  /// Opens the picker (bottom sheet), saves selection.
  static Future<PrinterInfo?> showPrinterPicker(BuildContext context) async {
    final printers = await Discovery.findPrinters();
    return showModalBottomSheet<PrinterInfo>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kTransparentColor,
      builder: (_) => _PrinterPickerSheet(initial: printers),
    );
  }

  /// Ensure there is a selected printer; if none, ask the user; then print.
  static Future<bool> ensurePrinterAndPrint({
    required BuildContext context,
    required Uint8List data,
    bool forceChoose = false,
  }) async {
    PrinterInfo? sel = forceChoose ? null : await PrinterStore.load();

    if (sel == null) {
      sel = await showPrinterPicker(context);
      if (sel == null) return false;
      await PrinterStore.save(sel);
    }

    var ok = await _RawPrint.send(data, sel);
    if (ok) return true;

    // If failed, allow user to pick again (maybe switch to TCP/IP)
    final retry = await showPrinterPicker(context);
    if (retry == null) return false;
    await PrinterStore.save(retry);
    ok = await _RawPrint.send(data, retry);
    return ok;
  }

  static Future<void> clearSelection() => PrinterStore.clear();
}

class _PrinterPickerSheet extends StatefulWidget {
  final List<PrinterInfo> initial;
  const _PrinterPickerSheet({required this.initial});

  @override
  State<_PrinterPickerSheet> createState() => _PrinterPickerSheetState();
}

class _PrinterPickerSheetState extends State<_PrinterPickerSheet> {
  late List<PrinterInfo> _items;
  PrinterInfo? _selected;
  bool _printingTest = false;

  final _ipCtrl = TextEditingController(text: '192.168.1.50:9100');

  @override
  void initState() {
    super.initState();
    _items = [...widget.initial];
    _initSelection();
  }

  Future<void> _initSelection() async {
    final saved = await PrinterStore.load();
    if (!mounted || saved == null) return;
    final exists = _items.any((p) => p.type == saved.type && p.id == saved.id);
    if (exists) setState(() => _selected = saved);
  }

  @override
  void dispose() {
    _ipCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    return DraggableScrollableSheet(
      minChildSize: 0.35,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.vertical(top: appSurfaceRadius.topLeft),
            boxShadow: [BoxShadow(color: kBlackColor.withValues(alpha: 0.3), blurRadius: 20)],
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: kWhiteColor.withValues(alpha: .2),
                  borderRadius: appSurfaceRadius,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Select Printer',
                style: TextStyle(color: kWhiteColor, fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                items.isEmpty ? 'No printers found' : 'Tap to select. Long-press to set default.',
                style: TextStyle(color: kWhiteColor.withValues(alpha: .6), fontSize: 12),
              ),
              const SizedBox(height: 12),

              // Add IP:Port (TCP 9100) row
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ipCtrl,
                        style: const TextStyle(color: kWhiteColor),
                        decoration: InputDecoration(
                          hintText: 'IP:Port (e.g. 192.168.1.50:9100)',
                          hintStyle: TextStyle(color: kWhiteColor.withValues(alpha: .5)),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: kWhiteColor.withValues(alpha: .2)),
                            borderRadius: appSurfaceRadius,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: kWhiteColor.withValues(alpha: .5)),
                            borderRadius: appSurfaceRadius,
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        final txt = _ipCtrl.text.trim();
                        if (txt.isEmpty) return;
                        final p = PrinterInfo(type: PrinterType.tcp9100, id: txt, name: 'TCP $txt');
                        setState(() {
                          _items.add(p);
                          _selected = p;
                        });
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add IP'),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF334155)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // LIST
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final p = items[i];
                    final isSel = _selected?.id == p.id && _selected?.type == p.type;
                    return _printerTile(
                      info: p,
                      selected: isSel,
                      onTap: () => setState(() => _selected = p),
                      onLongPress: () async {
                        await PrinterStore.save(p);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Default printer saved')),
                        );
                      },
                    );
                  },
                ),
              ),

              // ACTIONS
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kWhiteColor,
                            side: BorderSide(color: kWhiteColor.withValues(alpha: .3)),
                          ),
                          onPressed: _selected == null || _printingTest
                              ? null
                              : () async {
                            setState(() => _printingTest = true);
                            final test = Uint8List.fromList([
                              0x1B, 0x40, // init
                              ...utf8.encode('*** TEST PRINT ***\n\n'),
                              0x1D, 0x56, 0x41, 0x10 // cut
                            ]);
                            final ok = await _RawPrint.send(test, _selected!);
                            if (mounted) {
                              setState(() => _printingTest = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(ok ? 'Test printed' : 'Test failed')),
                              );
                            }
                          },
                          child: _printingTest
                              ? const SizedBox(
                              width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                              : LocaleText('Test print', style: const TextStyle(color: kWhiteColor)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF22C55E),
                            foregroundColor: kWhiteColor,
                          ),
                          onPressed: _selected == null
                              ? null
                              : () async {
                            await PrinterStore.save(_selected!);
                            if (!mounted) return;
                            Navigator.of(context).pop(_selected);
                          },
                          child: LocaleText('Use this printer', style: const TextStyle(color: kWhiteColor)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _printerTile({
    required PrinterInfo info,
    required bool selected,
    required VoidCallback onTap,
    required VoidCallback onLongPress,
  }) {
    IconData icon;
    Color badge;
    switch (info.type) {
      case PrinterType.windowsLocal:
        icon = Icons.print_rounded;
        badge = const Color(0xFF60A5FA);
        break;
      case PrinterType.androidUsb:
        icon = Icons.usb_rounded;
        badge = const Color(0xFFF59E0B);
        break;
      case PrinterType.androidBluetooth:
        icon = Icons.bluetooth_rounded;
        badge = const Color(0xFF34D399);
        break;
      case PrinterType.tcp9100:
        icon = Icons.wifi_rounded;
        badge = const Color(0xFF22C55E);
        break;
      case PrinterType.sunmiInternal:
        icon = Icons.print_rounded;
        badge = const Color(0xFFFB7185);
        break;
      default:
        icon = Icons.block;
        badge = kRedColor;
    }

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? kWhiteColor.withValues(alpha: .06) : kWhiteColor.withValues(alpha: .03),
          borderRadius: appSurfaceRadius,
          border: Border.all(color: selected ? kWhiteColor : kWhiteColor.withValues(alpha: .12), width: 1.5),
          boxShadow: [if (selected) BoxShadow(color: kBlackColor.withValues(alpha: .25), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: badge.withValues(alpha: .18),
              child: Icon(icon, color: badge),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(info.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: kWhiteColor, fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(_subtitleFor(info), style: TextStyle(color: kWhiteColor.withValues(alpha: .6), fontSize: 12)),
                ],
              ),
            ),
            if (selected) const Icon(Icons.check_circle, color: Color(0xFF22C55E)),
          ],
        ),
      ),
    );
  }

  String _subtitleFor(PrinterInfo p) {
    switch (p.type) {
      case PrinterType.windowsLocal:
        return 'Windows Printer';
      case PrinterType.androidUsb:
        return 'Android USB (Serial)';
      case PrinterType.androidBluetooth:
        return 'Android Bluetooth';
      case PrinterType.tcp9100:
        return 'TCP/IP :9100';
      case PrinterType.sunmiInternal:
        return 'Sunmi Internal';
      case PrinterType.unsupported:
        return 'Unsupported Platform';
    }
  }
}

/// ------------------------------------------------------------
/// ESC/POS helpers
/// ------------------------------------------------------------

/// Convert a Base64 image to ESC/POS bytes (80mm, init + raster + cut)

Future<Uint8List> convertBase64ToEscPosImage(String base64Str) async {
  try {
    final Uint8List imageBytes = base64.decode(base64Str);
    final image = img.decodeImage(imageBytes);
    if (image == null) throw Exception("Unable to decode image");

    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm58, profile);

    final List<int> bytes = [];

    bytes.addAll(generator.image(image));
    bytes.addAll(generator.feed(2));
    bytes.addAll(generator.cut());

    return Uint8List.fromList(bytes);
  } catch (e) {
    print("🔥 ERROR: $e");
    rethrow;
  }
}


extension PrinterSmart on PrinterManager {
  /// Auto-selects whether to print ESC/POS or PDF based on platform, saved selection and discovery.
  /// - Provide `escposBytes` when you have a receipt.
  /// - Provide `pdfBytes` when you have an A4/Letter doc (or as fallback).
  /// Returns true if something was sent successfully.
  static Future<bool> autoPrintSmart({
    required BuildContext context,
    Uint8List? escposBytes,
    Uint8List? pdfBytes,
    bool forceChoose = false,
  }) async {
    final platform = const LocalPlatform();

    // Helper: does a printer "look like" a receipt printer by name?
    bool _looksReceipt(String name) {
      final n = (name).toLowerCase();
      const hints = [
        'epson tm', 'tm-t88', 'tm-t20', 'star tsp', 'tsp100', 'tsp143',
        'bixolon', 'zkteco', 'rongta', 'xprinter', 'pos-58', 'pos-80',
        'gp-58', 'gp-80', 'sewoo', 'bematech', 'daruma', 'thermal', 'esc/pos'
      ];
      return hints.any(n.contains);
    }

    // Try to use a saved selection first (if any)
    final saved = forceChoose ? null : await PrinterStore.load();

    // === ANDROID BRANCH ===
    if (platform.isAndroid) {
      // If we have any ESC/POS target (saved or discoverable), go ESC/POS; else PDF.
      if (escposBytes != null) {
        // 1) Saved selection is ESC/POS-capable?
        final savedLooksEscPos = switch (saved?.type) {
          PrinterType.androidUsb || PrinterType.androidBluetooth || PrinterType.tcp9100 || PrinterType.sunmiInternal => true,
          PrinterType.windowsLocal || PrinterType.unsupported || null => false,
        };

        // 2) Sunmi device?
        final onSunmi = await Discovery.isSunmiDevice();

        // 3) Discovery has any ESC/POS targets?
        final discovered = await Discovery.findPrinters();
        final hasEscPosTargets = discovered.any((p) =>
        p.type == PrinterType.androidUsb ||
            p.type == PrinterType.androidBluetooth ||
            p.type == PrinterType.tcp9100 ||
            p.type == PrinterType.sunmiInternal
        );

        if (savedLooksEscPos || onSunmi || hasEscPosTargets) {
          // Send ESC/POS through your picker/lanes (will prompt if needed)
          return await PrinterManager.ensurePrinterAndPrint(
            context: context,
            data: escposBytes,
            forceChoose: forceChoose,
          );
        }
      }

      // Fallback to PDF via OS print dialog
      if (pdfBytes != null) {
        await printPdfWithSystem(pdfBytes);
        return true;
      }
      return false;
    }

    // === WINDOWS BRANCH ===
    if (platform.isWindows) {
      // If a saved printer is present and looks like receipt (or TCP9100), prefer ESC/POS.
      if (escposBytes != null && saved != null) {
        final isReceipt = (saved.type == PrinterType.tcp9100) ||
            (saved.type == PrinterType.windowsLocal && _looksReceipt(saved.name));
        if (isReceipt) {
          final ok = await _RawPrint.send(escposBytes, saved);
          if (ok) return true;
        }
      }

      // If we didn’t have saved selection or it failed, peek at available printers:
      if (escposBytes != null) {
        final printers = await Discovery.findPrinters();
        final hasReceiptCandidate = printers.any((p) =>
        p.type == PrinterType.tcp9100 ||
            (p.type == PrinterType.windowsLocal && _looksReceipt(p.name))
        );

        if (hasReceiptCandidate) {
          // Ask user (picker) to confirm/select, then print ESC/POS
          return await PrinterManager.ensurePrinterAndPrint(
            context: context,
            data: escposBytes,
            forceChoose: forceChoose || saved == null,
          );
        }
      }

      // Otherwise, use OS PDF printing
      if (pdfBytes != null) {
        await printPdfWithSystem(pdfBytes);
        return true;
      }
      return false;
    }

    // Other platforms → try PDF if available
    if (pdfBytes != null) {
      await printPdfWithSystem(pdfBytes);
      return true;
    }
    return false;
  }
}
