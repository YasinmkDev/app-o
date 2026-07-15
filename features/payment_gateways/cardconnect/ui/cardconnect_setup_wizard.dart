import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import '../models/cardconnect_credentials.dart';
import '../services/cardconnect_config_manager.dart';
import '../services/cardconnect_api_service.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/reusable_input.dart';
import 'package:resturantpos/constants.dart';

/// CardConnect Setup Wizard
/// Beautiful multi-step configuration interface
class CardConnectSetupWizard extends StatefulWidget {
  const CardConnectSetupWizard({Key? key}) : super(key: key);

  @override
  State<CardConnectSetupWizard> createState() => _CardConnectSetupWizardState();
}

class _CardConnectSetupWizardState extends State<CardConnectSetupWizard> {
  int _currentStep = 0;
  bool _isProduction = false;
  bool _isTesting = false;
  bool _isSaving = false;

  final txtMerchantId = TextEditingController();
  final txtApiUsername = TextEditingController();
  final txtApiPassword = TextEditingController();
  final txtSiteId = TextEditingController();
  final txtTerminalId = TextEditingController();

  Map<String, String> _validationErrors = {};
  CardConnectConnectionStatus? _connectionStatus;

  @override
  void initState() {
    super.initState();
    _loadExistingConfig();
  }

  Future<void> _loadExistingConfig() async {
    final credentials = await CardConnectConfigManager.loadCredentials();
    if (credentials != null) {
      setState(() {
        txtMerchantId.text = credentials.merchantId;
        txtApiUsername.text = credentials.apiUsername;
        txtApiPassword.text = credentials.apiPassword;
        txtSiteId.text = credentials.siteId;
        txtTerminalId.text = credentials.terminalId;
        _isProduction = credentials.isProduction;
      });
    }
  }

  @override
  void dispose() {
    txtMerchantId.dispose();
    txtApiUsername.dispose();
    txtApiPassword.dispose();
    txtSiteId.dispose();
    txtTerminalId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const LocaleText('CardConnect Setup'),
        backgroundColor: const Color(0xFF0066CC), // CardConnect blue
        foregroundColor: kWhiteColor,
      ),
      body: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF0066CC),
          ),
        ),
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: _handleStepContinue,
          onStepCancel: _handleStepCancel,
          onStepTapped: (step) => setState(() => _currentStep = step),
          controlsBuilder: (context, details) => _buildControls(details),
          steps: [
            _buildEnvironmentStep(),
            _buildCredentialsStep(),
            _buildTestConnectionStep(),
            _buildConfirmationStep(),
          ],
        ),
      ),
    );
  }

  Step _buildEnvironmentStep() {
    return Step(
      title: const LocaleText('Environment'),
      subtitle: Text(_isProduction ? 'Production' : 'Sandbox'),
      isActive: _currentStep >= 0,
      state: _currentStep > 0 ? StepState.complete : StepState.indexed,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LocaleText(
            'Select Environment',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(kPaddingMedium),
            decoration: BoxDecoration(
              color: kBlueColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kBlueColor),
            ),
            child: Column(
              children: [
                RadioListTile<bool>(
                  title: const Text('🧪 Sandbox (Testing)'),
                  subtitle: const Text('Use test credentials for development'),
                  value: false,
                  groupValue: _isProduction,
                  onChanged: (value) => setState(() => _isProduction = false),
                ),
                const Divider(),
                RadioListTile<bool>(
                  title: const Text('🏭 Production'),
                  subtitle:
                      const Text('Use real credentials for live transactions'),
                  value: true,
                  groupValue: _isProduction,
                  onChanged: (value) => setState(() => _isProduction = true),
                ),
              ],
            ),
          ),
          if (_isProduction) ...[
            const SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kOrangeColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kOrangeColor),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning, color: kOrangeColor),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Production mode will process real transactions and charge real money.',
                      style: TextStyle(color: kOrangeColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Step _buildCredentialsStep() {
    return Step(
      title: const LocaleText('Credentials'),
      subtitle: const Text('API Configuration'),
      isActive: _currentStep >= 1,
      state: _currentStep > 1 ? StepState.complete : StepState.indexed,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LocaleText(
            'Enter CardConnect API Credentials',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ReusableInput(
            controller: txtMerchantId,
            labelText: 'Merchant ID',
            hintText: 'Enter merchant ID',
            prefixIcon: Icons.store,
            errorText: _validationErrors['merchantId'],
          ),
          const SizedBox(height: 12),
          ReusableInput(
            controller: txtApiUsername,
            labelText: 'API Username',
            hintText: 'Enter API username',
            prefixIcon: Icons.person,
            errorText: _validationErrors['apiUsername'],
          ),
          const SizedBox(height: 12),
          ReusableInput(
            controller: txtApiPassword,
            labelText: 'API Password',
            hintText: 'Enter API password',
            prefixIcon: Icons.lock,
            eyeVisible: true,
            errorText: _validationErrors['apiPassword'],
          ),
          const SizedBox(height: 12),
          ReusableInput(
            controller: txtSiteId,
            labelText: 'Site ID',
            hintText: 'Enter site ID',
            prefixIcon: Icons.location_on,
            errorText: _validationErrors['siteId'],
          ),
          const SizedBox(height: 12),
          ReusableInput(
            controller: txtTerminalId,
            labelText: 'Terminal ID',
            hintText: 'Enter terminal ID',
            prefixIcon: Icons.computer,
            errorText: _validationErrors['terminalId'],
          ),
          const SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kBlueColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: kBlueColor),
            ),
            child: const Row(
              children: [
                Icon(Icons.info, color: kBlueColor),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Get your credentials from CardConnect merchant portal',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Step _buildTestConnectionStep() {
    return Step(
      title: const LocaleText('Test Connection'),
      subtitle: const Text('Verify Credentials'),
      isActive: _currentStep >= 2,
      state: _currentStep > 2 ? StepState.complete : StepState.indexed,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LocaleText(
            'Test Your Connection',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (_connectionStatus == null) ...[
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: kGreyColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kGreyColor.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.network_check, size: 64, color: kGreyColor),
                  const SizedBox(height: 16),
                  const Text(
                    'Test your credentials to verify the connection',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    onTap: _isTesting ? () {} : _testConnection,
                    widget: _isTesting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: kWhiteColor,
                            ),
                          )
                        : const Text(
                            'Test Connection',
                            style: TextStyle(color: kWhiteColor),
                          ),
                  ),
                ],
              ),
            ),
          ] else ...[
            Container(
              padding: EdgeInsets.all(kPaddingMedium),
              decoration: BoxDecoration(
                color: _connectionStatus!.isConnected
                    ? kGreenColor
                    : kRedColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _connectionStatus!.isConnected
                      ? kGreenColor
                      : kRedColor,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _connectionStatus!.isConnected
                        ? Icons.check_circle
                        : Icons.error,
                    size: 64,
                    color: _connectionStatus!.isConnected
                        ? kGreenColor
                        : kRedColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _connectionStatus!.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _connectionStatus!.isConnected
                          ? kGreenColor
                          : kRedColor,
                    ),
                  ),
                  if (_connectionStatus!.lastTested != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Tested: ${_formatDateTime(_connectionStatus!.lastTested!)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: kGreyColor.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  CustomButton(
                    onTap: _testConnection,
                    color: kOrangeColor,
                    widget: const Text(
                      'Test Again',
                      style: TextStyle(color: kWhiteColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Step _buildConfirmationStep() {
    return Step(
      title: const LocaleText('Confirm'),
      subtitle: const Text('Save Configuration'),
      isActive: _currentStep >= 3,
      state: _currentStep > 3 ? StepState.complete : StepState.indexed,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LocaleText(
            'Review Your Configuration',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(kPaddingMedium),
            decoration: BoxDecoration(
              color: kBlueColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kBlueColor),
            ),
            child: Column(
              children: [
                _buildReviewRow(
                    'Environment', _isProduction ? 'Production' : 'Sandbox'),
                _buildReviewRow('Merchant ID', _maskValue(txtMerchantId.text)),
                _buildReviewRow('API Username', txtApiUsername.text),
                _buildReviewRow(
                    'API Password', _maskValue(txtApiPassword.text)),
                _buildReviewRow('Site ID', txtSiteId.text),
                _buildReviewRow('Terminal ID', txtTerminalId.text),
                const Divider(height: 32),
                Row(
                  children: [
                    Icon(
                      _connectionStatus?.isConnected == true
                          ? Icons.check_circle
                          : Icons.warning,
                      color: _connectionStatus?.isConnected == true
                          ? kGreenColor
                          : kOrangeColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _connectionStatus?.isConnected == true
                            ? 'Connection verified ✓'
                            : 'Connection not tested',
                        style: TextStyle(
                          color: _connectionStatus?.isConnected == true
                              ? kGreenColor
                              : kOrangeColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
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

  Widget _buildControls(ControlsDetails details) {
    return Padding(
      padding: EdgeInsets.only(top: 16),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: CustomButton(
                onTap: details.onStepCancel ?? () {},
                color: kGreyColor,
                widget:
                    const Text('Back', style: TextStyle(color: kWhiteColor)),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 16),
          Expanded(
            child: CustomButton(
              onTap: _isSaving ? () {} : (details.onStepContinue ?? () {}),
              widget: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: kWhiteColor,
                      ),
                    )
                  : Text(
                      _currentStep == 3 ? 'Save & Finish' : 'Continue',
                      style: const TextStyle(color: kWhiteColor),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleStepContinue() async {
    if (_currentStep == 0) {
      // Environment step - just continue
      setState(() => _currentStep++);
    } else if (_currentStep == 1) {
      // Credentials step - validate before continuing
      if (_validateCredentials()) {
        setState(() => _currentStep++);
      }
    } else if (_currentStep == 2) {
      // Test connection step
      if (_connectionStatus?.isConnected == true) {
        setState(() => _currentStep++);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please test the connection before continuing'),
            backgroundColor: kOrangeColor,
          ),
        );
      }
    } else if (_currentStep == 3) {
      // Final step - save configuration
      await _saveConfiguration();
    }
  }

  void _handleStepCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  bool _validateCredentials() {
    final credentials = CardConnectCredentials(
      merchantId: txtMerchantId.text,
      apiUsername: txtApiUsername.text,
      apiPassword: txtApiPassword.text,
      siteId: txtSiteId.text,
      terminalId: txtTerminalId.text,
      isProduction: _isProduction,
    );

    final errors = CardConnectConfigManager.validateCredentials(credentials);

    setState(() {
      _validationErrors = errors;
    });

    if (errors.isEmpty) {
      return true;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix validation errors before continuing'),
          backgroundColor: kRedColor,
        ),
      );
      return false;
    }
  }

  Future<void> _testConnection() async {
    if (!_validateCredentials()) {
      return;
    }

    setState(() {
      _isTesting = true;
    });

    try {
      final credentials = CardConnectCredentials(
        merchantId: txtMerchantId.text,
        apiUsername: txtApiUsername.text,
        apiPassword: txtApiPassword.text,
        siteId: txtSiteId.text,
        terminalId: txtTerminalId.text,
        isProduction: _isProduction,
      );

      final service = CardConnectApiService(credentials: credentials);
      final status = await service.testConnection();

      setState(() {
        _connectionStatus = status;
        _isTesting = false;
      });

      if (status.isConnected) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Connection successful!'),
            backgroundColor: kGreenColor,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Connection failed: ${status.message}'),
            backgroundColor: kRedColor,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isTesting = false;
        _connectionStatus = CardConnectConnectionStatus.disconnected(
          message: 'Test error: ${e.toString()}',
        );
      });
    }
  }

  Future<void> _saveConfiguration() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final credentials = CardConnectCredentials(
        merchantId: txtMerchantId.text,
        apiUsername: txtApiUsername.text,
        apiPassword: txtApiPassword.text,
        siteId: txtSiteId.text,
        terminalId: txtTerminalId.text,
        isProduction: _isProduction,
      );

      final saved = await CardConnectConfigManager.saveCredentials(credentials);

      if (saved) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Configuration saved successfully!'),
            backgroundColor: kGreenColor,
          ),
        );

        // Navigate back after a short delay
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          Navigator.pop(context, true); // Return true to indicate success
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Failed to save configuration'),
            backgroundColor: kRedColor,
          ),
        );
        setState(() {
          _isSaving = false;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error: ${e.toString()}'),
          backgroundColor: kRedColor,
        ),
      );
      setState(() {
        _isSaving = false;
      });
    }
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
