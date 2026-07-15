import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/controllers/payments/payment_types_provider.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/payment_type.dart';

class AddOrEditPaymentTypePage extends ConsumerStatefulWidget {
  final bool isEdit;

  const AddOrEditPaymentTypePage({super.key, this.isEdit = false});

  @override
  ConsumerState<AddOrEditPaymentTypePage> createState() =>
      _AddOrEditPaymentTypePageState();
}

class _AddOrEditPaymentTypePageState
    extends ConsumerState<AddOrEditPaymentTypePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cardTypeController = TextEditingController();
  final _maxPaymentController = TextEditingController();
  final _minPaymentController = TextEditingController();
  final _chargePercentageController = TextEditingController();
  final _sortController = TextEditingController();
  final _keyCodeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _paymentCodeController = TextEditingController();

  PaymentTypeEnum _selectedPaymentType = PaymentTypeEnum.cash;
  bool _isActive = true;
  bool _visible = true;
  bool _endDay = true;
  bool _useSignature = false;
  bool _showSignature = false;
  String? _photoBase64;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      _loadExistingData();
    }
  }

  void _loadExistingData() {
    final paymentType = ref.read(selectedPaymentTypeProvider);
    if (paymentType != null) {
      _nameController.text = paymentType.name;
      _selectedPaymentType = paymentType.paymentTypeEnum;
      _isActive = paymentType.isActive;
      _visible = paymentType.visible;
      _endDay = paymentType.endDay;
      _useSignature = paymentType.useSignature;
      _showSignature = paymentType.showSignature;
      _photoBase64 = paymentType.photoBase64;
      _cardTypeController.text = paymentType.cardType ?? '';
      _maxPaymentController.text = paymentType.maxPaymentAmount.toString();
      _minPaymentController.text = paymentType.minPaymentAmount.toString();
      _chargePercentageController.text =
          paymentType.chargePercentage.toString();
      _sortController.text = paymentType.sort.toString();
      _keyCodeController.text = paymentType.keyCode.toString();
      _descriptionController.text = paymentType.description ?? '';
      _paymentCodeController.text = paymentType.paymentCode ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cardTypeController.dispose();
    _maxPaymentController.dispose();
    _minPaymentController.dispose();
    _chargePercentageController.dispose();
    _sortController.dispose();
    _keyCodeController.dispose();
    _descriptionController.dispose();
    _paymentCodeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );

    if (image != null) {
      final bytes = await File(image.path).readAsBytes();
      setState(() {
        _photoBase64 = base64Encode(bytes);
      });
    }
  }

  Future<void> _submit() async {
    final paymentType = ref.read(selectedPaymentTypeProvider);
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final paymentTypesNotifier = ref.read(paymentTypesProvider.notifier);
      final existingPaymentType = ref.read(selectedPaymentTypeProvider);
      final body = {
        "paymentTypeId": paymentType?.paymentTypeId??nullId,
        'name': _nameController.text.trim(),
        'paymentType': _selectedPaymentType.value,
        'maxPaymentAmount': double.tryParse(_maxPaymentController.text) ?? 0.0,
        'minPaymentAmount': double.tryParse(_minPaymentController.text) ?? 0.0,
        'chargePercentage':
            double.tryParse(_chargePercentageController.text) ?? 0.0,
        'isActive': _isActive,
        'visible': _visible,
        'endDay': _endDay,
        'useSignature': _useSignature,
        'showSignature': _showSignature,
        'sort': int.tryParse(_sortController.text) ?? 0,
        'keyCode': int.tryParse(_keyCodeController.text) ?? 0,
        if (_cardTypeController.text.isNotEmpty)
          'cardType': _cardTypeController.text.trim(),
        if (_descriptionController.text.isNotEmpty)
          'description': _descriptionController.text.trim(),
        if (_paymentCodeController.text.isNotEmpty)
          'paymentCode': _paymentCodeController.text.trim(),
        if (_photoBase64 != null) 'photo': _photoBase64,
        if (widget.isEdit && existingPaymentType != null)
          'paymentTypeId': existingPaymentType.paymentTypeId,
        "transactionEmployeeId": signedUser?.employeeId??nullId,
        "branchId": branchId,
        "companyId": signedBranch?["companyId"]??nullId,
      };

      final result = widget.isEdit
          ? await paymentTypesNotifier.updatePaymentType(body)
          : await paymentTypesNotifier.createPaymentType(body);

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        if (result['isSuccessful'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.isEdit
                    ? Locales.string(
                        context, 'payment_type_updated_successfully')
                    : Locales.string(
                        context, 'payment_type_created_successfully'),
              ),
              backgroundColor: kGreenColor,
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ??
                    Locales.string(context, 'failed_to_save_payment_type'),
              ),
              backgroundColor: kRedColor,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${Locales.string(context, 'error')}: ${e.toString()}'),
            backgroundColor: kRedColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: LocaleText(
          widget.isEdit ? 'edit_payment_type' : 'add_payment_type',
        ),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios, color: Theme.of(context).colorScheme.onSurface),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(kPaddingMedium),
          children: [
            // Name Field
            _buildSectionTitle(Locales.string(context, 'basic_information')),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: '${Locales.string(context, 'name')} *',
                hintText: Locales.string(context, 'enter_payment_type_name'),
                prefixIcon: const Icon(Icons.label),
                border: OutlineInputBorder(
                  borderRadius: appSurfaceRadius,
                ),
                filled: true,
                fillColor: kGreyColor.withValues(alpha: 0.05),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return Locales.string(context, 'please_enter_a_name');
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Payment Type Dropdown
            DropdownButtonFormField<PaymentTypeEnum>(
              initialValue: _selectedPaymentType,
              decoration: InputDecoration(
                labelText: '${Locales.string(context, 'payment_type')} *',
                prefixIcon: const Icon(Icons.category),
                border: OutlineInputBorder(
                  borderRadius: appSurfaceRadius,
                ),
                filled: true,
                fillColor: kGreyColor.withValues(alpha: 0.05),
              ),
              items: PaymentTypeEnum.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Row(
                    children: [
                      Icon(_getIconForType(type), size: 20),
                      const SizedBox(width: 12),
                      Text(type.label),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedPaymentType = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: Locales.string(context, 'description'),
                hintText: Locales.string(context, 'optional_description'),
                prefixIcon: const Icon(Icons.description),
                border: OutlineInputBorder(
                  borderRadius: appSurfaceRadius,
                ),
                filled: true,
                fillColor: kGreyColor.withValues(alpha: 0.05),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Payment Limits Section
            _buildSectionTitle(Locales.string(context, 'payment_limits')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minPaymentController,
                    decoration: InputDecoration(
                      labelText: Locales.string(context, 'min_amount'),
                      prefixIcon: const Icon(Icons.arrow_downward),
                      border: OutlineInputBorder(
                        borderRadius: appSurfaceRadius,
                      ),
                      filled: true,
                      fillColor: kGreyColor.withValues(alpha: 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _maxPaymentController,
                    decoration: InputDecoration(
                      labelText: Locales.string(context, 'max_amount'),
                      prefixIcon: const Icon(Icons.arrow_upward),
                      border: OutlineInputBorder(
                        borderRadius: appSurfaceRadius,
                      ),
                      filled: true,
                      fillColor: kGreyColor.withValues(alpha: 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _chargePercentageController,
              decoration: InputDecoration(
                labelText: Locales.string(context, 'charge_percentage'),
                hintText: '0.0',
                prefixIcon: const Icon(Icons.percent),
                border: OutlineInputBorder(
                  borderRadius: appSurfaceRadius,
                ),
                filled: true,
                fillColor: kGreyColor.withValues(alpha: 0.05),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),

            // Card Details (for card types)
            if (_selectedPaymentType == PaymentTypeEnum.creditCard ||
                _selectedPaymentType == PaymentTypeEnum.debitCard) ...[
              _buildSectionTitle(Locales.string(context, 'card_details')),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cardTypeController,
                decoration: InputDecoration(
                  labelText: Locales.string(context, 'card_type'),
                  hintText: Locales.string(context, 'card_type_hint'),
                  prefixIcon: const Icon(Icons.credit_card),
                  border: OutlineInputBorder(
                    borderRadius: appSurfaceRadius,
                  ),
                  filled: true,
                  fillColor: kGreyColor.withValues(alpha: 0.05),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Additional Settings
            _buildSectionTitle(Locales.string(context, 'additional_settings')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _sortController,
                    decoration: InputDecoration(
                      labelText: Locales.string(context, 'sort_order'),
                      prefixIcon: const Icon(Icons.sort),
                      border: OutlineInputBorder(
                        borderRadius: appSurfaceRadius,
                      ),
                      filled: true,
                      fillColor: kGreyColor.withValues(alpha: 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _keyCodeController,
                    decoration: InputDecoration(
                      labelText: Locales.string(context, 'key_code'),
                      prefixIcon: const Icon(Icons.keyboard),
                      border: OutlineInputBorder(
                        borderRadius: appSurfaceRadius,
                      ),
                      filled: true,
                      fillColor: kGreyColor.withValues(alpha: 0.05),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _paymentCodeController,
              decoration: InputDecoration(
                labelText: Locales.string(context, 'payment_code'),
                hintText: Locales.string(context, 'optional_code'),
                prefixIcon: const Icon(Icons.code),
                border: OutlineInputBorder(
                  borderRadius: appSurfaceRadius,
                ),
                filled: true,
                fillColor: kGreyColor.withValues(alpha: 0.05),
              ),
            ),
            const SizedBox(height: 24),

            // Image Section
            _buildSectionTitle(Locales.string(context, 'payment_type_image')),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: kGreyColor.withValues(alpha: 0.3)),
                  borderRadius: appSurfaceRadius,
                  color: kGreyColor.withValues(alpha: 0.05),
                ),
                child: _photoBase64 != null
                    ? ClipRRect(
                        borderRadius: appSurfaceRadius,
                        child: Image.memory(
                          base64Decode(_photoBase64!),
                          fit: BoxFit.cover,
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate,
                              size: 48, color: kGreyColor.withValues(alpha: 0.4)),
                          const SizedBox(height: 8),
                          Text(
                            Locales.string(context, 'tap_to_add_image'),
                            style: TextStyle(color: kGreyColor.withValues(alpha: 0.6)),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // Toggle Switches
            _buildSectionTitle(Locales.string(context, 'options')),
            const SizedBox(height: 12),
            _buildSwitchTile(
              Locales.string(context, 'active'),
              _isActive,
              (value) => setState(() => _isActive = value),
              Icons.check_circle,
            ),
            _buildSwitchTile(
              Locales.string(context, 'visible'),
              _visible,
              (value) => setState(() => _visible = value),
              Icons.visibility,
            ),
            _buildSwitchTile(
              Locales.string(context, 'end_of_day'),
              _endDay,
              (value) => setState(() => _endDay = value),
              Icons.event_available,
            ),
            _buildSwitchTile(
              Locales.string(context, 'use_signature'),
              _useSignature,
              (value) => setState(() => _useSignature = value),
              Icons.draw,
            ),
            _buildSwitchTile(
              Locales.string(context, 'show_signature'),
              _showSignature,
              (value) => setState(() => _showSignature = value),
              Icons.gesture,
            ),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: appSurfaceRadius,
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: kWhiteColor)
                    : Text(
                        Locales.string(
                            context, widget.isEdit ? 'update' : 'create'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: kWhiteColor,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    bool value,
    ValueChanged<bool> onChanged,
    IconData icon,
  ) {
    return Card(
      elevation: 0,
      color: kGreyColor.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: appSurfaceRadius,
      ),
      margin: EdgeInsets.only(bottom: 12),
      child: SwitchListTile(
        title: Text(title),
        value: value,
        onChanged: onChanged,
        secondary: Icon(icon),
        shape: RoundedRectangleBorder(
          borderRadius: appSurfaceRadius,
        ),
      ),
    );
  }

  IconData _getIconForType(PaymentTypeEnum type) {
    switch (type) {
      case PaymentTypeEnum.cash:
        return Icons.money;
      case PaymentTypeEnum.creditCard:
        return Icons.credit_card;
      case PaymentTypeEnum.debitCard:
        return Icons.credit_card;
      case PaymentTypeEnum.check:
        return Icons.receipt;
      case PaymentTypeEnum.account:
        return Icons.account_balance;
      case PaymentTypeEnum.giftCards:
        return Icons.card_giftcard;
      case PaymentTypeEnum.foodStamp:
        return Icons.local_dining;
      case PaymentTypeEnum.coupons:
        return Icons.local_offer;
      case PaymentTypeEnum.onlinePayment:
        return Icons.smartphone;
      default:
        return Icons.payment;
    }
  }
}
