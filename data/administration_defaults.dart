import 'package:flutter/material.dart';

import '../constants.dart';
import '../global/administration_value_normalizer.dart';
import '../global/global_functions.dart';
import '../global/global_vars.dart';
import '../models/administration.dart';
import '../repositories/administrations/cached_administrations_repository.dart';
import '../services/api_services.dart';
import '../services/log_service.dart';

/// Shared defaults for all administrations. Each value must remain a lowercase
/// string because that is what the backend expects.
const Map<String, String> baseAdministrationDefaults = {
  checkoutAfterSaleKey: "false",
  checkOUTTimerKey: "100",
  productInfoIntervalSecondsKey: "15",
  showProductQuantityListKey: "false",
  showInventoryBalanceKey: "false",
  dragAndDropProductKey: "false",
  posProductMenuasGridKey: "false",
  showProductsAndCategoriesHorizontalKey: "false",
  showModifierAsGridKey: "false",
  showMatrixAsGridKey: "false",
  showScaleKey: "false",
  posWeightValidationKey: "false",
  scaleWeightDeltaErrorRangeBelowKey: "180",
  scaleWeightDeltaErrorRangeAboveKey: "220",
  userLoginInDineInKey: "false",
  showSalesWithTipsKey: "false",
  showNumpadEveryWhereKey: "false",
  enableCustomerSelectionKey: "false",
  selectSalesManKey: "false",
  useUserAsSalesManKey: "false",
  selectUserOnSaleKey: "false",
  enterGuestNumberKey: "false",
  orderUsingCartKey: "false",
  defaultManualDiscountMethodKey: "false",
  defaultCustomerAsCompanyKey: "false",
  customerNameAtNewOrderKey: "false",
  noRetailCustomerSaleKey: "false",
  buttonFastPaymentCashKey: "false",
  buttonFastPaymentCreditCardKey: "false",
  buttonFastPaymentOnAccountKey: "false",
  buttonPrintToKitchenKey: "false",
  buttonPrintPreReceiptKey: "true",
  buttonSplitGuestOrderKey: "false",
  showFavoriteProductsButtonKey: "false",
  showAddSurchargeButtonKey: "false",
  showHoldOrderButtonKey: "false",
  showQuoteOrderButtonKey: "false",
  requestSignatureAfterPaymentKey: "false",
  showTaxKey: "false",
  showReprintButtonKey: "false",
  openFunctionPositionFormKey: "false",
  positionShowOrderStatusLabelKey: "false",
  showPositionTableAsGridKey: "false",
  posMenuMoveHomeKey: "false",
  posUseDoubleMenuKey: "false",
  backToEntryScreenAfterSaleKey: "false",
  localPrinterOrApiPrinterKey: "false",
  maxDiscountPercentageKey: "0",
  defaultTipPercentageKey: "2",
  tipCalculationBeforeTaxesKey: "false",
  enableBarcodeScanningTextBoxKey: "false",
  openCashTrayKey: "false",
  enableUsbCashTrayKey: "true",
  enableSerialCashTrayKey: "false",
  enableBluetoothCashTrayKey: "false",
  posSecondScreenImageKey: "",
  secondScreenDigitalSignageWebsiteKey: "",
  showSecondScreenButtonKey: "false",
  dueDateKey: "false",
  tableRefreshIntervalKey: "5",
  cacheTimerResetKey: "100",
  startingDayAmountKey: "1000",
  freeTableOnPaymentKey: "false",
  creditCardsIssuersKey: "",
  debitCardIssuerKey: "",
  vatKey: "",
  currentCurrencyKey: "",
  defaultMeasureKey: "",
  defaultPaymentTypeKey: "",
  bussinessThankMessageKey: "",
  bussinessAdditionalMessageKey: "",
  posPrintToKitchenAfterBillKey: "false",
  currencyFormatKey: "",
  sellInventoryMethodKey: "3",
  showNewOrderButtonKey: "true",
  showOrdersButtonKey: "true",
  showCurrentOrdersButtonKey: "true",
  showDeliveryButtonKey: "true",
  showPickUpButtonKey: "true",
  showDineInButtonKey: "true",
  showMenuButtonKey: "true",
  showTimeClockButtonKey: "true",
  showManagementButtonKey: "true",
  showCustomersButtonKey: "true",
  showCashTrayButtonKey: "true",
  showInventoryChangesButtonKey: "true",
  showLeadsButtonKey: "true",
  showTasksButtonKey: "true",
  showRemindersButtonKey: "true",
  showRefundButtonKey: "true",
  startingDayAmountFromPreviousDayKey: "false",
  moneyCountingEndDayKey: "false",
  allowDayNoCloseStartingKey: "false",
  paymentsCountingEndDayKey: "false",
  setStartingDayAmountKey: "false",
  enableBlindCashtrayKey: "false",
  categoryListLocationKey: "LEFT",
  enableAnimationsKey: "true",
  popupPromotionsKey: "false",
  posOrderLinePositionKey: "RIGHT",
  orderLineForEachProductKey: "false",
  showTablesOnOrderScreenKey: "false",
  enableCacheLocalKey: "false",
  showModifiersWithPriceKey: "false",
  showCustomerSelectionMethodeKey: "0",
  posShowSummaryFormKey: "false",
  enableMultiTabsOrderKey: "false",
  onlyOrderlineAtOrderScreenKey: "false",
  enablePriceChangeKey: "false",
  enableOrderDiscountKey: "false",
  posReceiptPrintingKey: "false",
  printReceiptTwiceKey: "false",
  defaultGenericProductBarcodeKey: "123",
  creditNoteApplicabilityKey: "0",
  useResolutionKey: "false",
  buttonBorderRadiusKey: "5",
  surfaceBorderRadiusKey: "5",
  matrixXAtributeKey: "Color",
  useMatrixKey: "false",
  multipleMatrixSaleSelectionKey: "false",
  // Inventory counting
  receptionWithCostKey: "false",
  inventoryCountingEnableReasonKey: "false",
  inventoryCountingEnableSerialNumberKey: "false",
  inventoryCountingEnableLotNumberKey: "false",
  quantityChangePermissionKey: "false",
  showAddReceptionButtonKey: "false",
  showAddInventoryCountingButtonKey: "false",
  filterInventoryCountingByEmployeeKey: "false",
  showInventoryCountingItemImageKey: "false",
  enableDefaultBulkKey: "false",
  enableMobileScannerKey: "false",
  showButtonMoveToWarehouseKey: "false",
  enableBarcodeEnterKeyKey: "false",
  enableShowAllButtonKey: "false",
  showCountingEditButtonKey: "false",
  showReceptionEditButtonKey: "false",
  showCountingViewButtonKey: "false",
  showReceptionViewButtonKey: "false",
  updateCostAfterTaxKey: "false",
  showPriceWithTaxKey: "false",
  showChooseProductButtonKey: "false",
  requestInventoryMovementKey: "false",
};

/// Per-AppType overrides. Only the keys present here will be updated when a
/// business profile is switched.
const Map<AppType, Map<String, String>> appTypeAdministrationOverrides = {
  AppType.Restaurant: {
    showTablesOnOrderScreenKey: "true",
    posMenuMoveHomeKey: "true",
    posUseDoubleMenuKey: "true",
    defaultTipPercentageKey: "10",
    tipCalculationBeforeTaxesKey: "true",
    showTaxKey: "true",
    showMenuButtonKey: "true",
    showDeliveryButtonKey: "true",
    showPickUpButtonKey: "true",
  },
  AppType.Waiter: {
    showTablesOnOrderScreenKey: "true",
    posMenuMoveHomeKey: "true",
    buttonFastPaymentCashKey: "true",
    buttonFastPaymentCreditCardKey: "true",
    showMenuButtonKey: "true",
    showHoldOrderButtonKey: "true",
    showQuoteOrderButtonKey: "false",
  },
  AppType.FastFood: {
    posMenuMoveHomeKey: "true",
    showFavoriteProductsButtonKey: "true",
    showAddSurchargeButtonKey: "true",
    buttonFastPaymentCashKey: "true",
    buttonFastPaymentCreditCardKey: "true",
  },
  AppType.Retail: {
    orderUsingCartKey: "false",
    showInventoryBalanceKey: "true",
    enableBarcodeScanningTextBoxKey: "true",
    buttonFastPaymentCashKey: "true",
    buttonFastPaymentCreditCardKey: "true",
    showHoldOrderButtonKey: "true",
    showQuoteOrderButtonKey: "true",
    showTablesOnOrderScreenKey: "false",
  },
  AppType.GroceryStore: {
    orderUsingCartKey: "false",
    showInventoryBalanceKey: "true",
    enableBarcodeScanningTextBoxKey: "true",
    showScaleKey: "true",
    posWeightValidationKey: "true",
    showModifiersWithPriceKey: "true",
    buttonFastPaymentCashKey: "true",
    buttonFastPaymentCreditCardKey: "true",
  },
  AppType.Pharmacy: {
    orderUsingCartKey: "false",
    enableBarcodeScanningTextBoxKey: "true",
    showInventoryBalanceKey: "true",
    showHoldOrderButtonKey: "true",
    showQuoteOrderButtonKey: "true",
    showRefundButtonKey: "true",
  },
  AppType.Boutique: {
    showInventoryBalanceKey: "true",
    buttonFastPaymentCashKey: "true",
    showFavoriteProductsButtonKey: "true",
    showHoldOrderButtonKey: "true",
    showQuoteOrderButtonKey: "true",
    orderUsingCartKey: "false",
  },
  AppType.BeautySaloon: {
    showTasksButtonKey: "true",
    showRemindersButtonKey: "true",
    showLeadsButtonKey: "true",
    defaultTipPercentageKey: "15",
    tipCalculationBeforeTaxesKey: "true",
  },
  AppType.Services: {
    showTasksButtonKey: "true",
    showRemindersButtonKey: "true",
    showLeadsButtonKey: "true",
    showQuoteOrderButtonKey: "true",
    showHoldOrderButtonKey: "true",
  },
  AppType.Jobber: {
    showLeadsButtonKey: "true",
    showTasksButtonKey: "true",
    showRemindersButtonKey: "true",
    showQuoteOrderButtonKey: "true",
    showHoldOrderButtonKey: "true",
  },
  AppType.Negotiate: {
    showQuoteOrderButtonKey: "true",
    showHoldOrderButtonKey: "true",
    showRemindersButtonKey: "true",
    showLeadsButtonKey: "true",
  },
  AppType.WholeSale: {
    showInventoryBalanceKey: "true",
    showHoldOrderButtonKey: "true",
    showQuoteOrderButtonKey: "true",
    showRefundButtonKey: "true",
    buttonFastPaymentCashKey: "true",
    buttonFastPaymentCreditCardKey: "true",
  },
};

class AdministrationDefaults {
  const AdministrationDefaults._();

  static Map<String, String> effective(AppType? appType) {
    final Map<String, String> result =
        Map<String, String>.from(baseAdministrationDefaults);
    if (appType != null) {
      final overrides = appTypeAdministrationOverrides[appType];
      if (overrides != null) {
        result.addAll(overrides);
      }
    }
    return result;
  }

  static Map<String, String> overridesFor(AppType? appType) {
    if (appType == null) return const {};
    return Map<String, String>.from(
        appTypeAdministrationOverrides[appType] ?? const {});
  }

  static Future<List<String>> createMissing(BuildContext context,
      {AppType? appType}) async {
    final logService = LogService();
    await logService.init();

    if (administrations.isEmpty) {
      await logService.log(
          'WARNING',
          "Administrations list is empty in createMissing. "
              "This should not happen if administrations were loaded from splash screen. "
              "Skipping creation to prevent duplicates.");
      debugPrint("WARNING: Administrations list is empty in createMissing. "
          "This should not happen if administrations were loaded from splash screen. "
          "Skipping creation to prevent duplicates. "
          "Administrations should be loaded before calling createMissing.");
      return const [];
    }

    final expectedConfigs = AdministrationDefaults.effective(appType);
    final List<String> createdConfigs = [];

    await logService.log(
        'INFO',
        "createMissing: Checking ${expectedConfigs.length} expected configs "
            "against ${administrations.length} existing administrations");
    debugPrint(
        "createMissing: Checking ${expectedConfigs.length} expected configs "
        "against ${administrations.length} existing administrations");

    for (final entry in expectedConfigs.entries) {
      final existing = administrations.firstWhere(
        (element) => element["administrationName"] == entry.key,
        orElse: () => <String, dynamic>{},
      );
      if (existing.isEmpty) {
        await logService.log('INFO',
            "Creating missing administration: ${entry.key} = ${entry.value}");
        debugPrint(
            "Creating missing administration: ${entry.key} = ${entry.value}");
        final admin =
            await _createAdministration(context, entry.key, entry.value);
        if (admin != null) {
          createdConfigs.add(entry.key);
        }
      }
    }

    return createdConfigs;
  }

  static Future<List<String>> applyOverrides(
      BuildContext context, AppType appType) async {
    final overrides = AdministrationDefaults.overridesFor(appType);
    if (overrides.isEmpty) {
      return const [];
    }

    if (signedUser == null || signedUser!.employeeId == null) {
      throw Exception("Signed user is required to update administrations");
    }

    final List<String> updated = [];
    final employeeId = signedUser!.employeeId!;

    for (final entry in overrides.entries) {
      final int index = administrations.indexWhere(
        (element) => element["administrationName"] == entry.key,
      );

      if (index == -1) {
        final admin = await _createAdministration(
          context,
          entry.key,
          entry.value,
        );
        if (admin != null) {
          updated.add(entry.key);
        }
        continue;
      }

      final Map<String, dynamic> existing =
          Map<String, dynamic>.from(administrations[index] as Map);

      if (existing["administrationValue"] == entry.value) {
        continue;
      }

      existing["administrationValue"] = entry.value;
      administrations[index] = existing;
      updateLocalAdministration(existing);

      try {
        await updateAdministration(existing, employeeId);
        await CachedAdministrationsRepository()
            .updateAdministrationInCache(branchId, existing);
        updated.add(entry.key);
      } catch (e) {
        debugPrint("Failed to update administration ${entry.key}: $e");
      }
    }

    return updated;
  }

  static Future<Map<String, dynamic>?> _createAdministration(
    BuildContext context,
    String name,
    String value,
  ) async {
    try {
      final resp = await addAdministration(
        Administration(
          administrationName: name,
          administrationValue: value.toLowerCase(),
          employeeId: signedUser?.employeeId ?? nullId,
          branchId: branchId,
          companyId:
              defaultCompany != null ? defaultCompany!["companyId"] : nullId,
          createdBranchId: branchId,
        ),
        context,
      );

      if (resp is Map && (resp['isSuccessful'] == true)) {
        final data = resp['data'] as Map?;
        if (data != null) {
          return await _persistAdministration(data);
        }
      }

      // The bulk fetch (getAllByBranchAndNames / getByDynamicFilter) is known to
      // return an incomplete set on some branches, so a record can exist in the
      // DB yet be absent from globalAdministrations. In that case create returns
      // "already exists" (statusCode 1200005). Treat that as a signal to recover
      // the real record via the single-record GetByName endpoint (which is not
      // subject to the bulk-fetch cap) instead of silently dropping it.
      if (_isAlreadyExists(resp)) {
        return await _recoverExisting(context, name);
      }

      debugPrint(
          "Failed to create administration $name: ${resp is Map ? resp['message'] : resp}");
    } catch (e) {
      debugPrint("Failed to create administration $name: $e");
    }
    return null;
  }

  /// True when a create response indicates the record already exists in the DB.
  static bool _isAlreadyExists(dynamic resp) {
    if (resp is! Map) return false;
    if (resp['isSuccessful'] == true) return false;
    final code = resp['statusCode']?.toString();
    if (code == '1200005') return true;
    final message = resp['message']?.toString().toLowerCase() ?? '';
    return message.contains('already exists');
  }

  /// Pulls a record the bulk fetch missed via GetByName and persists it locally.
  static Future<Map<String, dynamic>?> _recoverExisting(
    BuildContext context,
    String name,
  ) async {
    try {
      final record = await getAdministrationByName(name, context);
      if (record is Map) {
        debugPrint("Recovered existing administration via GetByName: $name");
        return await _persistAdministration(record);
      }
      debugPrint(
          "Administration $name reported as existing but GetByName returned nothing");
    } catch (e) {
      debugPrint("Failed to recover existing administration $name: $e");
    }
    return null;
  }

  /// Normalizes a backend administration record and writes it into the local
  /// lists + cache. Shared by the create-success and already-exists-recovery
  /// paths so both stay consistent.
  static Future<Map<String, dynamic>> _persistAdministration(Map data) async {
    final adminMap = <String, dynamic>{
      'administrationId': data['administrationId'],
      'administrationName': data['administrationName'],
      'administrationValue':
          normalizeAdministrationValue(data['administrationValue']),
      'roleId': data['roleId'],
      'branchId': data['branchId'],
      'updated_on': DateTime.now().toIso8601String(),
      'is_active': true,
    };

    await CachedAdministrationsRepository()
        .updateAdministrationInCache(branchId, adminMap);
    updateLocalAdministration(adminMap);
    administrations.add(adminMap);
    return adminMap;
  }
}
