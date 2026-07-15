# UI Integration Guide for New Order Features

## Overview
This guide shows how to integrate the new order management features into the Flutter POS UI components.

## New Dialogs Available
All dialogs are located in: `widgets/dialogs/order_action_dialogs.dart`

### 1. ChangeCustomerDialog
**Purpose**: Allow changing the customer on an active order

**Usage**:
```dart
import 'package:resturantpos/widgets/dialogs/order_action_dialogs.dart';
import 'package:resturantpos/repositories/orders/order_repository.dart';

// Show dialog
showDialog(
  context: context,
  builder: (_) => ChangeCustomerDialog(
    currentOrder: orderData,
    customerList: customersList,
    onConfirm: (newCustomerId) async {
      try {
        final repo = OrderRepository();
        final result = await repo.changeCustomer(
          orderId: orderData['order_id'],
          customerId: newCustomerId,
        );
        if (result['isSuccessful']) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Customer updated successfully')),
          );
          // Refresh order data
          setState(() => orderData = result['data']);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'])),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    },
  ),
);
```

### 2. ChangeSalesmanDialog
**Purpose**: Change the salesperson on an order

**Usage**:
```dart
showDialog(
  context: context,
  builder: (_) => ChangeSalesmanDialog(
    currentOrder: orderData,
    employeeList: employeesList, // List<Employee>
    onConfirm: (newEmployeeId) async {
      try {
        final repo = OrderRepository();
        final result = await repo.changeSalesman(
          orderId: orderData['order_id'],
          saleEmployeeId: newEmployeeId,
        );
        if (result['isSuccessful']) {
          // Refresh order
          setState(() => orderData = result['data']);
        }
      } catch (e) {
        // Handle error
      }
    },
  ),
);
```

### 3. ApplyDiscountDialog
**Purpose**: Apply a discount to the entire order

**Usage**:
```dart
showDialog(
  context: context,
  builder: (_) => ApplyDiscountDialog(
    currentOrder: orderData,
    discountList: discountsList,
    onConfirm: (discountId) async {
      try {
        final repo = OrderRepository();
        final result = await repo.applyDiscount(
          orderId: orderData['order_id'],
          discountId: discountId,
        );
        if (result['isSuccessful']) {
          // Refresh order with new totals
          setState(() => orderData = result['data']);
        }
      } catch (e) {
        // Handle error
      }
    },
  ),
);
```

### 4. AddGenericProductDialog
**Purpose**: Add a custom/generic product to an order

**Usage**:
```dart
showDialog(
  context: context,
  builder: (_) => AddGenericProductDialog(
    currentOrder: orderData,
    onConfirm: (productData) async {
      try {
        final repo = OrderRepository();
        final result = await repo.addGenericProduct(
          orderId: orderData['order_id'],
          name: productData['name'],
          quantity: productData['quantity'],
          price: productData['price'],
          description: productData['description'],
          barcode: productData['barcode'],
        );
        if (result['isSuccessful']) {
          // Refresh order with new line
          setState(() => orderData = result['data']);
        }
      } catch (e) {
        // Handle error
      }
    },
  ),
);
```

## Integration Points in Existing Pages

### NewOrderScreen / NewOrderMobileScreen
**File**: `pages/orders/new_order.dart` / `pages/orders/new_order_mobile.dart`

**Add buttons in order detail section**:
1. "Change Customer" button → shows ChangeCustomerDialog
2. "Change Salesman" button → shows ChangeSalesmanDialog
3. "Apply Discount" button → shows ApplyDiscountDialog
4. "Add Product" button → shows AddGenericProductDialog

**Example implementation**:
```dart
// In build() method, add to order controls bar or order info panel:
Row(
  children: [
    CustomButton(
      onTap: () => _showChangeCustomerDialog(),
      widget: LocaleText('change_customer', style: textNormalStyle),
    ),
    CustomButton(
      onTap: () => _showChangeSalesmanDialog(),
      widget: LocaleText('change_salesman', style: textNormalStyle),
    ),
    CustomButton(
      onTap: () => _showApplyDiscountDialog(),
      widget: LocaleText('apply_discount', style: textNormalStyle),
    ),
    CustomButton(
      onTap: () => _showAddGenericProductDialog(),
      widget: LocaleText('add_generic_product', style: textNormalStyle),
    ),
  ],
),

// Add helper methods:
void _showChangeCustomerDialog() async {
  final customers = await fetchCustomers(); // Implement fetching
  showDialog(
    context: context,
    builder: (_) => ChangeCustomerDialog(
      currentOrder: currentOrder,
      customerList: customers,
      onConfirm: (customerId) async {
        await _changeCustomer(customerId);
      },
    ),
  );
}

// Similar methods for other dialogs...
```

### OrderView/OrderCard (History/List screens)
**File**: `pages/orders/order_view.dart` or list components

**Add context menu option**:
- When viewing order details in history, show action buttons
- Only enable relevant buttons based on order status

### Restaurant Table Operations
**File**: `pages/restaurant/table_orderlines.dart` or table UI

**Note**: Table merge fixes are automatic. No UI changes needed for:
- SetWaiter (already works with merged tables)
- CheckOutTable (fixed backend, same UI call)

**Just verify existing code still works**:
```dart
// Existing code should still work:
await checkOutTable(tableId, branchId, employeeId);
```

## Order Line Operations

### Remove Order Line with Deletion Report
**File**: Any component showing order lines

**Updated signature**:
```dart
// Old way (still works):
await removeOrderLine(orderLineId, reason, context);

// New way with deletion report:
final repo = OrderRepository();
final result = await repo.removeOrderLineWithReport(
  orderLineId: lineId,
  reason: 'Customer request',
  printDeletionReport: true, // NEW FLAG
);
```

**UI implementation**:
```dart
// In order line component, add checkbox option:
CheckboxListTile(
  title: Text('Print deletion report'),
  value: printReport,
  onChanged: (val) => setState(() => printReport = val ?? false),
),

// Then pass to API:
await removeOrderLineWithReport(
  orderLineId: lineId,
  reason: reason,
  printDeletionReport: printReport,
);
```

## Data Models / Request Schemas

### For reference, the request schemas are:

**ChangeCustomerRequest**
```
{
  "orderId": "uuid",
  "customerId": "uuid"
}
```

**ChangeSalesmanRequest**
```
{
  "orderId": "uuid",
  "saleEmployeeId": "uuid"
}
```

**ApplyDiscountRequest**
```
{
  "orderId": "uuid",
  "discountId": "uuid"
}
```

**AddGenericProductRequest**
```
{
  "orderId": "uuid",
  "name": "string",
  "quantity": 1.0,
  "price": 3.50,                    // optional
  "priceWithTax": 4.20,             // optional
  "description": "string",          // optional
  "taxId": "uuid",                  // optional
  "menuCategoryId": "uuid",         // optional
  "cost": 1.00,                     // optional
  "barcode": "string",              // optional
  "upcSku": "string",               // optional
  "customerSplit": "Guest-1"        // optional
}
```

## Error Handling

All new methods return a Map with standardized response:
```dart
{
  'isSuccessful': bool,
  'data': Map<String, dynamic> (updated order or new order data),
  'message': String (error/success message)
}
```

**Recommended error handling pattern**:
```dart
try {
  final result = await repo.changeCustomer(...);
  if (result['isSuccessful']) {
    // Update UI with result['data']
  } else {
    // Show error: result['message']
  }
} catch (e) {
  // Network error or parsing error
  // Show generic error message
}
```

## Localization Notes

Add these keys to your localization files:
- `change_customer` / `cambiar_cliente`
- `change_salesman` / `cambiar_vendedor`
- `apply_discount` / `aplicar_descuento`
- `add_generic_product` / `agregar_producto_generico`
- `add_product` / `agregar_producto` (if not already present)

## Testing Checklist

- [ ] Change customer on active order
- [ ] Verify order totals recalculate
- [ ] Change salesman on active order
- [ ] Apply discount and verify totals update
- [ ] Add generic product with price
- [ ] Add generic product without price
- [ ] Remove order line with deletion report flag
- [ ] Test with merged tables (checkout)
- [ ] Test set waiter on merged table

## Known Limitations

1. **System Parameters Caching**: `AddGenericProduct` reloads system parameters from company/branch context. This is automatic in the API but ensure the order's company context is available in the request.

2. **Merged Tables**: Table operations are now fixed in the backend. If you still see 409 errors for `MergeTables`, `ChangeTable`, or `MoveGuest`, provide:
   - Exact request body
   - Exact error response
   - Source/destination table IDs
   - Current database state

3. **Pricing Calculation**: Price validation is performed by the backend. Ensure taxes are configured correctly in the administration settings.

## Backend Validation Status

✅ ChangeCustomer - Production Ready
✅ ChangeSalesman - Production Ready  
✅ ApplyDiscount - Production Ready
✅ AddGenericProduct - Production Ready (Fixed pricing cache issue)
✅ RemoveOrderline with printDeletionReport - Production Ready
✅ CheckOutTable (merged tables) - Fixed and Tested
✅ SetWaiter (merged tables) - Fixed and Tested
⚠️  MergeTables - Pass, needs failure scenarios for debugging
❓ ChangeTable - Needs debug info if failing
❓ MoveGuest - Needs debug info if failing

## Support

For issues integrating these features:
1. Check the IMPLEMENTATION_ANALYSIS.md for backend details
2. Review the UI_INTEGRATION_GUIDE.md (this file) for implementation patterns
3. Ensure all Order/Employee/Customer lists are fetched and available
4. Verify error messages from API for debugging
5. Contact backend team if API returns 400/500 errors
