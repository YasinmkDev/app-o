import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../constants.dart';
import '../../../services/credibanco_payment_service.dart';
import '../../../widgets/custom_button.dart';

/// Helper class to replace removed CredibanCoConfig functionality
class CredibanCoHelper {
  static bool isCredibanCoEnabled() {
    // For now, assume Credibanco is enabled if device supports it
    // This could be made configurable later
    return true;
  }

  static Map<String, dynamic> getCredibanCoSettings() {
    return {
      'enabled': isCredibanCoEnabled(),
      'device_supported': true, // Will be checked dynamically
      'sdk_available': true,
      'configuration': 'Default Credibanco configuration',
    };
  }
}

class CredibanCoAdminPage extends ConsumerStatefulWidget {
  const CredibanCoAdminPage({super.key});

  @override
  ConsumerState<CredibanCoAdminPage> createState() =>
      _CredibanCoAdminPageState();
}

class _CredibanCoAdminPageState extends ConsumerState<CredibanCoAdminPage> {
  bool _isLoading = false;
  Map<String, dynamic>? _bluetoothStatus;
  List<Map<String, dynamic>> _recentTransactions = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Check Bluetooth status
      final bluetoothResult = await CredibanCoPaymentService.checkBluetooth();
      if (bluetoothResult['success'] == true) {
        setState(() {
          _bluetoothStatus = bluetoothResult;
        });
      }
    } catch (e) {
      print('Error loading initial data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const LocaleText("CredibanCo Management"),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(kPaddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusCard(),
                  const SizedBox(height: 20),
                  _buildActionsCard(),
                  const SizedBox(height: 20),
                  _buildSettingsCard(),
                  const SizedBox(height: 20),
                  _buildTransactionsCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildStatusCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LocaleText(
              "System Status",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.bluetooth,
                  color: _bluetoothStatus?['success'] == true
                      ? kGreenColor
                      : kRedColor,
                ),
                const SizedBox(width: 8),
                Text(
                  "Bluetooth: ${_bluetoothStatus?['bluetoothStatus'] ?? 'Unknown'}",
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.payment,
                  color: CredibanCoHelper.isCredibanCoEnabled()
                      ? kGreenColor
                      : kRedColor,
                ),
                const SizedBox(width: 8),
                Text(
                  "CredibanCo: ${CredibanCoHelper.isCredibanCoEnabled() ? 'Enabled' : 'Disabled'}",
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.device_hub, color: kBlueColor),
                const SizedBox(width: 8),
                const Text(
                  "Supported Devices: Nexgo N86, N6, UN20",
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LocaleText(
              "Quick Actions",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildActionButton(
                  "Test Card Payment",
                  Icons.credit_card,
                  () => _testCardPayment(),
                ),
                _buildActionButton(
                  "Test QR Payment",
                  Icons.qr_code,
                  () => _testQRPayment(),
                ),
                _buildActionButton(
                  "Test Scanner",
                  Icons.qr_code_scanner,
                  () => _testScanner(),
                ),
                _buildActionButton(
                  "Test NFC",
                  Icons.nfc,
                  () => _testNFC(),
                ),
                _buildActionButton(
                  "Test Print",
                  Icons.print,
                  () => _testPrint(),
                ),
                _buildActionButton(
                  "Close/Report",
                  Icons.report,
                  () => _processClose(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
      String title, IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: 150,
      child: CustomButton(
        onTap: onPressed,
        widget: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: kWhiteColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: kWhiteColor),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard() {
    final settings = CredibanCoHelper.getCredibanCoSettings();

    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LocaleText(
              "Configuration",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildSettingRow("Hash Code", settings['hash_code']??""),
            _buildSettingRow("Currency", settings['currency']??""),
            _buildSettingRow(
                "Min Amount", "\$${settings['min_payment_amount']}"),
            _buildSettingRow(
                "Max Amount", "\$${settings['max_payment_amount']}"),
            _buildSettingRow(
                "Timeout", "${settings['timeout_seconds']} seconds"),
            _buildSettingRow("Retry Attempts", "${settings['retry_attempts']}"),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: const TextStyle(color: kGreyColor),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const LocaleText(
                  "Recent Transactions",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _loadRecentTransactions,
                  child: const Text("Refresh"),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_recentTransactions.isEmpty)
              const Center(
                child: Text(
                  "No recent transactions",
                  style: TextStyle(color: kGreyColor),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _recentTransactions.length,
                itemBuilder: (context, index) {
                  final transaction = _recentTransactions[index];
                  return ListTile(
                    leading: Icon(
                      transaction['success'] == true
                          ? Icons.check_circle
                          : Icons.error,
                      color: transaction['success'] == true
                          ? kGreenColor
                          : kRedColor,
                    ),
                    title: Text(transaction['type'] ?? 'Unknown'),
                    subtitle: Text(transaction['message'] ?? ''),
                    trailing: Text(transaction['time'] ?? ''),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _testCardPayment() async {
    _showLoadingDialog("Testing Card Payment...");

    try {
      final result = await CredibanCoPaymentService.processCardSale(
        amount: "10.00",
        tax: "0.00",
        tip: "0.00",
        iac: "0.00",
      );

      Navigator.of(context).pop(); // Hide loading dialog

      _showResultDialog("Card Payment Test", result);
    } catch (e) {
      Navigator.of(context).pop(); // Hide loading dialog
      _showErrorDialog("Card Payment Test Failed", e.toString());
    }
  }

  Future<void> _testQRPayment() async {
    _showLoadingDialog("Testing QR Payment...");

    try {
      final result = await CredibanCoPaymentService.processQRSale(
        amount: "10.00",
        tax: "0.00",
        tip: "0.00",
        iac: "0.00",
      );

      Navigator.of(context).pop(); // Hide loading dialog

      _showResultDialog("QR Payment Test", result);
    } catch (e) {
      Navigator.of(context).pop(); // Hide loading dialog
      _showErrorDialog("QR Payment Test Failed", e.toString());
    }
  }

  Future<void> _testScanner() async {
    _showLoadingDialog("Testing Scanner...");

    try {
      final result = await CredibanCoPaymentService.startScanner();

      Navigator.of(context).pop(); // Hide loading dialog

      _showResultDialog("Scanner Test", result);
    } catch (e) {
      Navigator.of(context).pop(); // Hide loading dialog
      _showErrorDialog("Scanner Test Failed", e.toString());
    }
  }

  Future<void> _testNFC() async {
    _showLoadingDialog("Testing NFC...");

    try {
      final result = await CredibanCoPaymentService.startNFC();

      Navigator.of(context).pop(); // Hide loading dialog

      _showResultDialog("NFC Test", result);
    } catch (e) {
      Navigator.of(context).pop(); // Hide loading dialog
      _showErrorDialog("NFC Test Failed", e.toString());
    }
  }

  Future<void> _testPrint() async {
    _showLoadingDialog("Testing Print...");

    try {
      final receiptLines = CredibanCoPaymentService.buildReceiptLines(
        title: "TEST RECEIPT",
        items: [
          {"name": "Test Item 1", "price": "5.00"},
          {"name": "Test Item 2", "price": "5.00"},
        ],
        total: 10.00,
        paymentInfo: {
          "authorizationCode": "TEST123",
          "rrn": "RRN123456",
          "last4": "1234",
        },
      );

      final result = await CredibanCoPaymentService.printReceipt(
        receiptLines: receiptLines,
      );

      Navigator.of(context).pop(); // Hide loading dialog

      _showResultDialog("Print Test", result);
    } catch (e) {
      Navigator.of(context).pop(); // Hide loading dialog
      _showErrorDialog("Print Test Failed", e.toString());
    }
  }

  Future<void> _processClose() async {
    _showLoadingDialog("Processing Close/Report...");

    try {
      final result = await CredibanCoPaymentService.processClose();

      Navigator.of(context).pop(); // Hide loading dialog

      _showResultDialog("Close/Report", result);
    } catch (e) {
      Navigator.of(context).pop(); // Hide loading dialog
      _showErrorDialog("Close/Report Failed", e.toString());
    }
  }

  Future<void> _loadRecentTransactions() async {
    // This would typically load from your database
    // For now, we'll show a placeholder
    setState(() {
      _recentTransactions = [
        {
          "type": "Card Payment",
          "success": true,
          "message": "Test payment successful",
          "time": "Just now",
        },
        {
          "type": "QR Payment",
          "success": false,
          "message": "SDK integration pending",
          "time": "2 minutes ago",
        },
      ];
    });
  }

  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Text(message),
          ],
        ),
      ),
    );
  }

  void _showResultDialog(String title, Map<String, dynamic> result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Success: ${result['success']}"),
            if (result['message'] != null)
              Text("Message: ${result['message']}"),
            if (result['error'] != null) Text("Error: ${result['error']}"),
            if (result['authorizationCode'] != null)
              Text("Auth Code: ${result['authorizationCode']}"),
            if (result['rrn'] != null) Text("RRN: ${result['rrn']}"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }
}
