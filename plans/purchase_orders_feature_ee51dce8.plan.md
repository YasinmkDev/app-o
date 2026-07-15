---
name: Purchase Orders feature
overview: Add a full Purchase Orders module (list-by-branch, create, view, accept/cancel/move/delete, add/update/remove lines via AddFlatLine, with tax dropdown and WMS picker) plus a new Home shortcut, mirroring the existing Inventory Counting and Inventory Receptions UX.
todos:
  - id: po-api-service
    content: Create lib/services/purchase_order_service.dart with all PurchaseOrderRouter endpoints (GetByBranch, GetById, Create, Update, AddFlatLine, UpdateExistingLine, RemoveItemFromPO, AddDiscount, MoveToWarehouse, MoveOrderLineToWarehouse, SetPurchaseOrderAsAccepted, SetPurchaseOrderLineAsAccepted, CancelPurchaseOrder, DeletePO) and helpers buildMoveBody / buildMoveLineBody for the lineDetails+wmsPositions payload
    status: completed
  - id: po-model-extend
    content: Extend lib/models/item.dart with taxId? (String?) and wmsPositionId? (String?) without touching existing usages
    status: completed
  - id: po-tax-dropdown
    content: Build reusable widget lib/pages/purchase_orders/widgets/tax_dropdown.dart backed by TaxMeasureRepository.getAllTaxes() with caching and a 'no tax' option
    status: completed
  - id: po-list-page
    content: Build lib/pages/purchase_orders/purchase_orders.dart (list by branch with showLines=true, search, FAB, expandable PO card with Accept/Cancel/MoveToWarehouse [uses buildMoveBody]/Delete buttons + Open/View)
    status: completed
  - id: po-create-page
    content: Build lib/pages/purchase_orders/add_purchase_order.dart (Date, DueDate, Supplier, OrderSeries, OrderExternalNo, QuoteNo, IsPaid, IsOpen, PaidAmount, Comments) calling /purchase-order/Create
    status: completed
  - id: po-item-purchase-page
    content: Build lib/pages/purchase_orders/item_purchase.dart with bulk + single mode, scanner, choose products, WMS picker, per-line Tax dropdown + Lot + Qty; save via addFlatLine, edit via updateExistingLine, remove via removeLine, per-line Move action via moveLineToWarehouse(buildMoveLineBody)
    status: completed
  - id: po-info-page
    content: Build read-only lib/pages/purchase_orders/purchase_order_info.dart (header + lines summary)
    status: completed
  - id: po-home-shortcut
    content: Add new 'purchase_orders' shortcut to lib/pages/home_page.dart shortcuts list and import PurchaseOrdersPage
    status: completed
  - id: po-locales
    content: Add new locale keys (purchase_orders, purchase, accept/cancel/move_to_warehouse/delete_order, tax/select_tax/no_tax, paid_amount, quote_no, is_paid, is_open, etc.) to en.json, es.json, he.json
    status: completed
isProject: false
---

## Goals
- New Home shortcut **Purchase Orders** for everyone, opening a list of POs filtered by current `branchId`.
- Implement every `PurchaseOrderRouter` endpoint shown in your screenshots (Create, Update, GetByBranch, AddFlatLine, AddDiscount, RemoveItemFromPO, MoveToWarehouse, MoveOrderLineToWarehouse, UpdateExistingItemToPurchaseOrder, SetPurchaseOrderAsAccepted, SetPurchaseOrderLineAsAccepted, CancelPurchaseOrder, DeletePO).
- Reuse existing patterns from [lib/pages/inventory receptions/inventory_receptions.dart](lib/pages/inventory%20receptions/inventory_receptions.dart), [lib/pages/inventory receptions/add_reception.dart](lib/pages/inventory%20receptions/add_reception.dart), [lib/pages/inventory counting/counting.dart](lib/pages/inventory%20counting/counting.dart), and [lib/pages/inventory receptions/item_reception.dart](lib/pages/inventory%20receptions/item_reception.dart).
- Line editor is **minimal**: Quantity + Tax dropdown (from [lib/repositories/tax_measure_repository.dart](lib/repositories/tax_measure_repository.dart)) + Lot No + WMS picker. Price/PriceWithTax come from the scanned item; total is auto-computed.

## High-level Architecture

```mermaid
flowchart LR
  Home["Home Page"] --> List["PurchaseOrdersPage (list by branch)"]
  List -->|"+"| Create["AddPurchaseOrderPage"]
  List -->|tap PO| ItemPurchase["ItemPurchasePage (lines)"]
  List -->|view| Info["PurchaseOrderInfoPage"]
  ItemPurchase --> WMS["SelectWmsEntries"]
  ItemPurchase --> Tax["TaxDropdown"]
  ItemPurchase --> ChooseProducts["ChooseProducts"]
  List & ItemPurchase & Create --> Service["PurchaseOrderService (Dio)"]
  Service --> API["/purchase-order/*"]
```

## New files

- `lib/services/purchase_order_service.dart` — thin Dio wrappers (uses the global `dio` from [lib/services/api_services.dart](lib/services/api_services.dart) or `DioClient` from [lib/services/dio_services/dio_client.dart](lib/services/dio_services/dio_client.dart)).
- `lib/pages/purchase_orders/purchase_orders.dart` — list page (mirrors [inventory_receptions.dart](lib/pages/inventory%20receptions/inventory_receptions.dart)).
- `lib/pages/purchase_orders/add_purchase_order.dart` — create form (mirrors [add_reception.dart](lib/pages/inventory%20receptions/add_reception.dart) with date + dueDate pickers).
- `lib/pages/purchase_orders/item_purchase.dart` — add/edit lines (mirrors [counting.dart](lib/pages/inventory%20counting/counting.dart) bulk+single + scanner + WMS).
- `lib/pages/purchase_orders/purchase_order_info.dart` — read-only header + lines.
- `lib/pages/purchase_orders/widgets/po_card.dart` — reusable expandable card with all action buttons.
- `lib/pages/purchase_orders/widgets/tax_dropdown.dart` — reusable async `DropdownButtonFormField` backed by `TaxMeasureRepository.getAllTaxes()`.
- `lib/pages/purchase_orders/widgets/po_header.dart` — gradient header used across all 4 pages (extracted style of `_ReceptionsHeader`).
- `lib/pages/purchase_orders/widgets/po_line_editor.dart` — single-line panel (Qty +/-, Tax, Lot, WMS) reused by single & bulk modes.

## API service contract — `lib/services/purchase_order_service.dart`

Implement these methods (camelCase, returning the parsed `Map`/`List` from `response.data`):
- `getByBranch(branchId, {fromDateTime, offset = 0, showLines = true})` → `GET /purchase-order/GetByBranch`
- `getById(purchaseOrderId)` → `GET /purchase-order/GetById`
- `create(Map body)` → `POST /purchase-order/Create`
- `update(Map body)` → `POST /purchase-order/Update`
- `addFlatLine(Map line)` → `POST /purchase-order/AddFlatLine`
- `updateExistingLine(Map line)` → `POST /purchase-order/UpdateExistingItemToPurchaseOrder`
- `addNewItem(Map line)` → `POST /purchase-order/AddNewItemToPurchaseOrder` (alternative path used as fallback for net-new scans)
- `removeLine(purchaseOrderId, lineId)` → `POST /purchase-order/RemoveItemFromPO`
- `addDiscount(purchaseOrderId, value)` → `POST /purchase-order/AddDiscount`
- `moveToWarehouse(Map body)` → `POST /purchase-order/MoveToWarehouse` (body shape below)
- `moveLineToWarehouse(Map body)` → `POST /purchase-order/MoveOrderLineToWarehouse` (same body shape; `lineDetails` typically contains a single line)
- `acceptOrder(purchaseOrderId, employeeId)` → `POST /purchase-order/SetPurchaseOrderAsAccepted`
- `acceptLine(lineId, employeeId)` → `POST /purchase-order/SetPurchaseOrderLineAsAccepted`
- `cancelOrder(purchaseOrderId, employeeId)` → `POST /purchase-order/CancelPurchaseOrder`
- `deletePO(purchaseOrderId)` → `DELETE /purchase-order/DeletePO`

All calls log via `LogService().log('ERROR', ...)` like the existing helpers.

### MoveToWarehouse / MoveOrderLineToWarehouse body

Both endpoints take the **same JSON shape**. Build it on the client from the PO + its lines:

```dart
{
  "purchaseOrderId": po["purchaseOrderId"],
  "employeeId": signedUser?.employeeId ?? nullId,
  "branchId": branchId,
  "companyId": signedBranch?["companyId"] ?? nullId,
  "lineDetails": [
    {
      "purchaseOrderLineId": line["purchaseOrderLineId"],
      "wmsPositions": [
        {
          "position": line["position"] ?? line["wmsPosition"] ?? "",
          "wmsPositionId": line["wmsPositionId"] ?? nullId,
          "quantity": line["quantity"] ?? 0,
        },
      ],
    },
    // ... one entry per line for MoveToWarehouse
  ],
}
```

Helpers in `PurchaseOrderService`:
- `buildMoveBody(po, lines)` — builds the full payload from a PO + its `lineDetails` array (used by `moveToWarehouse`). For lines with no WMS, fall back to `wmsPositionId = nullId` and `position = ""`.
- `buildMoveLineBody(po, line)` — same payload but `lineDetails` contains exactly the one passed line (used by `moveLineToWarehouse`).

If a line has multiple WMS positions in the future, `wmsPositions` becomes an array of `{position, wmsPositionId, quantity}` summing to the line `quantity`. For the current minimal line editor (single WMS picked from `SelectWmsEntries`), each line emits one entry.

## List page — `lib/pages/purchase_orders/purchase_orders.dart`

- Loads via `PurchaseOrderService.getByBranch(branchId, showLines: true)` in `initState`.
- Search by `orderNo`/`orderSeries`/`comments` (same pattern as receptions).
- Each row uses `_PoCard` (expandable):
  - **Header pill**: orderNo + series, supplier name, date, paid/cancelled chips, status badge using `orderStatusId`.
  - **Expanded actions** (driven by signedUser/admin or always-on per request):
    - `Open` → push `ItemPurchasePage` (edit mode if not accepted/cancelled, else view).
    - `View` → push `PurchaseOrderInfoPage`.
    - `Accept` → `acceptOrder` (hidden if already accepted/cancelled).
    - `Cancel` → `cancelOrder` (hidden if accepted/cancelled).
    - `Move to Warehouse` → `moveToWarehouse(buildMoveBody(po, po["lineDetails"] ?? []))` (only when accepted and `totalOrder > 0`; the `getByBranch` call uses `showLines=true` so `lineDetails` is already attached).
    - `Delete` → `deletePO` (with confirm dialog).
- Optimistic UI on accept/cancel/delete: remove or update the row inline.
- FAB `+` opens `AddPurchaseOrderPage`.

## Create form — `lib/pages/purchase_orders/add_purchase_order.dart`

Mirrors `add_reception.dart`. Fields:
- `orderSeries`, `orderExternalNo`, `comments` (text), `quoteNo` (optional int), `paidAmount` (optional num), `isPaid` (switch), `isOpen` (switch, default true), supplier picker (reuses `SelectSupplier`), `date`, `dueDate` (both `showDatePicker` + `showTimePicker` → `Utils.formatDateTimeToISO8601`).

Body posted to `/purchase-order/Create` (UUID generated client-side via `uuid` like `AddReception`):

```dart
{
  "purchaseOrderId": Uuid().v4(),
  "contactId": selectedSupplier?["contactId"] ?? nullId,
  "date": Utils.formatDateTimeToISO8601(...),
  "dueDate": Utils.formatDateTimeToISO8601(...),
  "isPaid": isPaid,
  "isOpen": isOpen,
  "totalOrder": 0, "discounts": 0, "extendedPrice": 0,
  "totalInWarehouse": 0, "totalOnRoad": 0, "tax": 0,
  "branchId": branchId,
  "isCancelled": false, "modifyByOtherUser": true,
  "orderSeries": txtOrderSeries.text,
  "orderExternalNo": int.tryParse(txtOrderExternalNo.text) ?? 0,
  "orderNo": 0, "poOrderBranchNo": 0,
  "orderStatusId": 0,
  "accountId": nullId,
  "quoteNo": int.tryParse(txtQuoteNo.text) ?? 0,
  "comments": txtComment.text,
  "paidAmount": double.tryParse(txtPaidAmount.text) ?? 0,
  "createdCompanyId": signedBranch?["companyId"] ?? nullId,
  "exchangeRate": 0, "changeMainPrice": false,
  "totalOrder2": 0, "extendedPrice2": 0, "tax2": 0,
  "recordNo": 0
}
```

Tax fields stay 0 here (taxes are per-line via AddFlatLine).

## Item Purchase page — `lib/pages/purchase_orders/item_purchase.dart`

Mirrors [counting.dart](lib/pages/inventory%20counting/counting.dart) but saves via `addFlatLine`:
- `Bulk` toggle, scanner bar (Search/Barcode/Choose Products), single-item editor or list of `_PoLineEditor`.
- Same focus/auto-refocus + `enableBarcodeEnterKey`/`enableMobileScanner`/`showChooseProductButton` semantics.
- WMS picker uses [select_wms_entries.dart](lib/pages/wms/select_wms_entries.dart). Stores `selectedWmsEntry["inventoryWmsId"]` as `wmsPositionId` and `selectedWmsEntry["position"]` for display.
- Save (one call per line — same loop pattern as `counting.dart`):

```dart
await PurchaseOrderService().addFlatLine({
  "purchaseOrderLineId": Uuid().v4(),
  "purchaseOrderId": widget.purchaseOrder["purchaseOrderId"],
  "itemId": item.itemId,
  "itemName": item.name,
  "inventoryListId": selectedInventory?["inventoryListId"] ?? nullId,
  "measureUnitId": (defaultMeasure?["administrationValue"]?.toString().isNotEmpty ?? false)
      ? defaultMeasure!["administrationValue"]
      : nullId,
  "measureQuantity": 1,
  "quantity": item.quantity ?? 0,
  "price": item.price ?? 0,
  "priceWithTax": item.priceWithTax ?? 0,
  "taxId": item.taxId ?? nullId,
  "tax": item.tax ?? 0,
  "total": (item.price ?? 0) * (item.quantity ?? 0), // gross; tax recalc on backend
  "lotNo": item.lotNo ?? "",
  "itemBarcode": item.barcode ?? "",
  "createdCompanyId": signedBranch?["companyId"] ?? nullId,
  "wmsPositionId": item.wmsPositionId ?? nullId,
});
```

Add `taxId` and `wmsPositionId` to [lib/models/item.dart](lib/models/item.dart) (nullable `String?`) without breaking existing usages.

For edit/update flows (when an existing line is opened), call `updateExistingLine` instead, and `removeLine` for swipe-delete on a card.

### Per-line "Move to Warehouse" action
On each existing line card inside `ItemPurchasePage` (only for lines that have `accepted == true` or — until backend rules are confirmed — for any line with `quantity > 0`), expose a small `Move` button that calls:

```dart
await PurchaseOrderService().moveLineToWarehouse(
  PurchaseOrderService.buildMoveLineBody(po, line),
);
```

After success, refresh the line list (or optimistically mark the line as moved).

## Reusable tax dropdown — `widgets/tax_dropdown.dart`

`StatefulWidget` that:
- On init, fetches via `TaxMeasureRepository().getAllTaxes()` (cached in a top-level `List _taxesCache`).
- Renders a compact `DropdownButtonFormField<Map>` with `taxName` label and shows `tax_value`/`taxValue` % suffix.
- Optional placeholder "No tax" option (taxId = `nullId`, value = 0). Calls `onChanged(taxMap)` returning the full map so the editor can write `taxId`, `tax`, and recompute `priceWithTax = price * (1 + tax/100)`.

## Home shortcut — [lib/pages/home_page.dart](lib/pages/home_page.dart)

Insert into the `shortcuts` list (around line 723):

```dart
_HomeShortcut(
  title: "purchase_orders",
  subtitle: "purchase",
  icon: Icons.receipt_long_rounded,
  imgPath: null,
  colors: const [Color(0xFFB91C1C), Color(0xFFF97316)],
  onTap: () => _openWithTransition(const PurchaseOrdersPage()),
),
```

Visible to everyone (no admin gate). Add the import at the top of `home_page.dart`.

## Localization

Add to all three of `assets/locales/{en,es,he}.json`:
- `purchase_orders`, `purchase`, `add_new_purchase_order`, `accept_order`, `cancel_order`, `delete_order`, `move_to_warehouse`, `purchase_order_no`, `quote_no`, `paid_amount`, `is_paid`, `is_open`, `accepted`, `cancelled`, `accept_line`, `remove_line`, `tax`, `select_tax`, `no_tax`, `total_with_tax`, `purchase_order_info`, `add_lines`, `lot_no`, `accept`, `cancel`, `discount`.

## Notes / decisions to confirm later
- `wmsPositionId` mapping: I plan to send `inventoryWmsId` from the WMS entry (the per-inventory record). If your backend expects the comma-separated `positionIds` instead, swap to `entry["positionIds"].split(',').last`.
- Dedup logic in `addItem` mirrors the fix you already shipped for [item_reception.dart](lib/pages/inventory%20receptions/item_reception.dart): `(i.itemId?.toString() ?? "") == newItemId` with quantity++ on re-scan.