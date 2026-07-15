import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/utils.dart';

import '../../global/global_vars.dart';

class AdministrationsRepository {
  List<String> names = [
    checkoutAfterSaleKey,
    checkOUTTimerKey,
    productInfoIntervalSecondsKey,
    showProductQuantityListKey,
    showInventoryBalanceKey,
    dragAndDropProductKey,
    posProductMenuasGridKey,
    showProductsAndCategoriesHorizontalKey,
    showModifierAsGridKey,
    showMatrixAsGridKey,
    showScaleKey,
    posWeightValidationKey,
    scaleWeightDeltaErrorRangeBelowKey,
    scaleWeightDeltaErrorRangeAboveKey,
    userLoginInDineInKey,
    showSalesWithTipsKey,
    showNumpadEveryWhereKey,
    enableCustomerSelectionKey,
    selectSalesManKey,
    useUserAsSalesManKey,
    selectUserOnSaleKey,
    enterGuestNumberKey,
    orderUsingCartKey,
    defaultManualDiscountMethodKey,
    defaultCustomerAsCompanyKey,
    customerNameAtNewOrderKey,
    noRetailCustomerSaleKey,
    buttonFastPaymentCashKey,
    buttonFastPaymentCreditCardKey,
    buttonFastPaymentOnAccountKey,
    buttonPrintToKitchenKey,
    buttonPrintPreReceiptKey,
    buttonSplitGuestOrderKey,
    showFavoriteProductsButtonKey,
    showAddSurchargeButtonKey,
    showHoldOrderButtonKey,
    showQuoteOrderButtonKey,
    requestSignatureAfterPaymentKey,
    showTaxKey,
    showReprintButtonKey,
    openFunctionPositionFormKey,
    positionShowOrderStatusLabelKey,
    showPositionTableAsGridKey,
    posMenuMoveHomeKey,
    posUseDoubleMenuKey,
    backToEntryScreenAfterSaleKey,
    localPrinterOrApiPrinterKey,
    maxDiscountPercentageKey,
    defaultTipPercentageKey,
    tipCalculationBeforeTaxesKey,
    enableBarcodeScanningTextBoxKey,
    openCashTrayKey,
    enableUsbCashTrayKey,
    enableSerialCashTrayKey,
    enableBluetoothCashTrayKey,
    posSecondScreenImageKey,
    secondScreenDigitalSignageWebsiteKey,
    showSecondScreenButtonKey,
    dueDateKey,
    tableRefreshIntervalKey,
    cacheTimerResetKey,
    startingDayAmountKey,
    freeTableOnPaymentKey,
    creditCardsIssuersKey,
    debitCardIssuerKey,
    vatKey,
    currentCurrencyKey,
    defaultMeasureKey,
    defaultPaymentTypeKey,
    bussinessThankMessageKey,
    bussinessAdditionalMessageKey,
    posPrintToKitchenAfterBillKey,
    currencyFormatKey,
    sellInventoryMethodKey,
    showNewOrderButtonKey,
    showOrdersButtonKey,
    showCurrentOrdersButtonKey,
    showDeliveryButtonKey,
    showPickUpButtonKey,
    showDineInButtonKey,
    showMenuButtonKey,
    showTimeClockButtonKey,
    showManagementButtonKey,
    showCustomersButtonKey,
    showCashTrayButtonKey,
    showInventoryChangesButtonKey,
    showLeadsButtonKey,
    showTasksButtonKey,
    showRemindersButtonKey,
    showRefundButtonKey,
    startingDayAmountFromPreviousDayKey,
    moneyCountingEndDayKey,
    allowDayNoCloseStartingKey,
    paymentsCountingEndDayKey,
    setStartingDayAmountKey,
    enableBlindCashtrayKey,
    categoryListLocationKey,
    enableAnimationsKey,
    popupPromotionsKey,
    posOrderLinePositionKey,
    orderLineForEachProductKey,
    showTablesOnOrderScreenKey,
    enableCacheLocalKey,
    showModifiersWithPriceKey,
    showCustomerSelectionMethodeKey,
    posShowSummaryFormKey,
    onlyOrderlineAtOrderScreenKey,
    enableMultiTabsOrderKey,
    enablePriceChangeKey,
    enableOrderDiscountKey,
    posReceiptPrintingKey,
    printReceiptTwiceKey,
    defaultGenericProductBarcodeKey,
    creditNoteApplicabilityKey,
    useResolutionKey,
    buttonBorderRadiusKey,
    surfaceBorderRadiusKey,
    matrixXAtributeKey,
    useMatrixKey,
    multipleMatrixSaleSelectionKey,
    // Inventory counting
    receptionWithCostKey,
    inventoryCountingEnableReasonKey,
    inventoryCountingEnableSerialNumberKey,
    inventoryCountingEnableLotNumberKey,
    quantityChangePermissionKey,
    showAddReceptionButtonKey,
    showAddInventoryCountingButtonKey,
    filterInventoryCountingByEmployeeKey,
    showInventoryCountingItemImageKey,
    enableDefaultBulkKey,
    enableMobileScannerKey,
    showButtonMoveToWarehouseKey,
    enableBarcodeEnterKeyKey,
    enableShowAllButtonKey,
    showCountingEditButtonKey,
    showReceptionEditButtonKey,
    showCountingViewButtonKey,
    showReceptionViewButtonKey,
    updateCostAfterTaxKey,
    showPriceWithTaxKey,
    showChooseProductButtonKey,
    requestInventoryMovementKey,
  ];

  // Future getAdministrationsByBranch(String branchId,  ctx) async {
  //   final url = '/administration/GetAllByBranch?branchId=$branchId';
  //   try {
  //     final r = await dio.get(url);
  //     return r.data["isSuccessful"]?r.data["data"]:[];
  //   } catch (e) { await saveLog('ERROR', 'GET $url', e); rethrow; }
  // }

  /// Max names requested per call. The backend caps a single response at ~100
  /// rows (see issues/response/BACKEND_ISSUE_REPORT.md), so requesting all ~150
  /// names at once silently truncates the result. Splitting into batches well
  /// under that cap guarantees every existing record is returned, then we merge.
  static const int _namesBatchSize = 50;

  Future getAllAdministrationsByBranchAndNames() async {
    final url = '/administration/getAllByBranchAndNames';
    final fromDateTime = Utils.formatDateTimeToISO8601(DateTime(2000, 1, 1));

    final List<dynamic> merged = [];
    final Set<String> seenNames = {};

    try {
      for (var start = 0; start < names.length; start += _namesBatchSize) {
        final batch = names.sublist(
          start,
          (start + _namesBatchSize).clamp(0, names.length),
        );
        final mapBody = {
          "fromDateTime": fromDateTime,
          "branchId": branchId,
          "names": batch,
          // Bypass the backend's paging + ~100-row cap so every requested
          // record is returned. Always paired with an explicit `names`
          // collection (never sent alone) per the backend contract.
          "returnAll": true,
        };
        final r = await dio.post(url, data: body(mapBody));
        if (r.data["isSuccessful"] != true) continue;
        final data = r.data["data"];
        if (data is! List) continue;
        for (final item in data) {
          final name = item is Map ? item["administrationName"]?.toString() : null;
          // Dedupe by name in case batches overlap (the names list has dups).
          if (name != null && !seenNames.add(name)) continue;
          merged.add(item);
        }
      }
      print("Fetched ${merged.length} administrations by branch and names "
          "(${names.length} names in batches of $_namesBatchSize)");
      return merged;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  /// Build a list of OR-equals conditions for dynamic filter queries
  List<Map<String, String>> _buildOrEqualsConditions(
      String fieldName, List<String> values) {
    final List<Map<String, String>> conditions = [];
    for (int i = 0; i < values.length; i++) {
      conditions.add(
        {
          "fieldname": fieldName,
          "operator": "equals",
          "value": values[i],
          "logicaloperator": i == 0 ? "" : "OR",
        },
      );
      conditions.add(
        {
          "fieldname": "branch_id",
          "operator": "equals",
          "value": branchId,
          "logicaloperator": "",
        },
      );
    }
    return conditions;
  }

  /// Fetch administration settings for POS using a single dynamic filter call
  Future<List> getAllAdministrationsByDynamicFilter() async {
    final url =
        '/administration/getByDynamicFilter?numberOfRows=${names.length}';
    try {
      final r = await dio.post(url,
          data: body({
            "conditions": _buildOrEqualsConditions(
              "administration_name",
              names,
            )
          }));
      print(r.data);
      print("is the administration data");
      return r.data["isSuccessful"] == true ? (r.data["data"] ?? []) : [];
    } catch (e) {
      await saveLog('ERROR', 'POST $url exception', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllAdministrationsByDateTime(
      String fromDateTime) async {
    const url = '/administration/getByBranch/';
    try {
      final r = await dio.get(url,
          queryParameters: q({'fromDateTime': fromDateTime}));
      return (r.data is List) ? r.data as List : <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }
}
