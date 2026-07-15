import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';

import '../../constants.dart';
import '../../global/global_data.dart';
import '../../services/api_services.dart';

class CashTraySelector extends StatefulWidget {
  final List<Map?> administrations;

  const CashTraySelector({super.key, required this.administrations});

  @override
  State<CashTraySelector> createState() => _CashTraySelectorState();
}

class _CashTraySelectorState extends State<CashTraySelector> {
  CashTrayType? _selected;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selected = _getCurrentTrayType();
  }

  CashTrayType? _getCurrentTrayType() {
    for (final item in widget.administrations.where((e) => e != null)) {
      final name = item!["administrationName"];
      final value = item["administrationValue"];
      if (name == "enable_usb_cash_tray" && value == "true") return CashTrayType.usb;
      if (name == "enable_serial_cash_tray" && value == "true") return CashTrayType.serial;
      if (name == "enable_bluetooth_cash_tray" && value == "true") return CashTrayType.bluetooth;
    }
    return null;
  }

  Future<void> _onTrayTypeChanged(CashTrayType? newType) async {
    if (_isLoading || newType == _selected) return;

    setState(() => _isLoading = true);

    final employeeId = Provider.of<GlobalData>(context, listen: false)
        .signedUser
        .employeeId ??
        "00000000-0000-0000-0000-000000000000";

    for (final item in widget.administrations.where((e) => e != null)) {
      final name = item!["administrationName"]?.toString().toLowerCase();
      if (name == "enable_usb_cash_tray") {
        item["administrationValue"] = (newType == CashTrayType.usb).toString();
        await updateAdministration(item, employeeId);
      } else if (name == "enable_serial_cash_tray") {
        item["administrationValue"] = (newType == CashTrayType.serial).toString();
        await updateAdministration(item, employeeId);
      } else if (name == "enable_bluetooth_cash_tray") {
        item["administrationValue"] = (newType == CashTrayType.bluetooth).toString();
        await updateAdministration(item, employeeId);
      }
    }

    setState(() {
      _selected = newType;
      _isLoading = false;
    });
  }

  Widget _buildRadioTile(String title, CashTrayType value) {
    return RadioListTile<CashTrayType>(
      value: value,
      groupValue: _selected,
      onChanged: _isLoading ? null : _onTrayTypeChanged,
      title: LocaleText(title),
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      absorbing: _isLoading,
      child: Material(
        shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isLoading) LinearProgressIndicator(),
            _buildRadioTile("USB Cash Tray", CashTrayType.usb),
            _buildRadioTile("Serial Cash Tray", CashTrayType.serial),
            _buildRadioTile("Bluetooth Cash Tray", CashTrayType.bluetooth),
          ],
        ),
      ),
    );
  }
}
