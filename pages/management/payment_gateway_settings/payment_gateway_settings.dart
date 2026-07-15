import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../models/payment_gateway.dart';
import '../../../services/payment_gateway_factory.dart';
import '../../../services/country_detection_service.dart';
import '../../../widgets/custom_button.dart';
import '../../../constants.dart';
import '../../../features/payment_gateways/cardconnect/ui/cardconnect_dashboard.dart';

/// Payment Gateway Settings Page
/// Implements the exact design from the boss
class PaymentGatewaySettingsPage extends ConsumerStatefulWidget {
  const PaymentGatewaySettingsPage({Key? key}) : super(key: key);

  @override
  ConsumerState<PaymentGatewaySettingsPage> createState() =>
      _PaymentGatewaySettingsPageState();
}

class _PaymentGatewaySettingsPageState
    extends ConsumerState<PaymentGatewaySettingsPage> {
  bool _integrationWithPaymentProcess = true;
  bool _integrationWithGlobalGateways = false;

  PaymentGatewayConfig? _selectedPaymentProcessor;
  PaymentGatewayConfig? _selectedGlobalGateway;

  CountryCode _selectedCountry = CountryCode.usa;
  List<PaymentGatewayConfig> _availablePaymentProcessors = [];
  List<PaymentGatewayConfig> _availableGlobalGateways = [];

  bool _isLoading = true;
  Map<String, dynamic>? _paymentOptionsSummary;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await PaymentGatewayFactory.initialize();
      await _loadPaymentOptions();
    } catch (e) {
      print('Error initializing payment gateway settings: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadPaymentOptions() async {
    final summary = await PaymentGatewayFactory.getPaymentOptionsSummary();
    final country = PaymentGatewayFactory.getCurrentCountry();

    setState(() {
      _paymentOptionsSummary = summary;
      _selectedCountry = country ?? CountryCode.usa;
      _availablePaymentProcessors =
          PaymentGatewayFactory.getPaymentProcessors();
      _availableGlobalGateways = PaymentGatewayFactory.getGlobalGateways();
      _integrationWithPaymentProcess =
          PaymentGatewayFactory.isPaymentProcessIntegrationEnabled();
      _integrationWithGlobalGateways =
          PaymentGatewayFactory.isGlobalGatewayIntegrationEnabled();

      // Set default selections
      _selectedPaymentProcessor = _availablePaymentProcessors.isNotEmpty
          ? _availablePaymentProcessors.first
          : null;
      _selectedGlobalGateway = _availableGlobalGateways.isNotEmpty
          ? _availableGlobalGateways.first
          : null;
    });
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
        title: const LocaleText(
          'payment_gateway_settings',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _initializeData,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCountrySelector(),
            const SizedBox(height: 20),
            _buildPaymentProcessIntegration(),
            const SizedBox(height: 20),
            _buildGlobalGatewayIntegration(),
            const SizedBox(height: 20),
            _buildPaymentOptionsSummary(),
            const SizedBox(height: 20),
            _buildQuickAccessCards(),
            const SizedBox(height: 20),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildCountrySelector() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LocaleText(
              'country_selection',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  CountryDetectionService.getCountryFlag(_selectedCountry),
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 8),
                Text(
                  CountryDetectionService.getCountryName(_selectedCountry),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                CustomButton(
                  onTap: _showCountrySelector,
                  widget: const LocaleText(
                    'change_country',
                    style: TextStyle(color: kWhiteColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentProcessIntegration() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: _integrationWithPaymentProcess,
                  onChanged: (value) {
                    setState(() {
                      _integrationWithPaymentProcess = value ?? false;
                    });
                  },
                ),
                const LocaleText(
                  'integration_with_payment_process',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            if (_integrationWithPaymentProcess) ...[
              const SizedBox(height: 12),
              const LocaleText(
                'choose_payment_processor',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
                decoration: BoxDecoration(
                  border: Border.all(color: kGreyColor.withValues(alpha: 0.3)),
                  borderRadius: appSurfaceRadius,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<PaymentGatewayConfig?>(
                    value: _selectedPaymentProcessor,
                    isExpanded: true,
                    hint: const LocaleText('select_payment_processor'),
                    items: _availablePaymentProcessors.map((processor) {
                      return DropdownMenuItem<PaymentGatewayConfig?>(
                        value: processor,
                        child: Row(
                          children: [
                            if (processor.iconPath != null) ...[
                              Image.asset(
                                processor.iconPath!,
                                width: 24,
                                height: 24,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.payment, size: 24),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Text(
                                processor.name,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                            if (processor.settings['isMandatory'] == true)
                              const Icon(Icons.lock,
                                  size: 16, color: kOrangeColor),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedPaymentProcessor = value;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _buildPaymentProcessorInfo(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentProcessorInfo() {
    if (_selectedPaymentProcessor == null) return const SizedBox.shrink();

    final processor = _selectedPaymentProcessor!;
    final isCredibanco = processor.type == PaymentGatewayType.credibanco;

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kGreyColor.withValues(alpha: 0.1),
        borderRadius: appSurfaceRadius,
        border: Border.all(color: kGreyColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isCredibanco) ...[
            const LocaleText(
              'credibanco_special_rules',
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: kOrangeColor),
            ),
            const SizedBox(height: 4),
            Text(
              Locales.string(context, 'credibanco_rules_bullets'),
              style: const TextStyle(fontSize: 13, height: 1.35),
            ),
          ] else ...[
            Text(
              '${Locales.string(context, 'payment_processor_available_for')} ${processor.supportedCountries.map((c) => CountryDetectionService.getCountryName(c)).join(', ')}',
              style: const TextStyle(fontSize: 12, color: kGreyColor),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGlobalGatewayIntegration() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Checkbox(
                  value: _integrationWithGlobalGateways,
                  onChanged: (value) {
                    setState(() {
                      _integrationWithGlobalGateways = value ?? false;
                    });
                  },
                ),
                const LocaleText(
                  'integration_with_global_gateways',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            if (_integrationWithGlobalGateways) ...[
              const SizedBox(height: 12),
              const LocaleText(
                'choose_global_gateway',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
                decoration: BoxDecoration(
                  border: Border.all(color: kGreyColor.withValues(alpha: 0.3)),
                  borderRadius: appSurfaceRadius,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<PaymentGatewayConfig?>(
                    value: _selectedGlobalGateway,
                    isExpanded: true,
                    hint: const LocaleText('select_global_gateway'),
                    items: _availableGlobalGateways.map((gateway) {
                      return DropdownMenuItem<PaymentGatewayConfig?>(
                        value: gateway,
                        child: Row(
                          children: [
                            if (gateway.iconPath != null) ...[
                              Image.asset(
                                gateway.iconPath!,
                                width: 24,
                                height: 24,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.payment, size: 24),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Text(
                                gateway.name,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedGlobalGateway = value;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                Locales.string(context, 'global_gateway_options_hint'),
                style: const TextStyle(fontSize: 12, color: kGreyColor),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOptionsSummary() {
    if (_paymentOptionsSummary == null) return const SizedBox.shrink();

    final summary = _paymentOptionsSummary!;
    final country = summary['country'];
    final device = summary['device'];
    final availableOptions = summary['availableOptions'];

    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LocaleText(
              'payment_options_summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildSummaryRow(
              context,
              'country',
              '${country['flag']} ${country['name']}',
            ),
            _buildSummaryRow(
              context,
              'payment_summary_device_model',
              device['model'].toString(),
            ),
            _buildSummaryRow(
              context,
              'payment_summary_credibanco_supported',
              Locales.string(
                context,
                device['credibancoSupported'] == true ? 'yes' : 'no',
              ),
            ),
            _buildSummaryRow(
              context,
              'payment_summary_payment_processors',
              '${availableOptions['paymentProcessors']}',
            ),
            _buildSummaryRow(
              context,
              'payment_summary_global_gateways',
              '${availableOptions['globalGateways']}',
            ),
            _buildSummaryRow(
              context,
              'payment_summary_total_options',
              '${availableOptions['total']}',
            ),
            if (availableOptions['credibancoMandatory'] == true)
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: LocaleText(
                  'credibanco_is_mandatory_for_this_country_device',
                  style: TextStyle(
                    color: kOrangeColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String labelKey,
    String value,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              Locales.string(context, labelKey),
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(color: kGreyColor),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LocaleText(
          'quick_access',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          child: InkWell(
            onTap: _openCardConnectDashboard,
            borderRadius: appSurfaceRadius,
            child: Padding(
              padding: EdgeInsets.all(kPaddingMedium),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFF0066CC).withValues(alpha: 0.1),
                      borderRadius: appSurfaceRadius,
                    ),
                    child: const Icon(
                      Icons.credit_card,
                      color: Color(0xFF0066CC),
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const LocaleText(
                          'cardconnect_title',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        LocaleText(
                          'cardconnect_configure_subtitle',
                          style: TextStyle(
                            fontSize: 12,
                            color: kGreyColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            onTap: _saveSettings,
            widget: const LocaleText(
              'save_settings',
              style: TextStyle(color: kWhiteColor),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: CustomButton(
            onTap: _testPaymentGateway,
            color: kOrangeColor,
            widget: const LocaleText(
              'test_payment_gateway',
              style: TextStyle(color: kWhiteColor),
            ),
          ),
        ),
      ],
    );
  }

  void _openCardConnectDashboard() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CardConnectDashboard(),
      ),
    ).then((_) {
      // Reload settings after dashboard closes
      _initializeData();
    });
  }

  void _showCountrySelector() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocaleText('select_country'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: CountryCode.values.map((country) {
            return ListTile(
              leading: Text(
                CountryDetectionService.getCountryFlag(country),
                style: const TextStyle(fontSize: 24),
              ),
              title: Text(CountryDetectionService.getCountryName(country)),
              onTap: () {
                setState(() {
                  _selectedCountry = country;
                });
                PaymentGatewayFactory.setCountry(country);
                _loadPaymentOptions();
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _saveSettings() {
    // TODO: Implement save settings to backend
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: LocaleText('settings_saved_successfully'),
        backgroundColor: kGreenColor,
      ),
    );
  }

  void _testPaymentGateway() {
    // TODO: Implement payment gateway testing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: LocaleText('payment_gateway_test_initiated'),
        backgroundColor: kBlueColor,
      ),
    );
  }
}
