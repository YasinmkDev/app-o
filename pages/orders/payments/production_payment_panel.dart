import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import '../../../models/payment_gateway.dart';
import '../../../services/enhanced_payment_processing_service.dart';
import '../../../widgets/custom_button.dart';
import '../../management/payment_gateway_settings/payment_gateway_settings.dart';
import '../../../features/payment_gateways/cardconnect/ui/cardconnect_dashboard.dart';

/// Production-Ready Payment Panel
/// Integrates with the enhanced payment processing service
class ProductionPaymentPanel extends ConsumerStatefulWidget {
  const ProductionPaymentPanel({
    Key? key,
    required this.totalOrder,
    required this.posPaymentTypes,
    required this.posCurrencyTypes,
    this.showSalesWithTips = false,
    this.showManualDiscount = false,
    this.onPayAdded,
  }) : super(key: key);

  final double totalOrder;
  final List posPaymentTypes;
  final List posCurrencyTypes;
  final bool showSalesWithTips;
  final bool showManualDiscount;
  final void Function(Map<String, dynamic> paymentLine)? onPayAdded;

  @override
  ConsumerState<ProductionPaymentPanel> createState() =>
      _ProductionPaymentPanelState();
}

class _ProductionPaymentPanelState
    extends ConsumerState<ProductionPaymentPanel> {
  final txtReceived = TextEditingController();

  bool _isLoading = false;
  bool _isProcessing = false;
  bool _testMode = false;
  List<PaymentGatewayConfig> _availableGateways = [];
  PaymentGatewayConfig? _selectedGateway;
  String? _currentCountryCode;
  String _statusMessage = '';
  Map<String, dynamic> _testResults = {};

  @override
  void initState() {
    super.initState();
    _loadAvailableGateways();
  }

  Future<void> _loadAvailableGateways() async {
    setState(() {
      _isLoading = true;
      _statusMessage = '';
    });

    try {
      print('Loading payment gateways...');
      final gateways =
          await EnhancedPaymentProcessingService.getAvailablePaymentOptions(
        countryCode: _currentCountryCode,
      );

      print('Loaded ${gateways.length} gateways');
      for (final gateway in gateways) {
        print('- ${gateway.name} (${gateway.type})');
      }

      setState(() {
        _availableGateways = gateways;
        _selectedGateway = gateways.isNotEmpty ? gateways.first : null;
        _isLoading = false;

        if (gateways.isEmpty) {
          _statusMessage =
              'No payment gateways available. Please configure gateways first.';
        } else {
          _statusMessage =
              'Found ${gateways.length} available payment gateway(s)';
        }
      });
    } catch (e) {
      print('Error loading payment gateways: $e');
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error loading payment gateways: $e';
        _availableGateways = [];
        _selectedGateway = null;
      });
    }
  }

  @override
  void dispose() {
    txtReceived.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(kPaddingMedium),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildTestModeToggle(),
            const SizedBox(height: 16),
            _buildStatusMessage(),
            const SizedBox(height: 16),
            _buildGatewaySelection(),
            const SizedBox(height: 16),
            _buildPaymentAmountInput(),
            const SizedBox(height: 16),
            _buildActionButtons(),
            const SizedBox(height: 16),
            _buildPaymentSummary(),
            if (_testMode) ...[
              const SizedBox(height: 16),
              _buildTestPanel(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusMessage() {
    if (_statusMessage.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _statusMessage.contains('Error')
            ? kRedColor
            : kGreenColor,
        borderRadius: appSurfaceRadius,
        border: Border.all(
          color: _statusMessage.contains('Error')
              ? kRedColor
              : kGreenColor,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _statusMessage.contains('Error') ? Icons.error : Icons.info,
            color: _statusMessage.contains('Error') ? kRedColor : kGreenColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _statusMessage,
              style: TextStyle(
                color: _statusMessage.contains('Error')
                    ? kRedColor
                    : kGreenColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGatewaySelection() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_availableGateways.isEmpty) {
      return Container(
        padding: EdgeInsets.all(kPaddingMedium),
        decoration: BoxDecoration(
          color: kOrangeColor,
          borderRadius: appSurfaceRadius,
          border: Border.all(color: kOrangeColor),
        ),
        child: Column(
          children: [
            const Icon(Icons.warning, color: kOrangeColor, size: 48),
            const SizedBox(height: 16),
            const LocaleText('No payment gateways configured',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const LocaleText(
              'Configure payment gateways to start processing payments',
              textAlign: TextAlign.center,
              style: TextStyle(color: kGreyColor),
            ),
            const SizedBox(height: 16),
            CustomButton(
              onTap: () => _showGatewayConfiguration(),
              widget: const LocaleText('Configure All Gateways',
                  style: TextStyle(color: kWhiteColor)),
            ),
            const SizedBox(height: 8),
            const LocaleText('or', style: TextStyle(color: kGreyColor)),
            const SizedBox(height: 8),
            CustomButton(
              onTap: _configureCardConnect,
              color: const Color(0xFF0066CC),
              widget: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.credit_card, color: kWhiteColor, size: 20),
                  const SizedBox(width: 8),
                  const LocaleText('Setup CardConnect',
                      style: TextStyle(color: kWhiteColor)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const LocaleText(
              'Select Payment Gateway',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: _loadAvailableGateways,
              icon: const Icon(Icons.refresh, size: 20),
              tooltip: 'Refresh Gateways',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
          decoration: BoxDecoration(
            border: Border.all(color: kGreyColor.withValues(alpha: 0.3)),
            borderRadius: appSurfaceRadius,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<PaymentGatewayConfig?>(
              value: _selectedGateway,
              isExpanded: true,
              hint: LocaleText('Select Payment Gateway'),
              items: _availableGateways.map((gateway) {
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
                      if (gateway.settings['isMandatory'] == true)
                        const Icon(Icons.lock, size: 16, color: kOrangeColor),
                      if (gateway.type == PaymentGatewayType.cardconnect)
                        const Icon(Icons.settings,
                            size: 16, color: kBlueColor),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedGateway = value;
                });
              },
            ),
          ),
        ),
        if (_selectedGateway?.type == PaymentGatewayType.cardconnect) ...[
          const SizedBox(height: 12),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kBlueColor,
              borderRadius: appSurfaceRadius,
              border: Border.all(color: kBlueColor),
            ),
            child: Row(
              children: [
                const Icon(Icons.info, color: kBlueColor, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: LocaleText(
                    'CardConnect selected',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                TextButton.icon(
                  onPressed: _configureCardConnect,
                  icon: const Icon(Icons.settings, size: 16),
                  label:
                      const LocaleText('Configure', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPaymentAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LocaleText(
          'Payment Amount',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: txtReceived,
          keyboardType: TextInputType.number,
          onChanged: (value) {
            // Clear status message when user starts typing
            if (_statusMessage.isNotEmpty &&
                !_statusMessage.contains('gateway')) {
              setState(() {
                _statusMessage = '';
              });
            }
          },
          decoration: InputDecoration(
            hintText: 'Enter amount',
            prefixText: '\$ ',
            border: OutlineInputBorder(
              borderRadius: appSurfaceRadius,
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
            onTap: _isProcessing ? () {} : () => _processPayment(),
            widget: _isProcessing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: kWhiteColor),
                  )
                : LocaleText(
                    _testMode ? 'Process Test Payment' : 'Process Payment',
                    style: const TextStyle(color: kWhiteColor),
                  ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: CustomButton(
            onTap: _testGateway,
            color: _testMode ? kGreenColor : kOrangeColor,
            widget: LocaleText(
              _testMode ? 'Quick Test' : 'Test Gateway',
              style: const TextStyle(color: kWhiteColor),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSummary() {
    final amount = double.tryParse(txtReceived.text) ?? 0.0;
    final remaining = widget.totalOrder - amount;

    return Container(
      padding: EdgeInsets.all(kPaddingMedium),
      decoration: BoxDecoration(
        color: kGreyColor.withValues(alpha: 0.1),
        borderRadius: appSurfaceRadius,
        border: Border.all(color: kGreyColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LocaleText(
            'Payment Summary',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
              'Total Order', '\$${widget.totalOrder.toStringAsFixed(2)}'),
          _buildSummaryRow('Payment Amount', '\$${amount.toStringAsFixed(2)}'),
          _buildSummaryRow('Remaining', '\$${remaining.toStringAsFixed(2)}'),
          if (_selectedGateway != null)
            _buildSummaryRow('Gateway', _selectedGateway!.name),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment() async {
    if (_selectedGateway == null) {
      setState(() {
        _statusMessage = 'Please select a payment gateway';
      });
      return;
    }

    final amount = double.tryParse(txtReceived.text);
    if (amount == null || amount <= 0) {
      setState(() {
        _statusMessage = 'Please enter a valid amount';
      });
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = 'Processing payment...';
    });

    try {
      final request = PaymentRequest(
        amount: amount,
        currency: 'USD',
        description: 'POS Payment',
        orderId: DateTime.now().millisecondsSinceEpoch.toString(),
      );

      final result = await EnhancedPaymentProcessingService.processPayment(
        request: request,
        gatewayId: _selectedGateway!.id,
        countryCode: _currentCountryCode,
      );

      if (result.success) {
        setState(() {
          _statusMessage =
              'Payment successful! Transaction ID: ${result.transactionId}';
        });

        // Call the onPayAdded callback
        widget.onPayAdded?.call({
          'payments_type_name': _selectedGateway!.name,
          'payment_type': _selectedGateway!.type.index,
          'amount': amount,
          'gateway_id': _selectedGateway!.id,
          'transaction_id': result.transactionId,
          'authorization_code': result.authorizationCode,
        });

        // Clear the input
        txtReceived.clear();
      } else {
        setState(() {
          _statusMessage = 'Payment failed: ${result.message}';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Payment error: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  Future<void> _testGateway() async {
    if (_selectedGateway == null) {
      setState(() {
        _statusMessage = 'Please select a payment gateway to test';
      });
      return;
    }

    setState(() {
      _statusMessage = 'Testing gateway...';
    });

    try {
      final result = await EnhancedPaymentProcessingService.testGateway(
          _selectedGateway!.id);

      if (result.success) {
        setState(() {
          _statusMessage = 'Gateway test successful: ${result.message}';
        });
      } else {
        setState(() {
          _statusMessage = 'Gateway test failed: ${result.message}';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Gateway test error: ${e.toString()}';
      });
    }
  }

  void _showGatewayConfiguration() {
    // Navigate to gateway configuration page
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PaymentGatewaySettingsPage(),
      ),
    ).then((_) {
      // Reload gateways after configuration
      _loadAvailableGateways();
    });
  }

  Widget _buildTestModeToggle() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kBlueColor,
        borderRadius: appSurfaceRadius,
        border: Border.all(color: kBlueColor),
      ),
      child: Row(
        children: [
          Icon(
            _testMode ? Icons.bug_report : Icons.bug_report_outlined,
            color: kBlueColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LocaleText(
              _testMode ? 'Test Mode Enabled' : 'Enable Test Mode',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: kBlueColor,
              ),
            ),
          ),
          Switch(
            value: _testMode,
            onChanged: (value) {
              setState(() {
                _testMode = value;
                if (!value) {
                  _testResults.clear();
                  _statusMessage = '';
                } else {
                  // Clear any previous status when enabling test mode
                  _statusMessage =
                      'Test mode enabled. Use test functions below.';
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTestPanel() {
    return Container(
      padding: EdgeInsets.all(kPaddingMedium),
      decoration: BoxDecoration(
        color: kOrangeColor,
        borderRadius: appSurfaceRadius,
        border: Border.all(color: kOrangeColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.science, color: kOrangeColor),
              const SizedBox(width: 8),
              const LocaleText(
                'Gateway Testing',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_testResults.isEmpty)
            const LocaleText(
                'No test results yet. Use "Test Gateway" button to test.')
          else
            _buildTestResults(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  onTap: _runComprehensiveTest,
                  color: kOrangeColor,
                  widget: const LocaleText(
                    'Run All Tests',
                    style: TextStyle(color: kWhiteColor),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: CustomButton(
                  onTap: _clearTestResults,
                  color: kGreyColor,
                  widget: const LocaleText(
                    'Clear Results',
                    style: TextStyle(color: kWhiteColor),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTestResults() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _testResults.entries.map((entry) {
        final isSuccess = entry.value['success'] == true;
        return Container(
          margin: EdgeInsets.only(bottom: 8),
          padding: EdgeInsets.all(kPaddingSmall),
          decoration: BoxDecoration(
            color: isSuccess ? kGreenColor : kRedColor,
            borderRadius: appSurfaceRadius,
            border: Border.all(
              color: isSuccess ? kGreenColor : kRedColor,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSuccess ? Icons.check_circle : Icons.error,
                color: isSuccess ? kGreenColor : kRedColor,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.key,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (entry.value['message'] != null)
                      Text(
                        entry.value['message'].toString(),
                        style: TextStyle(
                          fontSize: 12,
                          color: kGreyColor.withValues(alpha: 0.6),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Future<void> _runComprehensiveTest() async {
    setState(() {
      _statusMessage = 'Running comprehensive tests...';
      _testResults.clear();
    });

    try {
      // Test 1: Gateway availability
      final availableGateways =
          await EnhancedPaymentProcessingService.getAvailablePaymentOptions(
              countryCode: _currentCountryCode);
      _testResults['Gateway Availability'] = {
        'success': availableGateways.isNotEmpty,
        'message': 'Found ${availableGateways.length} available gateways',
      };

      // Test 2: Selected gateway functionality
      if (_selectedGateway != null) {
        final testResult = await EnhancedPaymentProcessingService.testGateway(
            _selectedGateway!.id);
        _testResults['Gateway Test (${_selectedGateway!.name})'] = {
          'success': testResult.success,
          'message': testResult.message,
        };
      }

      // Test 3: Payment processing simulation
      if (_selectedGateway != null) {
        final testRequest = PaymentRequest(
          amount: 1.0,
          currency: 'USD',
          description: 'Test Payment',
          orderId: 'test_${DateTime.now().millisecondsSinceEpoch}',
        );

        final processResult =
            await EnhancedPaymentProcessingService.processPayment(
          request: testRequest,
          gatewayId: _selectedGateway!.id,
          countryCode: _currentCountryCode,
        );

        _testResults['Payment Processing'] = {
          'success': processResult.success,
          'message': 'Transaction ID: ${processResult.transactionId}',
        };
      }

      setState(() {
        _statusMessage = 'Comprehensive tests completed!';
      });
    } catch (e) {
      _testResults['Test Error'] = {
        'success': false,
        'message': e.toString(),
      };
      setState(() {
        _statusMessage = 'Test error: $e';
      });
    }
  }

  void _clearTestResults() {
    setState(() {
      _testResults.clear();
      _statusMessage = 'Test results cleared';
    });
  }

  void _configureCardConnect() {
    // Navigate to CardConnect dashboard
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CardConnectDashboard(),
      ),
    ).then((_) {
      // Reload gateways after configuration
      _loadAvailableGateways();
    });
  }
}
