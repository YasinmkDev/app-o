import 'dart:core';

import '../models/user.dart';
import '../models/customer.dart';
import '../models/language.dart';

List items = [];
List promotions = [];
List promotionLines = [];
List combos = [];
bool isMobileView = false;
List categories = [];
List employees = [];
List branches = [];
List users = [];
List customers = [];

Customer? selectedCustomer;

// Default retail walking customer (POS always)
const String walkingCustomerId = '11111111-3333-4444-aaaa-bbbbbbbbbbbb';
const String walkingCustomerName = 'Walking Customer';

// Holds the customer selected/created before starting a new order (optional)
Map<String, dynamic>? selectedCustomerForNewOrder;
List positions = [];
List positionTypes = [];
List currentTableEntries = [];
List modifierGroups = [];
List allTaxes = [];
List measures = [];
List zones = [];
List administrations = [];
List paymentTypes = [];
List moneyTypes = [];
List currencyTypes = [];
List<Language> languages = [];
List matrixAttributes = [];
List matrixes = [];
List allModifiers = [];
/// Modifiers loaded by item id (GetModifiersByItemId) for correct modifier_group_name; key = itemId.
Map<String, List<dynamic>> modifiersCacheByItemId = {};
List roles = [];
List moneyCounts = [];
List moneyCountLists = [];
List cashTrays = [];
List stations = [];
List inventories = [];
List inventoryLists = [];
List globalAdministrations = [];
List generalAdministrations = [];
List orderAdministrations = [];
List paymentAdministrations = [];
List cashTrayAdministrations = [];
List entryScreenAdministrations = [];
List restaurantAdministrations = [];
List inventoryCountingAdministrations = [];
String stationId = "";
String cashTrayId = "";
String branchId = "";
Map? signedCashTray;
Map? signedStation;
Map? signedBranch;
User? signedUser;
bool isDarkMode = false;
bool isOnline = false;
bool isDayOpen = false;
bool isDayToday = false;

/// Demo flag: suppress UI error snackbars/popups (still logs to console).
/// Set to `false` when going live.
bool suppressErrorPopups = false;

/// administrations keys.
const String checkoutAfterSaleKey = "CheckoutAfterSale";
const String checkOUTTimerKey = "CheckOUTTimer";
const String productInfoIntervalSecondsKey = "Product_info_interval_seconds";
const String showProductQuantityListKey = "Show_product_quantity_list";
const String showInventoryBalanceKey = "show_inventory_balance";
const String dragAndDropProductKey = "drag_and_drop_product";
const String posProductMenuasGridKey = "pos_product_menu_as_grid";
const String showProductsAndCategoriesHorizontalKey =
    "show_products_and_categories_horizontal";
const String showModifierAsGridKey = "show_modifier_as_grid";
const String showMatrixAsGridKey = "show_matrix_as_grid";
const String showScaleKey = "show_scale";
const String userLoginInDineInKey = "user_login_in_dine_in";
const String showSalesWithTipsKey = "ShowSalesWithTips";
const String showNumpadEveryWhereKey = "show_numpad_every_where";
const String enableCustomerSelectionKey = "EnableCustomerSelection";
const String selectSalesManKey = "SelectSalesMan";
const String useUserAsSalesManKey = "UseUserasSalesMan";
const String selectUserOnSaleKey = "SelectUserOnSale";
const String enterGuestNumberKey = "EnterGuestNumber";
const String orderUsingCartKey = "order_using_cart";
const String defaultManualDiscountMethodKey = "DefaultManualDiscountMethod";
const String defaultCustomerAsCompanyKey = "DefaultCustomerAsCompany";
const String customerNameAtNewOrderKey = "customer_name_at_new_order";
const String buttonFastPaymentCashKey = "button_fast_payment_cash";
const String buttonFastPaymentCreditCardKey = "button_fast_payment_credit_card";
const String buttonFastPaymentOnAccountKey = "button_fast_payment_on_account";
const String buttonPrintToKitchenKey = "button_print_to_kitchen";
const String buttonPrintPreReceiptKey = "button_print_pre_receipt";
const String buttonSplitGuestOrderKey = "button_split_guest_order";
const String showFavoriteProductsButtonKey = "show_favorite_products_button";
const String showAddSurchargeButtonKey = "show_add_surcharge_button";
const String showHoldOrderButtonKey = "show_hold_order_button";
const String showQuoteOrderButtonKey = "show_quote_order_button";
const String requestSignatureAfterPaymentKey =
    "request_signature_after_payment";
const String showTaxKey = "show_tax";
const String showReprintButtonKey = "show_reprint_button";
const String openFunctionPositionFormKey = "OpenFunctionPositionForm";
const String positionShowOrderStatusLabelKey = "PositionShowOrderStatusLabel";
const String showPositionTableAsGridKey = "ShowPositionTableasGrid";
const String posMenuMoveHomeKey = "POSMenuMoveHome";
const String posUseDoubleMenuKey = "POSUseDoubleMenu";
const String backToEntryScreenAfterSaleKey = "BacktoEntryScreenAfterSale";
const String localPrinterOrApiPrinterKey = "local_printer_or_api_printer";
const String maxDiscountPercentageKey = "MaxDiscountPercentage";
const String defaultTipPercentageKey = "DefaultTipPercentage";
const String tipCalculationBeforeTaxesKey = "TipCalculationBeforeTaxes";
const String enableBarcodeScanningTextBoxKey =
    "enable_barcode_scanning_text_box";
const String openCashTrayKey = "OpenCashTray";
const String enableUsbCashTrayKey = "enable_usb_cash_tray";
const String enableSerialCashTrayKey = "enable_serial_cash_tray";
const String enableBluetoothCashTrayKey = "enable_bluetooth_cash_tray";
const String posSecondScreenImageKey = "POSSecondScreenImage";
const String secondScreenDigitalSignageWebsiteKey =
    "SecondScreenDigitalSignageWebsite";
const String showSecondScreenButtonKey = "show_second_screen_button";
const String dueDateKey = "DueDate";
const String tableRefreshIntervalKey = "table_refresh_interval";
const String cacheTimerResetKey = "CacheTimerReset";
const String startingDayAmountKey = "StartingDayAmount";
const String freeTableOnPaymentKey = "FreeTableOnPayment";
const String creditCardsIssuersKey = "CreditCardsIssuers";
const String debitCardIssuerKey = "DebitCardIssuer";
const String vatKey = "VAT";
const String currentCurrencyKey = "CurrentCurrency";
const String defaultMeasureKey = "DefaultMeasure";
const String defaultPaymentTypeKey = "DefaultPaymentType";
const String bussinessThankMessageKey = "BussinessThankMessage";
const String bussinessAdditionalMessageKey = "BussinessAdditionalMessage";
const String posPrintToKitchenAfterBillKey = "POSPrinttoKitchenAfterBill";
const String currencyFormatKey = "CurrencyFormat";
const String sellInventoryMethodKey = "Sell_InventoryMethod";
const String showNewOrderButtonKey = "show_new_order_button";
const String showOrdersButtonKey = "show_orders_button";
const String showCurrentOrdersButtonKey = "show_current_orders_button";
const String showDeliveryButtonKey = "show_delivery_button";
const String showPickUpButtonKey = "show_pick_up_button";
const String showDineInButtonKey = "show_dine_in_button";
const String showMenuButtonKey = "show_menu_button";
const String showTimeClockButtonKey = "show_time_clock_button";
const String showManagementButtonKey = "show_management_button";
const String showCustomersButtonKey = "show_customers_button";
const String showCashTrayButtonKey = "show_cash_tray_button";
const String showInventoryChangesButtonKey = "show_inventory_changes_button";
const String showLeadsButtonKey = "show_leads_button";
const String showTasksButtonKey = "show_tasks_button";
const String showRemindersButtonKey = "show_reminders_button";
const String showRefundButtonKey = "show_refund_button";
const String startingDayAmountFromPreviousDayKey =
    "StartingDayAmountfromPreviousDay";
const String moneyCountingEndDayKey = "MoneyCountingEndDay";
const String allowDayNoCloseStartingKey = "AllowDayNoCloseStarting";
const String paymentsCountingEndDayKey = "PaymentsCountingEndDay";
const String setStartingDayAmountKey = "set_starting_day_amount";
const String enableBlindCashtrayKey = "enable_blind_cashtray";
const String businessThankMessageKey = "BussinessThankMessage";
const String categoryListLocationKey = "category_list_location";
const String enableAnimationsKey = "enable_animations";
const String popupPromotionsKey = "CheckforPromotions";
const String posOrderLinePositionKey = "pos_order_lines_position";
const String orderLineForEachProductKey = "OrderLineforEachProduct";
const String showTablesOnOrderScreenKey = "show_tables_on_order_screen";
const String posWeightValidationKey = "pos_weight_validation";
const String scaleWeightDeltaErrorRangeBelowKey =
    "scale_weight_delta_error_range_below";
const String scaleWeightDeltaErrorRangeAboveKey =
    "scale_weight_delta_error_range_above";
const String enableCacheLocalKey = "enable_cache_local";
const String noRetailCustomerSaleKey = "NoRetailCustomerSale";
const String showModifiersWithPriceKey = "show_modifiers_with_price";
const String showCustomerSelectionMethodeKey = "ShowCustomerSelectionMethode";
const String posShowSummaryFormKey = "POSShowSummaryForm";
const String onlyOrderlineAtOrderScreenKey = "only_orderline_at_order_screen";
const String enableMultiTabsOrderKey = "enable_multi_tabs_order";
const String enablePriceChangeKey = "enable_price_change";
const String enableOrderDiscountKey = "enable_order_discount";
const String posReceiptPrintingKey = "POSReceiptPrinting";
const String printReceiptTwiceKey = "PrintReceiptTwice";
const String defaultGenericProductBarcodeKey =
    "default_generic_product_barcode";
const String creditNoteApplicabilityKey = "CreditNoteApplicability";
const String useResolutionKey = "UseResolution";
const String defaultLanguageKey = "DefaultLanguage";
const String buttonBorderRadiusKey = "button_border_radius";
const String surfaceBorderRadiusKey = "surface_border_radius";
const String matrixXAtributeKey = "MatrixXAtribute";
const String useMatrixKey = "useMatrix";
const String multipleMatrixSaleSelectionKey = "MultipleMatrixSaleSelection";

// Inventory counting administrations
const String receptionWithCostKey = "reception_with_cost";
const String inventoryCountingEnableReasonKey = "InventoryCountingEnableReason";
const String inventoryCountingEnableSerialNumberKey =
    "InventoryCountingEnableSerialNumber";
const String inventoryCountingEnableLotNumberKey =
    "InventoryCountingEnableLotNumber";
const String quantityChangePermissionKey = "quantity_change_permission";
const String showAddReceptionButtonKey = "show_add_reception_button";
const String showAddInventoryCountingButtonKey =
    "show_add_inventory_counting_button";
const String filterInventoryCountingByEmployeeKey =
    "filter_inventory_counting_by_employee";
const String showInventoryCountingItemImageKey =
    "show_inventory_counting_item_image";
const String enableDefaultBulkKey = "enable_default_bulk";
const String enableMobileScannerKey = "enable_mobile_scanner";
const String showButtonMoveToWarehouseKey = "show_button_move_to_warehouse";
const String enableBarcodeEnterKeyKey = "enable_barcode_enter_key";
const String enableShowAllButtonKey = "enable_show_all_button";
const String showCountingEditButtonKey = "show_counting_edit_button";
const String showReceptionEditButtonKey = "show_reception_edit_button";
const String showCountingViewButtonKey = "show_counting_view_button";
const String showReceptionViewButtonKey = "show_reception_view_button";
const String updateCostAfterTaxKey = "update_cost_after_tax";
const String showPriceWithTaxKey = "show_price_with_tax";
const String showChooseProductButtonKey = "show_choose_product_button";
/// When true, users can open inventory movement requests from the inventory hub.
const String requestInventoryMovementKey = "RequestInventoryMovement";

Map? defaultCompany;

/// Resolution Type Enum
/// 0 = Invoice, 1 = Credit Note/Refund
enum ResolutionType {
  invoice(0),
  creditNote(1);

  final int value;
  const ResolutionType(this.value);

  static ResolutionType? fromValue(int? value) {
    if (value == null) return null;
    return ResolutionType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ResolutionType.invoice,
    );
  }
}

/// Resolution Applicability Enum
/// 0 = Paper, 1 = Electronic, 2 = Both
enum ResolutionApplicability {
  paper(0),
  electronic(1),
  both(2);

  final int value;
  const ResolutionApplicability(this.value);

  static ResolutionApplicability? fromValue(int? value) {
    if (value == null) return null;
    return ResolutionApplicability.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ResolutionApplicability.paper,
    );
  }
}

/// Request Type Enum
/// 0 = Disabled, 1 = Enabled (Authorized)
enum RequestType {
  disabled(0),
  enabled(1);

  final int value;
  const RequestType(this.value);

  static RequestType? fromValue(int? value) {
    if (value == null) return null;
    return RequestType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => RequestType.disabled,
    );
  }
}

/// inventory counting vars
///
Map? selectedInventory;
/// Selected WMS entry (e.g. {"position": "A-1-2"}) from SelectWmsEntries
Map? selectedWmsEntry;
Map? enableLotNo;
Map? enableSerialNumber;
Map? enableReason;
Map? enableWmsPosition;
Map? showInventoryQuantity;
Map? matrixXAttribute;
Map? quantityChangePermission;
String inventoryListId = "";

DateTime? internetTimeStamp;
DateTime? expirationDate;
// double ? posButtonsHeight = administrations.firstWhere((element) => element["administration_name"] == "POSButtonsHeight",orElse: ()=>null);
// double ? posButtonsWidth = administrations.firstWhere((element) => element["administration_name"] == "POSButtonsWidth",orElse: ()=>null);
// double ? posButtonsPadding = administrations.firstWhere((element) => element["administration_name"] == "POSButtonsPadding",orElse: ()=>null);
int daysLeft = 0;
String? orderNo;
String? orderId;
String? lastOrderId;
String appIp = "";
