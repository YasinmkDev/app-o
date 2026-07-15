import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import '../../constants.dart';
import '../../global/global_vars.dart';
import '../../models/employee.dart';
import '../../utils.dart';
import '../custom_button.dart';

/// Dialog to change the customer on an active order
class ChangeCustomerDialog extends StatefulWidget {
  final Map<String, dynamic> currentOrder;
  final List<dynamic> customerList;
  final Function(String customerId) onConfirm;

  const ChangeCustomerDialog({
    Key? key,
    required this.currentOrder,
    required this.customerList,
    required this.onConfirm,
  }) : super(key: key);

  @override
  State<ChangeCustomerDialog> createState() => _ChangeCustomerDialogState();
}

class _ChangeCustomerDialogState extends State<ChangeCustomerDialog> {
  late String selectedCustomerId;
  late TextEditingController searchController;
  List<dynamic> filteredCustomers = [];

  @override
  void initState() {
    super.initState();
    selectedCustomerId = widget.currentOrder['customer_id'] ?? widget.currentOrder['customerId'] ?? '';
    searchController = TextEditingController();
    filteredCustomers = List.from(widget.customerList);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _filterCustomers(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredCustomers = List.from(widget.customerList);
      } else {
        filteredCustomers = widget.customerList
            .where((c) =>
                (c['customerName'] ?? c['name'] ?? '').toString().toLowerCase().contains(query.toLowerCase()) ||
                (c['phone'] ?? '').toString().toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: LocaleText('change_customer', style: textNormalStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search customer...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onChanged: _filterCustomers,
            ),
            SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 300),
              child: ListView.builder(
                itemCount: filteredCustomers.length,
                itemBuilder: (context, index) {
                  final customer = filteredCustomers[index];
                  final customerId = customer['customerId'] ?? customer['customer_id'] ?? '';
                  final name = customer['customerName'] ?? customer['name'] ?? 'Unknown';
                  final isSelected = customerId == selectedCustomerId;

                  return ListTile(
                    selected: isSelected,
                    selectedTileColor: kPrimaryColor.withValues(alpha: 0.1),
                    title: Text(name.toString()),
                    subtitle: Text((customer['phone'] ?? '').toString()),
                    onTap: () {
                      setState(() => selectedCustomerId = customerId);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: LocaleText('cancel', style: textNormalStyle.copyWith(color: kWhiteColor)),
        ),
        TextButton(
          onPressed: (selectedCustomerId.isNotEmpty && selectedCustomerId != (widget.currentOrder['customer_id'] ?? widget.currentOrder['customerId']))
              ? () {
                  Navigator.pop(context);
                  widget.onConfirm(selectedCustomerId);
                }
              : null,
          child: LocaleText('confirm', style: textNormalStyle.copyWith(color: kWhiteColor)),
        ),
      ],
    );
  }
}

/// Dialog to change the salesman on an active order
class ChangeSalesmanDialog extends StatefulWidget {
  final Map<String, dynamic> currentOrder;
  final List<Employee> employeeList;
  final Function(String employeeId) onConfirm;

  const ChangeSalesmanDialog({
    Key? key,
    required this.currentOrder,
    required this.employeeList,
    required this.onConfirm,
  }) : super(key: key);

  @override
  State<ChangeSalesmanDialog> createState() => _ChangeSalesmanDialogState();
}

class _ChangeSalesmanDialogState extends State<ChangeSalesmanDialog> {
  late String selectedEmployeeId;
  late TextEditingController searchController;
  List<Employee> filteredEmployees = [];

  @override
  void initState() {
    super.initState();
    selectedEmployeeId = widget.currentOrder['sale_employee_id'] ?? widget.currentOrder['saleEmployeeId'] ?? '';
    searchController = TextEditingController();
    filteredEmployees = List.from(widget.employeeList);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _filterEmployees(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredEmployees = List.from(widget.employeeList);
      } else {
        filteredEmployees = widget.employeeList
            .where((e) =>
                (e.employeeName ?? '').toLowerCase().contains(query.toLowerCase()) ||
                (e.firstName ?? '').toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: LocaleText('change_salesman', style: textNormalStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search employee...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onChanged: _filterEmployees,
            ),
            SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 300),
              child: ListView.builder(
                itemCount: filteredEmployees.length,
                itemBuilder: (context, index) {
                  final employee = filteredEmployees[index];
                  final employeeId = employee.employeeId ?? '';
                  final isSelected = employeeId == selectedEmployeeId;

                  return ListTile(
                    selected: isSelected,
                    selectedTileColor: kPrimaryColor.withValues(alpha: 0.1),
                    title: Text(employee.employeeName ?? ''),
                    onTap: () {
                      setState(() => selectedEmployeeId = employeeId);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: LocaleText('cancel', style: textNormalStyle.copyWith(color: kWhiteColor)),
        ),
        TextButton(
          onPressed: (selectedEmployeeId.isNotEmpty && selectedEmployeeId != (widget.currentOrder['sale_employee_id'] ?? widget.currentOrder['saleEmployeeId']))
              ? () {
                  Navigator.pop(context);
                  widget.onConfirm(selectedEmployeeId);
                }
              : null,
          child: LocaleText('confirm', style: textNormalStyle.copyWith(color: kWhiteColor)),
        ),
      ],
    );
  }
}

/// Dialog to apply a discount to an order
class ApplyDiscountDialog extends StatefulWidget {
  final Map<String, dynamic> currentOrder;
  final List<dynamic> discountList;
  final Function(String discountId) onConfirm;

  const ApplyDiscountDialog({
    Key? key,
    required this.currentOrder,
    required this.discountList,
    required this.onConfirm,
  }) : super(key: key);

  @override
  State<ApplyDiscountDialog> createState() => _ApplyDiscountDialogState();
}

class _ApplyDiscountDialogState extends State<ApplyDiscountDialog> {
  late String selectedDiscountId;
  late TextEditingController searchController;
  List<dynamic> filteredDiscounts = [];

  @override
  void initState() {
    super.initState();
    selectedDiscountId = '';
    searchController = TextEditingController();
    filteredDiscounts = List.from(widget.discountList);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _filterDiscounts(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredDiscounts = List.from(widget.discountList);
      } else {
        filteredDiscounts = widget.discountList
            .where((d) =>
                (d['discountName'] ?? d['name'] ?? '').toString().toLowerCase().contains(query.toLowerCase()) ||
                (d['description'] ?? '').toString().toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: LocaleText('apply_discount', style: textNormalStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 18)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search discount...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onChanged: _filterDiscounts,
            ),
            SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 300),
              child: ListView.builder(
                itemCount: filteredDiscounts.length,
                itemBuilder: (context, index) {
                  final discount = filteredDiscounts[index];
                  final discountId = discount['discountId'] ?? discount['discount_id'] ?? '';
                  final name = discount['discountName'] ?? discount['name'] ?? 'Unknown';
                  final value = discount['value'] ?? discount['percentage'] ?? '0';
                  final isSelected = discountId == selectedDiscountId;

                  return ListTile(
                    selected: isSelected,
                    selectedTileColor: kPrimaryColor.withValues(alpha: 0.1),
                    title: Text(name.toString()),
                    subtitle: Text('Value: $value'),
                    onTap: () {
                      setState(() => selectedDiscountId = discountId);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: LocaleText('cancel', style: textNormalStyle.copyWith(color: kWhiteColor)),
        ),
        TextButton(
          onPressed: selectedDiscountId.isNotEmpty
              ? () {
                  Navigator.pop(context);
                  widget.onConfirm(selectedDiscountId);
                }
              : null,
          child: LocaleText('apply', style: textNormalStyle.copyWith(color: kWhiteColor)),
        ),
      ],
    );
  }
}

/// Dialog to add a generic product to an order
class AddGenericProductDialog extends StatefulWidget {
  final Map<String, dynamic> currentOrder;
  final Function(Map<String, dynamic> productData) onConfirm;

  const AddGenericProductDialog({
    Key? key,
    required this.currentOrder,
    required this.onConfirm,
  }) : super(key: key);

  @override
  State<AddGenericProductDialog> createState() => _AddGenericProductDialogState();
}

class _AddGenericProductDialogState extends State<AddGenericProductDialog> {
  late TextEditingController nameController;
  late TextEditingController quantityController;
  late TextEditingController priceController;
  late TextEditingController descriptionController;
  late TextEditingController barcodeController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    quantityController = TextEditingController(text: '1');
    priceController = TextEditingController();
    descriptionController = TextEditingController();
    barcodeController = TextEditingController();
  }

  @override
  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    priceController.dispose();
    descriptionController.dispose();
    barcodeController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    if (nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Product name is required')),
      );
      return false;
    }
    if (quantityController.text.isEmpty || double.tryParse(quantityController.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Valid quantity is required')),
      );
      return false;
    }
    if (priceController.text.isNotEmpty && double.tryParse(priceController.text) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Valid price is required')),
      );
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: LocaleText('add_generic_product', style: textTitleStyle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Product Name *',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: quantityController,
                    decoration: InputDecoration(
                      labelText: 'Quantity *',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: priceController,
                    decoration: InputDecoration(
                      labelText: 'Price',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              maxLines: 3,
            ),
            SizedBox(height: 12),
            TextField(
              controller: barcodeController,
              decoration: InputDecoration(
                labelText: 'Barcode/SKU',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        CustomButton(
          onTap: () => Navigator.pop(context),
          widget: LocaleText('cancel', style: textNormalStyle.copyWith(color: kWhiteColor)),
        ),
        CustomButton(
          onTap: () {
            if (_validateForm()) {
              final productData = {
                'name': nameController.text,
                'quantity': double.parse(quantityController.text),
                'price': priceController.text.isNotEmpty ? double.parse(priceController.text) : null,
                'description': descriptionController.text.isNotEmpty ? descriptionController.text : null,
                'barcode': barcodeController.text.isNotEmpty ? barcodeController.text : null,
              };
              Navigator.pop(context);
              widget.onConfirm(productData);
            }
          },
          widget: LocaleText('add', style: textNormalStyle.copyWith(color: kWhiteColor)),
        ),
      ],
    );
  }
}
