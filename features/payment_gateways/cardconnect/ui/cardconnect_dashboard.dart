import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import '../models/cardconnect_credentials.dart';
import '../services/cardconnect_config_manager.dart';
import '../services/cardconnect_api_service.dart';
import 'cardconnect_setup_wizard.dart';
import '../../../../widgets/custom_button.dart';
import 'package:resturantpos/constants.dart';

/// CardConnect Dashboard
/// Beautiful status and management interface
class CardConnectDashboard extends StatefulWidget {
  const CardConnectDashboard({Key? key}) : super(key: key);

  @override
  State<CardConnectDashboard> createState() => _CardConnectDashboardState();
}

class _CardConnectDashboardState extends State<CardConnectDashboard> {
  bool _isLoading = true;
  bool _isConfigured = false;
  bool _isTesting = false;
  CardConnectCredentials? _credentials;
  CardConnectConnectionStatus? _connectionStatus;
  Map<String, dynamic>? _configMetadata;

  @override
  void initState() {
    super.initState();
    _loadConfiguration();
  }

  Future<void> _loadConfiguration() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final configured = await CardConnectConfigManager.isConfigured();
      final credentials = await CardConnectConfigManager.loadCredentials();
      final metadata = await CardConnectConfigManager.getConfigMetadata();

      setState(() {
        _isConfigured = configured;
        _credentials = credentials;
        _configMetadata = metadata;
        _isLoading = false;
      });

      // Automatically test connection if configured
      if (configured && credentials != null) {
        await _testConnection();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testConnection() async {
    if (_credentials == null) return;

    setState(() {
      _isTesting = true;
    });

    try {
      final service = CardConnectApiService(credentials: _credentials!);
      final status = await service.testConnection();

      setState(() {
        _connectionStatus = status;
        _isTesting = false;
      });
    } catch (e) {
      setState(() {
        _connectionStatus = CardConnectConnectionStatus.disconnected(
          message: 'Test error: ${e.toString()}',
        );
        _isTesting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const LocaleText('CardConnect Dashboard'),
        backgroundColor: const Color(0xFF0066CC),
        foregroundColor: kWhiteColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadConfiguration,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildConfigurationStatusCard(),
            const SizedBox(height: 16),
            if (_isConfigured) ...[
              _buildConnectionStatusCard(),
              const SizedBox(height: 16),
              _buildCredentialsCard(),
              const SizedBox(height: 16),
              _buildQuickActionsCard(),
            ] else ...[
              _buildSetupPromptCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildConfigurationStatusCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _isConfigured
                ? [const Color(0xFF0066CC), const Color(0xFF0052A3)]
                : [kOrangeColor, kOrangeColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kWhiteColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _isConfigured ? Icons.check_circle : Icons.settings,
                size: 40,
                color: kWhiteColor,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isConfigured ? 'Configured' : 'Not Configured',
                    style: const TextStyle(
                      color: kWhiteColor,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isConfigured
                        ? 'CardConnect is ready to use'
                        : 'Setup required to use CardConnect',
                    style: TextStyle(
                      color: kWhiteColor.withValues(alpha: 0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionStatusCard() {
    final isConnected = _connectionStatus?.isConnected ?? false;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isConnected ? Icons.cloud_done : Icons.cloud_off,
                  color: isConnected ? kGreenColor : kRedColor,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Connection Status',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                if (_isTesting)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isConnected ? kGreenColor : kRedColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isConnected ? kGreenColor : kRedColor,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isConnected ? Icons.check_circle : Icons.error,
                    color: isConnected ? kGreenColor : kRedColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _connectionStatus?.message ?? 'Not tested yet',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isConnected
                                ? kGreenColor
                                : kRedColor,
                          ),
                        ),
                        if (_connectionStatus?.lastTested != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Last tested: ${_formatDateTime(_connectionStatus!.lastTested!)}',
                            style: TextStyle(
                                fontSize: 12, color: kGreyColor.withValues(alpha: 0.6)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            CustomButton(
              onTap: _isTesting ? () {} : _testConnection,
              color: kBlueColor,
              widget: const Text(
                'Test Connection Now',
                style: TextStyle(color: kWhiteColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCredentialsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.vpn_key, color: kBlueColor),
                SizedBox(width: 8),
                Text(
                  'API Credentials',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCredentialRow('Environment',
                _credentials?.isProduction == true ? 'Production' : 'Sandbox'),
            _buildCredentialRow(
                'Merchant ID', _maskValue(_credentials?.merchantId ?? '')),
            _buildCredentialRow(
                'API Username', _credentials?.apiUsername ?? ''),
            _buildCredentialRow('Site ID', _credentials?.siteId ?? ''),
            _buildCredentialRow('Terminal ID', _credentials?.terminalId ?? ''),
            if (_configMetadata?['configuredAt'] != null) ...[
              const Divider(height: 24),
              _buildCredentialRow(
                'Configured',
                _formatDateTime(
                    DateTime.parse(_configMetadata!['configuredAt'])),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCredentialRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: TextStyle(color: kGreyColor.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.flash_on, color: kOrangeColor),
                SizedBox(width: 8),
                Text(
                  'Quick Actions',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    onTap: _editConfiguration,
                    color: kBlueColor,
                    widget: const Text(
                      'Edit Config',
                      style: TextStyle(color: kWhiteColor),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomButton(
                    onTap: _clearConfiguration,
                    color: kRedColor,
                    widget: const Text(
                      'Clear Config',
                      style: TextStyle(color: kWhiteColor),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetupPromptCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.settings_suggest, size: 80, color: kOrangeColor),
            const SizedBox(height: 16),
            const Text(
              'CardConnect Not Configured',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Setup your CardConnect credentials to start processing payments',
              textAlign: TextAlign.center,
              style: TextStyle(color: kGreyColor),
            ),
            const SizedBox(height: 24),
            CustomButton(
              onTap: _openSetupWizard,
              widget: const Text(
                'Start Setup Wizard',
                style: TextStyle(color: kWhiteColor, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSetupWizard() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CardConnectSetupWizard(),
      ),
    );

    if (result == true) {
      // Reload configuration after successful setup
      await _loadConfiguration();
    }
  }

  void _editConfiguration() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CardConnectSetupWizard(),
      ),
    );

    if (result == true) {
      await _loadConfiguration();
    }
  }

  void _clearConfiguration() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Configuration?'),
        content: const Text(
          'This will remove all CardConnect credentials. You will need to set them up again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final cleared =
                  await CardConnectConfigManager.clearConfiguration();
              if (cleared) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Configuration cleared'),
                    backgroundColor: kGreenColor,
                  ),
                );
                await _loadConfiguration();
              }
            },
            child: const Text('Clear', style: TextStyle(color: kRedColor)),
          ),
        ],
      ),
    );
  }

  String _maskValue(String value) {
    if (value.isEmpty) return '';
    if (value.length <= 4) return value;
    return '${value.substring(0, 2)}${'*' * (value.length - 4)}${value.substring(value.length - 2)}';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')} - ${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}
