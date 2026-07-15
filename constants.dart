import 'package:flutter/material.dart';

// colors
const Color kPrimaryColor = Color(0xFF6200EA); // Deep AI Purple/Indigo
const Color kBlueAccentColor = Color(0xFF00E5FF); // Glowing AI Cyan
const LinearGradient kPrimaryGradient = LinearGradient(
  colors: [
    Color(0xFF0052FF), // Electric Blue
    Color(0xFF6200EA), // Deep AI Purple
  ],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
Color kTextColor = const Color(0xFF0F172A); // Slate 900
const Color kTextColor54 = Color(0x8A0F172A); // Slate 900 with 54% opacity
const Color kTextWhiteColor = Color(0xFFFFFFFF);
const Color kTextBlackColor = Color(0xFF0F172A); // Slate 900
const Color kGreenColor = Color(0xFF10B981); // Emerald 500
// Accessible Pay/success fill: Emerald 700 → ~5.5:1 contrast with white text (WCAG AA).
// Use this (not kGreenColor) wherever white text sits on a green button.
const Color kPayGreenColor = Color(0xFF047857); // Emerald 700
const Color kWhiteColor = Color(0xFFFFFFFF);
const Color kBlackColor = Color(0xFF0F172A); // Slate 900
const Color kGreyColor = Color(0xFF64748B); // Slate 500
const Color kTransparentColor = Colors.transparent;
const Color kRedColor = Color(0xFFEF4444); // Red 500
const Color kOrangeColor = Color(0xFFF59E0B); // Amber 500
const Color kYellowColor = Color(0xFFFBBF24); // Amber 400
const Color kBlueColor = Color(0xFF0052FF); // Electric Blue
Color kLabelColor = const Color(0xFFE2E8F0); // Slate 200
Color kBackgroundColor = const Color(0xFFF8FAFC); // Slate 50
Color greyWithOpacity2 = Color(0xFF64748B).withValues(alpha: 0.2);
Color greyWithOpacity5 = Color(0xFF64748B).withValues(alpha: 0.5);
Color customTextColor = Color(0xFF334155).withValues(alpha: 0.8); // Slate 700

var outlineInputBorder = OutlineInputBorder(
    borderSide: const BorderSide(
      color: Colors.grey,
    ),
    borderRadius: appSurfaceRadius);

// Minimum interactive target sizes (WCAG 2.5.5 / fat-finger safe on POS hardware).
const double kMinTouchTarget = 44.0;
const double kMinTouchTargetPrimary = 48.0;

// Unified Spacing System
const double kPaddingSmall = 8.0;
const double kPaddingMedium = 16.0;
const double kPaddingLarge = 24.0;

// Global UI radiuses (controlled by administrations)
double appButtonRadiusValue = 5;
double appSurfaceRadiusValue = 5;
BorderRadius appButtonRadius = BorderRadius.circular(appButtonRadiusValue);
BorderRadius appSurfaceRadius = BorderRadius.circular(appSurfaceRadiusValue);

BorderRadius fullRoundedRadius = BorderRadius.circular(100);
// All rounded radius variables now use the global surface radius
BorderRadius get roundedRadiusBy10 => appSurfaceRadius;
BorderRadius get roundedRadiusBy5 => appSurfaceRadius;
BorderRadius get roundedRadiusBy15 => appSurfaceRadius;
BorderRadius get roundedRadiusBy30 => appSurfaceRadius;
BorderRadius get roundedRadiusBy50 => appSurfaceRadius;
BoxDecoration get containerDecoration =>
    BoxDecoration(color: Colors.transparent, borderRadius: appSurfaceRadius);

const paddingBy10 = EdgeInsets.all(kPaddingSmall);
const paddingBy20 = EdgeInsets.all(20);
const paddingBy5 = EdgeInsets.all(5);
SizedBox sizedBox10 = const SizedBox(
  height: 10,
);
SizedBox sizedBox5 = const SizedBox(
  height: 5,
);
SizedBox sizedBox20 = const SizedBox(
  height: 20,
);
SizedBox sizedBox30 = const SizedBox(
  height: 30,
);
SizedBox sizedBox50 = const SizedBox(
  height: 50,
);
SizedBox sizedBox100 = const SizedBox(
  height: 100,
);
SizedBox sizedBoxWidth10 = const SizedBox(
  width: 10,
);
SizedBox sizedBoxWidth20 = const SizedBox(
  width: 20,
);
SizedBox sizedBoxWidth30 = const SizedBox(
  width: 30,
);
SizedBox sizedBoxWidth50 = const SizedBox(
  width: 50,
);
SizedBox sizedBoxWidth100 = const SizedBox(
  width: 100,
);
SizedBox sizedBoxWidth5 = const SizedBox(
  width: 5,
);

/// Default and current app font (professional POS). Updated from Settings; persisted by GlobalData.
const String kDefaultFontFamily = 'Inter';
String appFontFamily = kDefaultFontFamily;

/// App-wide text scale for accessibility (1.0 = 100%). Updated from
/// Settings → Text size, persisted by GlobalData, and applied globally via the
/// MediaQuery textScaler in main.dart so every screen's text grows/shrinks.
const double kDefaultTextScale = 1.0;
const double kMinTextScale = 0.8; // 80%
// Capped at 120%: beyond this, fixed-height chrome (toolbars, chips, the
// Print/Pay row) starts to overflow. Two-line boxes that are tight even within
// this range scale their height with the text (see _buildPayPrintButtonsRow,
// OrderTabsBar.tabRowHeight).
const double kMaxTextScale = 1.2; // 120%
const double kTextScaleStep = 0.1; // +/- per tap
double appTextScale = kDefaultTextScale;

/// Applies the current app font to any TextStyle (e.g. for custom styles that don't use theme/constants).
TextStyle withAppFont(TextStyle base) => base.copyWith(fontFamily: appFontFamily);

TextStyle get textSmallStyle =>
    TextStyle(color: kTextColor, fontSize: 12, fontFamily: appFontFamily);
TextStyle get textSmallWhiteStyle =>
    TextStyle(color: Colors.white, fontSize: 12, fontFamily: appFontFamily);
TextStyle get textSmallBlackStyle =>
    TextStyle(color: Colors.black, fontSize: 12, fontFamily: appFontFamily);
TextStyle get textMediumStyle => TextStyle(
      color: kTextColor,
      fontSize: 18,
      fontWeight: FontWeight.w900,
      fontFamily: appFontFamily,
    );
TextStyle get textNormalWhiteStyle => TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      fontFamily: appFontFamily,
    );
TextStyle get textNormalBlackStyle => TextStyle(
      color: Colors.black,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      fontFamily: appFontFamily,
    );
TextStyle get textNormalStyle => TextStyle(
      color: kTextColor,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      fontFamily: appFontFamily,
    );
TextStyle get textLargeStyle => TextStyle(
      color: kTextColor54,
      fontSize: 32,
      fontWeight: FontWeight.w900,
      fontFamily: appFontFamily,
    );
TextStyle get kLabelStyle => TextStyle(
      color: const Color(0xffB9B9B9),
      fontWeight: FontWeight.bold,
      fontSize: 16,
      fontFamily: appFontFamily,
    );
var kUnderLineInputBorder =
    const UnderlineInputBorder(borderSide: BorderSide(color: kTextColor54));

enum Priority {Lowest,Low,Normal,High,Highest,Urgent}
enum Status {Open,InWork,Done,Reassigned,ReDone,Finished}
enum TimeClockValue { checkIn, checkOut, breaking, work }

String retailCustomer = "11111111-2222-4444-aaaa-aaaaaaaaaaaa";
String deliveryCustomer = "11111111-2222-4444-aaaa-aaaaaaaaaaaa";
String dineInCustomer ="11111111-2222-4444-aaaa-aaaaaaaaaaaa";
String pickUpCustomer ="11111111-2222-4444-aaaa-aaaaaaaaaaaa";
enum CardTypes {CreditCard,DebitCard}

/// Backend `reservation_status` codes for a dine-in table position entry.
///
/// These describe a table's service state (this is the table `reservation_status`
/// field — not room reservation). [All] (100) is a filter-only sentinel meaning
/// "no status filter"; it is never a value the API stores on an entry. Compare
/// against [value].
enum ReservationStatus {
  Clean(0),
  WaitingForOrder(1),
  WaitingKitchen(2),
  NeedCleaning(3),
  Payed(4),
  Served(5),
  All(100);

  const ReservationStatus(this.value);
  final int value;
}
enum SellInventoryMethod {AskWhenSale,DoNotSale,ManagerPermission,Sale,SellOnlyAvailable}
enum PaymentTypes {
  Cash,
  CreditCard,
  Check,
  Account,
  DebitCard,
  Receipt,
  GiftCard,
  FoodStamp,
  Coupons,
  Refunded,
  CreditNote,
  LoyalityPoints,
  ConfirmRequest,
  CashonDelivery,
  OnlinePayment,
  NONE
}

enum AppType {
  Retail,
  Restaurant,
  Waiter,
  Boutique,
  BeautySaloon,
  Jobber,
  Services,
  Negotiate,
  Pharmacy,
  WholeSale,
  GroceryStore,
  FastFood
}

enum OrderType {
  DineIn,
  Bar,
  PickUp,
  Delivery,
  TakeOut,
  RoomService,
  RoomRetail,
  Retail,
  Refund,
  Restaurant
}

enum OrderStatuses {
  Opened,
  Payed,
  PartialPayed,
  Closed,
  Returns,
  Deleted,
  CheckOUT,
  Splited,
  Layaway,
  Accepted,
  Canceled,
  PartialReturn,
  CanceledLayaway,
  RecurringGenerated,
  Quote,
  PaymentConfirm,
  CashonDelivery,
  OnHold,
  Dispatched,
  PartialDispatched,
}

// List<AppType> appTypes = [
//   AppType("DineIn ", 0),
//   AppType("BAR", 1),
//   AppType("PickUp", 2),
//   AppType("Delivery", 3),
//   AppType("TakeOut", 4),
//   AppType("RoomService", 5),
//   AppType("RoomRetail", 6),
//   AppType("Retail ", 7),
//   AppType("Refund", 8),
//   AppType("Restaurant", 9),
//   AppType("RoomRetail", 6),
//   AppType("RoomRetail", 6),
// ];

TimeClockValue selectedTimeClock = TimeClockValue.checkIn;
AppType? selectedAppType;

///variables.
String token = "";
int numberOfGuests = 0;
String baseUrl = "";
String webBackUrl = "";
const String nullId = "00000000-0000-0000-0000-000000000000";

enum EntryTypes {
  Sale,
  Purchase,
  Return,
  ProductionSource,
  ProductionDestination,
  InventoryModificationAdd,
  InventoryModificationSubstract,
  InventoryMove,
  InventoryCounting,
  Refund,
  NONE,
  Layaway,
  MoveBack,
  InventoryMovetoBranch,
  RentingMovementOut,
  RentingMovementIn,
  Renting,
  ReturntoSupplier,
  MoveOutFromBranch,
  MoveInToBranch,
  ServiceEntry,
  ServiceExit,
  ThrowOut,
  DispatchReturn,
  DispatchCancel,
  Adjust,
  InternalUse}
// cash tray types.
enum CashTrayType { usb, serial, bluetooth }
