# Integration Checklist - New Backend Features

## Quick Reference

### What's Been Done ✅
- [x] Backend endpoints implemented (CIZARO API v1.3.00+)
- [x] API wrappers added to Flutter (`api_services.dart`)
- [x] Repository methods added (`OrderRepository`)
- [x] UI dialog components created (`order_action_dialogs.dart`)
- [x] Documentation completed

### What Needs to be Done (Next Phase)
- [ ] UI button integration
- [ ] Dialog wiring in order screens
- [ ] Testing and validation
- [ ] Merged table operations verification

---

## Phase 1: Backend Service Layer ✅ COMPLETE

### File: `repositories/orders/order_repository.dart`

```dart
// IMPLEMENTED ✅
- changeCustomer(orderId, customerId)
- changeSalesman(orderId, saleEmployeeId)  
- applyDiscount(orderId, discountId)
- addGenericProduct(orderId, name, quantity, ...)
- removeOrderLineWithReport(orderLineId, reason, printDeletionReport)
```

**Verify**:
```bash
# Check file exists and has new methods
grep -n "changeCustomer\|changeSalesman\|applyDiscount\|addGenericProduct\|removeOrderLineWithReport" \
  /vercel/share/v0-project/repositories/orders/order_repository.dart
```

✅ **Status**: Ready to use

---

### File: `services/api_services.dart`

```dart
// IMPLEMENTED ✅
- changeCustomerOrder(orderId, customerId)
- changeSalesmanOrder(orderId, saleEmployeeId)
- applyDiscountOrder(orderId, discountId)
- addGenericProductOrder(orderId, name, quantity, ...)
- removeOrderLineWithReport(orderLineId, reason, printDeletionReport)
```

**Verify**:
```bash
grep -n "changeCustomerOrder\|changeSalesmanOrder\|applyDiscountOrder\|addGenericProductOrder\|removeOrderLineWithReport" \
  /vercel/share/v0-project/services/api_services.dart
```

✅ **Status**: Ready to use

---

## Phase 2: UI Dialog Components ✅ COMPLETE

### File: `widgets/dialogs/order_action_dialogs.dart`

```dart
// IMPLEMENTED ✅
- ChangeCustomerDialog
- ChangeSalesmanDialog
- ApplyDiscountDialog
- AddGenericProductDialog
```

**Verify**:
```bash
ls -la /vercel/share/v0-project/widgets/dialogs/order_action_dialogs.dart
wc -l /vercel/share/v0-project/widgets/dialogs/order_action_dialogs.dart
```

✅ **Status**: Ready to import and use

---

## Phase 3: Integration into UI (TO DO - NEXT)

### Step 1: Import Dialogs in Order Screen

**File**: `pages/orders/new_order.dart` (and `new_order_mobile.dart`)

```dart
import 'package:resturantpos/widgets/dialogs/order_action_dialogs.dart';
import 'package:resturantpos/repositories/orders/order_repository.dart';

// TODO: Add to top of file
```

**Checklist**:
- [ ] Add imports
- [ ] Import OrderRepository
- [ ] Ensure context is available in build method

### Step 2: Add Order Action Buttons

**Location**: Order detail panel or controls bar

```dart
// TODO: Add this section to show/hide based on order status
if (currentOrder != null)
  Wrap(
    spacing: 8,
    children: [
      // Change Customer
      CustomButton(
        onTap: _showChangeCustomerDialog,
        widget: LocaleText('change_customer', style: textNormalStyle),
      ),
      // Change Salesman
      CustomButton(
        onTap: _showChangeSalesmanDialog,
        widget: LocaleText('change_salesman', style: textNormalStyle),
      ),
      // Apply Discount
      CustomButton(
        onTap: _showApplyDiscountDialog,
        widget: LocaleText('apply_discount', style: textNormalStyle),
      ),
      // Add Generic Product
      CustomButton(
        onTap: _showAddGenericProductDialog,
        widget: LocaleText('add_generic_product', style: textNormalStyle),
      ),
    ],
  )
```

**Checklist**:
- [ ] Buttons added to order detail section
- [ ] Buttons properly spaced
- [ ] Only show when order is active/editable
- [ ] Test button tap responsiveness

### Step 3: Add Dialog Handler Methods

**Location**: In the NewOrderScreen/NewOrderMobileScreen State class

```dart
// TODO: Add these methods to handle each dialog

void _showChangeCustomerDialog() async {
  // Implement dialog show logic
  // See UI_INTEGRATION_GUIDE.md for example
}

void _showChangeSalesmanDialog() async {
  // Implement dialog show logic
}

void _showApplyDiscountDialog() async {
  // Implement dialog show logic
}

void _showAddGenericProductDialog() async {
  // Implement dialog show logic
}

void _refreshOrderData() async {
  // Reload current order from API
  // Update UI
}
```

**Checklist**:
- [ ] All 4 handler methods implemented
- [ ] Each opens correct dialog
- [ ] Dialogs pass correct data to callbacks
- [ ] Callbacks call API methods
- [ ] Order data refreshes after each operation
- [ ] Error handling shows user messages
- [ ] Loading state visible during API calls

### Step 4: Add Localization Keys

**File**: Your localization/strings file

```dart
// TODO: Add these locale keys
'change_customer': 'Change Customer',
'change_salesman': 'Change Salesman',
'apply_discount': 'Apply Discount',
'add_generic_product': 'Add Generic Product',
'add_product': 'Add Product', // if not existing
'customer_updated': 'Customer updated successfully',
'salesman_updated': 'Salesman updated successfully',
'discount_applied': 'Discount applied successfully',
'product_added': 'Product added successfully',
'error_changing_customer': 'Failed to change customer',
'error_changing_salesman': 'Failed to change salesman',
'error_applying_discount': 'Failed to apply discount',
'error_adding_product': 'Failed to add product',
```

**Checklist**:
- [ ] All keys added to localization
- [ ] Keys match LocaleText calls in code
- [ ] Translations complete for all languages

### Step 5: Update Order Line Removal

**File**: Order line component where delete is called

**Current Code**:
```dart
// Existing removal (keep this working)
await removeOrderLine(orderLineId, reason, context);
```

**Enhancement** (optional):
```dart
// New code with deletion report flag
bool printReport = false;

// Show checkbox in confirmation dialog
// Then call:
await repo.removeOrderLineWithReport(
  orderLineId: lineId,
  reason: reason,
  printDeletionReport: printReport,
);
```

**Checklist**:
- [ ] Existing removal still works
- [ ] Optional: Add checkbox for deletion report
- [ ] Optional: Call new removeOrderLineWithReport method
- [ ] Handle response properly

---

## Phase 4: Testing (TO DO - NEXT)

### Unit Test Checklist

```dart
// TODO: Create tests/features/order_features_test.dart

test('Change customer on order', () async {
  final repo = OrderRepository();
  final result = await repo.changeCustomer(
    orderId: testOrderId,
    customerId: testCustomerId,
  );
  expect(result['isSuccessful'], true);
  expect(result['data']['customer_id'], testCustomerId);
});

test('Change salesman on order', () async {
  // Similar test
});

test('Apply discount to order', () async {
  // Similar test
});

test('Add generic product to order', () async {
  // Similar test
});

test('Remove order line with report', () async {
  // Similar test
});
```

**Checklist**:
- [ ] API method tests created
- [ ] Mock data prepared
- [ ] Tests pass locally
- [ ] Happy path tested
- [ ] Error cases tested

### UI Widget Test Checklist

```dart
// TODO: Create tests/widgets/dialogs_test.dart

testWidgets('ChangeCustomerDialog filters customers', (tester) async {
  // Test dialog filtering
  // Test selection
  // Test confirmation
});

testWidgets('ChangeSalesmanDialog shows employees', (tester) async {
  // Similar tests
});

testWidgets('ApplyDiscountDialog applies discount', (tester) async {
  // Similar tests
});

testWidgets('AddGenericProductDialog validates form', (tester) async {
  // Similar tests
});
```

**Checklist**:
- [ ] Dialog widget tests created
- [ ] Dialog rendering verified
- [ ] User interactions tested
- [ ] Callbacks triggered correctly
- [ ] Validation works

### Integration Test Checklist

```dart
// TODO: Create integration_test/order_features_test.dart

- [ ] Sign in to app
- [ ] Open existing order
- [ ] Change customer
  - Verify dialog shows
  - Verify customer list populated
  - Verify selection works
  - Verify order updates
  - Verify totals recalculate
- [ ] Change salesman
  - Similar verification steps
- [ ] Apply discount
  - Similar verification steps
- [ ] Add generic product
  - Similar verification steps
- [ ] Test on merged tables
- [ ] Test with different order types
```

**Checklist**:
- [ ] All integration tests pass
- [ ] No console errors
- [ ] UI updates correctly
- [ ] Data persists to backend
- [ ] User feedback messages show

---

## Phase 5: Table Operations Verification (TO DO)

### Merged Table Operations

**File**: `pages/restaurant/logic/table_action.dart`

```dart
// Existing code should work without changes:
- checkOutTable()
- setTableAvailable()
- payTable()

// These are now FIXED in backend:
✅ SetWaiter on merged tables
✅ CheckOutTable with merged tables
⚠️ MergeTables (needs failure to debug)
❓ ChangeTable (needs failure to debug)
❓ MoveGuest (needs failure to debug)
```

**Checklist**:
- [ ] Check out regular table (should still work)
- [ ] Check out merged table (verify fixed)
- [ ] Set waiter on merged table (verify fixed)
- [ ] Merge two tables (verify working)
- [ ] If errors occur, collect exact request/response

---

## Phase 6: Documentation Verification

### Files Created

✅ **IMPLEMENTATION_ANALYSIS.md** (208 lines)
- Technical overview
- Backend endpoint specs
- Implementation strategy
- Files to modify

✅ **UI_INTEGRATION_GUIDE.md** (376 lines)
- Dialog usage examples
- Integration patterns
- Error handling
- Testing checklist

✅ **BACKEND_FEATURES_SUMMARY.md** (609 lines)
- Executive summary
- Endpoint specifications
- Response examples
- Architecture notes
- Status summary

✅ **INTEGRATION_CHECKLIST.md** (This file)
- Phase-by-phase checklist
- Quick reference
- TODO items

**Checklist**:
- [ ] Review IMPLEMENTATION_ANALYSIS.md
- [ ] Follow UI_INTEGRATION_GUIDE.md
- [ ] Reference BACKEND_FEATURES_SUMMARY.md
- [ ] Use INTEGRATION_CHECKLIST.md for progress

---

## Quick Start Guide

### For Frontend Developer

1. **Read Documentation** (30 mins)
   ```
   1. IMPLEMENTATION_ANALYSIS.md - Overview
   2. BACKEND_FEATURES_SUMMARY.md - API specs
   3. UI_INTEGRATION_GUIDE.md - Integration patterns
   ```

2. **Understand Structure** (20 mins)
   ```
   ✅ API wrappers: services/api_services.dart
   ✅ Repository: repositories/orders/order_repository.dart
   ✅ Dialogs: widgets/dialogs/order_action_dialogs.dart
   ```

3. **Integrate Dialogs** (2-3 hours)
   ```
   1. Import dialogs in order screens
   2. Add buttons to order detail
   3. Implement handler methods
   4. Add localization keys
   5. Test button clicks
   ```

4. **Wire Up Callbacks** (2-3 hours)
   ```
   1. Connect dialog confirmations to API
   2. Handle responses
   3. Refresh order data
   4. Show user feedback
   5. Test end-to-end
   ```

5. **Test Everything** (2-3 hours)
   ```
   1. Unit tests
   2. Widget tests
   3. Integration tests
   4. Manual testing
   ```

**Total Estimated Time**: 1-1.5 days

---

## Common Issues & Solutions

### Issue: Dialog not showing
**Solution**: 
- Import the dialog file
- Check context is available
- Verify showDialog() call syntax

### Issue: API call fails
**Solution**:
- Check OrderRepository is instantiated
- Verify orderId is not empty
- Check network connectivity
- Review API response in logs

### Issue: Order doesn't update
**Solution**:
- Verify result['isSuccessful'] is true
- Call _refreshOrderData() after operation
- Check UI rebuild is triggered with setState()

### Issue: Merged tables still failing
**Solution**:
- Collect exact error response from API
- Include ExpectedUpdatedOn values
- Provide source/destination table IDs
- Submit to backend team with screenshot

---

## Performance Considerations

- Dialogs are lightweight (no heavy lists by default)
- API calls use standard Dio client (already optimized)
- Repository methods are async (no UI blocking)
- Consider pagination for large customer/employee lists
- Cache frequently accessed lists (customers, employees, discounts)

---

## Security Notes

- All API calls go through authenticated Dio client
- Parameter validation done at repository level
- Sensitive data (IDs) treated as UUIDs
- No sensitive data logged by default
- HTTPS enforcement at Dio level

---

## Browser/Platform Support

- ✅ Flutter iOS
- ✅ Flutter Android
- ✅ Flutter Web (if enabled)
- ✅ Flutter Desktop (if enabled)

---

## Support Resources

- **Technical Questions**: See BACKEND_FEATURES_SUMMARY.md
- **Integration Help**: See UI_INTEGRATION_GUIDE.md
- **API Debugging**: See IMPLEMENTATION_ANALYSIS.md
- **Code Examples**: Review order_action_dialogs.dart

---

## Sign-Off Checklist

When ready to merge:

- [ ] All code reviewed
- [ ] All tests pass (unit + widget + integration)
- [ ] No console errors
- [ ] No lint warnings
- [ ] Documentation complete
- [ ] UI looks good on mobile and desktop
- [ ] Error handling works
- [ ] User feedback messages show
- [ ] Merged tables verified
- [ ] Ready for production testing

---

## Next Phase: Production Deployment

Once integration complete:

1. **Beta Testing** (1-2 weeks)
   - Users test new features
   - Collect feedback
   - Fix any issues

2. **Performance Monitoring** (Ongoing)
   - Monitor API response times
   - Check error rates
   - Monitor user engagement

3. **Optimization** (If needed)
   - Cache improvements
   - UI performance tuning
   - API call optimization

4. **Documentation**
   - Update user guides
   - Create help articles
   - Train support team

---

**Start Date**: [Fill in]
**Target Completion**: [Fill in]  
**Last Updated**: 2024

**Implementation Lead**: [Name]
**QA Lead**: [Name]  
**Frontend Developer**: [Name]

---

## Progress Tracker

### Phase 1: Backend ✅ 100%
- [x] API wrappers implemented
- [x] Repository methods added
- [x] Documentation complete

### Phase 2: UI Components ✅ 100%
- [x] Dialogs created
- [x] Dialog logic implemented
- [x] Ready for integration

### Phase 3: Integration 🔄 0%
- [ ] Buttons added to screens
- [ ] Dialogs wired to callbacks
- [ ] Localization added
- [ ] Testing complete

### Phase 4: Testing 🔄 0%
- [ ] Unit tests
- [ ] Widget tests
- [ ] Integration tests

### Phase 5: Table Operations 🔄 0%
- [ ] Verify SetWaiter works
- [ ] Verify CheckOutTable works
- [ ] Test MergeTables

### Phase 6: Deployment 🔄 0%
- [ ] Code review
- [ ] Merge to main
- [ ] Deploy to beta
- [ ] Monitor production

---

**Last Progress Update**: [Fill in]

