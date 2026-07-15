# Flutter POS Restaurant - Backend Features Implementation Analysis

## Overview
This document details the implementation of new backend features added to the CIZARO API and their integration into the Flutter POS application.

## New Backend Endpoints

### 1. Order Management Endpoints

#### POST /sale-orders/ChangeCustomer
- **Purpose**: Update the customer assigned to an order and reapply pricing/discount rules
- **Request Schema**: `ChangeCustomerRequest`
  - `orderId` (UUID): The order to update
  - `customerId` (UUID): The new customer ID
- **Response**: Updated order with recalculated totals
- **Integration Point**: `OrderRepository.changeCustomer()`
- **UI Location**: Order detail screen, customer selector

#### POST /sale-orders/ChangeSalesman
- **Purpose**: Change the salesperson assigned to an order without affecting table waiter
- **Request Schema**: `ChangeSalesmanRequest`
  - `orderId` (UUID): The order to update
  - `saleEmployeeId` (UUID): The new employee ID
- **Response**: Updated order with new employee
- **Integration Point**: `OrderRepository.changeSalesman()`
- **UI Location**: Order detail screen, employee/salesman selector

#### POST /sale-orders/ApplyDiscount
- **Purpose**: Apply a configured discount to an order using the existing discount engine
- **Request Schema**: `ApplyDiscountRequest`
  - `orderId` (UUID): The order to discount
  - `discountId` (UUID): The discount to apply
- **Response**: Updated order with discount line and recalculated totals
- **Integration Point**: `OrderRepository.applyDiscount()`
- **UI Location**: Order detail screen, discount selector

#### POST /sale-orders/AddGenericProduct
- **Purpose**: Create a catalog item and add it as an order line with proper pricing, tax, and cost
- **Request Schema**: `AddGenericProductRequest`
  - `orderId` (UUID): The order
  - `name` (string): Product name
  - `quantity` (double): Quantity
  - `price` (double, nullable): Unit price
  - `priceWithTax` (double, nullable): Price including tax
  - `description` (string, nullable): Product description
  - `taxId` (UUID, nullable): Tax classification
  - `menuCategoryId` (UUID, nullable): Menu category
  - `cost` (double, nullable): Product cost
  - `barcode` (string, nullable): Product barcode
  - `upcSku` (string, nullable): UPC/SKU
  - `customerSplit` (string, nullable): Customer split identifier
- **Response**: Order with new line item and updated totals
- **Integration Point**: `OrderRepository.addGenericProduct()`
- **UI Location**: Add product dialog, generic product entry
- **Special Notes**: 
  - Handles system parameter caching and context switching
  - Validates pricing against company/branch configuration

#### POST /sale-orders/RemoveOrderline (existing with flag)
- **Purpose**: Remove an order line with optional deletion report
- **Request Parameters**:
  - `orderLineId` (UUID): The line to remove
  - `reason` (string): Reason for removal
  - `printDeletionReport` (boolean): Flag to print deletion report
- **Response**: Confirmation with deletion details
- **Integration Point**: `OrderRepository.removeOrderLine()` (update)
- **UI Location**: Order line context menu

### 2. Table Management Endpoints (Fixed)

#### POST /position_entry/SetWaiter (FIXED)
- **Issue**: 409 Conflict when updating waiter on merged tables
- **Root Cause**: Validation required resolved row's position_id to exactly match requested PositionId
- **Fix**: Accept row belonging to relevant merged-table group
- **Impact**: Merged table waiter assignments now work correctly
- **Integration Point**: `checkInTable()` flow (if waiter update called)

#### POST /position_entry/CheckOutTable (FIXED)
- **Issue**: Could not resolve valid or merged table sessions
- **Root Cause**: Used legacy arrival-date/current-hour lookup
- **Fix**: Now uses shared merged-table resolver with centralized close-state handling
- **Behavior**:
  - Resolves merged source or master IDs
  - Closes active master session
  - Sets `reservation_status = 2` (CheckOut)
  - Sets `status = 0`
  - Populates `departure_time`
  - Clears `merge_positions_id`
  - Updates audit fields
- **Status**: Runtime-validated (200)
- **Integration Point**: `makeTableAvailableFunction()` in `table_action.dart`

#### POST /position_entry/MergeTables
- **Status**: Passed controlled runtime test
- **Remaining Issues**: If frontend receives 409:
  - Check `ExpectedUpdatedOn` value (may be stale)
  - Verify source/destination tables are mergeable
  - Ensure source not already in another merged group
  - Confirm source ≠ destination
- **Debug Info Needed**:
  - Exact request body
  - Exact source/destination PositionId values
  - ExpectedUpdatedOn values
  - Database state at failure time

#### POST /position_entry/ChangeTable
- **Status**: Needs exact failing frontend request/response evidence
- **Debug Info Required**:
  - Exact request body
  - API response body
  - Source/destination PositionId
  - OrderId (if supplied)
  - ExpectedSourceUpdatedOn, ExpectedDestinationUpdatedOn
  - CombineWithDestinationOrder flag
  - Table session and order state at failure

#### POST /position_entry/MoveGuest
- **Status**: Needs exact failing frontend request/response evidence
- **Debug Info Required**: Same as ChangeTable

## Implementation Strategy

### Phase 1: Order Management Services (Priority High)
1. **Add methods to `OrderRepository`**:
   - `changeCustomer(orderId, customerId)`
   - `changeSalesman(orderId, saleEmployeeId)`
   - `applyDiscount(orderId, discountId)`
   - `addGenericProduct(orderId, productData)`
   - Update `removeOrderLine()` with printDeletionReport flag

2. **Add API wrappers to `api_services.dart`**:
   - `changeCustomerOrder()`
   - `changeSalesmanOrder()`
   - `applyDiscountOrder()`
   - `addGenericProductOrder()`
   - Update `removeOrderLine()` signature

### Phase 2: UI Integration (Priority High)
1. **Order Detail Screen Updates**:
   - Add "Change Customer" button with customer picker
   - Add "Change Salesman" button with employee picker
   - Add "Apply Discount" button with discount selector
   - Add "Add Generic Product" button with product entry dialog
   - Update "Remove Line" with optional report printing

2. **New Dialogs**:
   - `ChangeCustomerDialog`: Search and select customer
   - `ChangeSalesmanDialog`: Select from employee list
   - `ApplyDiscountDialog`: Display available discounts
   - `AddGenericProductDialog`: Form for generic product entry

### Phase 3: Table Operations (Priority Medium)
1. **Validate existing implementations**:
   - Test `checkOutTable()` with merged tables
   - Test `SetWaiter` with merged table groups
   - Collect debug info for failing scenarios

2. **Monitor for issues**:
   - Log ChangeTable/MoveGuest failures with full request/response
   - Track MergeTables 409 errors with ExpectedUpdatedOn values

## Files to Modify

### Core Services
- `/repositories/orders/order_repository.dart` - Add new methods
- `/services/api_services.dart` - Add API wrappers
- `/data/order_data_source.dart` - Update if needed

### UI Components
- `/pages/orders/new_order.dart` - Add UI buttons/actions
- `/pages/orders/order_view.dart` - Add UI buttons/actions
- `/widgets/components/order components/` - Add new dialogs
- `/pages/restaurant/logic/table_action.dart` - Validate/test fixes

### Models (if needed)
- Add request/response models for type safety

## Testing Checklist

### Order Management
- [ ] Change customer on active order
- [ ] Verify pricing recalculation
- [ ] Change salesman on active order
- [ ] Apply discount with multiple discount types
- [ ] Add generic product with all optional fields
- [ ] Add generic product with minimal fields
- [ ] Verify totals calculation matches backend
- [ ] Remove order line with deletion report flag

### Table Operations
- [ ] Check out merged table group
- [ ] Verify active master session closed
- [ ] Set waiter on merged table
- [ ] Test MergeTables with different scenarios
- [ ] Collect evidence if ChangeTable/MoveGuest fails

## Backend Documentation Summary

**Executive Summary**: Four order-management endpoints implemented and validated. All endpoints are production-ready. Table merge operations fixed and tested. Architecture note: global SystemParameters should be request-scoped for full concurrency safety.

**Key Fixes**:
1. AddGenericProduct: Fixed stale SystemParameters caching issue
2. CheckOutTable: Migrated to shared merged-table resolver
3. SetWaiter: Updated validation for merged-table groups
4. MergeTables: Passes controlled testing, needs specific failure scenarios

**Runtime Status**: All four endpoints have successful 200 responses in testing.
