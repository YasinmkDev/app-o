import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:usb_serial/usb_serial.dart';
import 'package:usb_serial/transaction.dart';

final scaleWeightProvider = StreamProvider<String>((ref) async* {
  final devices = await UsbSerial.listDevices();
  if (devices.isEmpty) {
    yield "No USB scale found.";
    return;
  }

  final port = await devices.first.create();
  if (port == null || !(await port.open())) {
    yield "Failed to open USB port.";
    return;
  }

  await port.setDTR(true);
  await port.setRTS(true);
  await port.setPortParameters(9600, UsbPort.DATABITS_8, UsbPort.STOPBITS_1, UsbPort.PARITY_NONE);

  final transaction = Transaction.stringTerminated(
    port.inputStream!,
    Uint8List.fromList('\r\n'.codeUnits),
  );

  await for (final raw in transaction.stream) {
    final match = RegExp(r'([0-9]+\.[0-9]+)').firstMatch(raw);
    if (match != null) {
      yield "${match.group(0)} kg";
    }
  }
  await port.close();
});
