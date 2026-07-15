import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/services/sharedpreferences/shared_preferences_storage.dart';
import '../models/employee.dart';
import '../models/user.dart';

class GlobalData with ChangeNotifier{

  Employee _signedEmployee = Employee();
  User _signedUser = User();
  Map _branch = {};
  Map _station = {};
  Map _cashTray = {};
  int _timeClockValue = -1;
  bool _isUserActive = true;

  bool get isUserActive => _isUserActive;
  void setUserActive(bool isActive) {
    _isUserActive = isActive;
    notifyListeners();
  }
  void setSignedUser(User user){
    _signedUser = user;
    notifyListeners();
  }
  void setSignedBranch(Map branch){
    _branch = branch;
    notifyListeners();
  }
  void setSignedStation(Map station){
    _station = station;
    notifyListeners();
  }
  void setSignedCashTray(Map cashTray){
    _cashTray = cashTray;
    notifyListeners();
  }
  void setEmployee(Employee employee){
    _signedEmployee = employee;
    notifyListeners();
  }
  void setTimeClockValue(int timeClockValue){
    _timeClockValue = timeClockValue;
    notifyListeners();
  }

  int get timeClockValue => _timeClockValue;
  User get signedUser => _signedUser;
  Employee get signedEmployee => _signedEmployee;
  Map get branch => _branch;
  Map get station => _station;
  Map get cashTray => _cashTray;





  // light theme and dark theme implementation (base; font applied in _buildThemeWithFont)

  ThemeData get darkTheme => ThemeData(
    scaffoldBackgroundColor: const Color(0xFF13131F),
    colorScheme: ColorScheme.dark(
      primary: kPrimaryColor,
      onPrimary: kWhiteColor,
      surface: const Color(0xFF1E1E2E),
      onSurface: kWhiteColor,
      surfaceContainerHighest: const Color(0xFF2A2A3E),
      outlineVariant: const Color(0xFF3A3A50),
      outline: const Color(0xFF5A5A70),
      onSurfaceVariant: const Color(0xFFB0B0C8),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF1E1E2E),
      surfaceTintColor: kTransparentColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: kWhiteColor,
      iconTheme: const IconThemeData(color: kWhiteColor),
      actionsIconTheme: const IconThemeData(color: kWhiteColor),
      titleTextStyle: TextStyle(
        color: kWhiteColor,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        fontFamily: appFontFamily,
      ),
    ),
    primaryColor: kTextBlackColor,
    brightness: Brightness.dark,
    primarySwatch: buildMaterialColor(kGreyColor),
    dividerColor: kWhiteColor.withValues(alpha: 0.10),
  );

  ThemeData get lightTheme => ThemeData(
    primaryColor: kPrimaryColor,
    brightness: Brightness.light,
    primarySwatch: buildMaterialColor(kPrimaryColor),
    appBarTheme: AppBarTheme(
      backgroundColor: kWhiteColor,
      surfaceTintColor: kTransparentColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: kTextBlackColor,
      iconTheme: const IconThemeData(color: kTextBlackColor),
      actionsIconTheme: const IconThemeData(color: kTextBlackColor),
      titleTextStyle: TextStyle(
        color: kTextBlackColor,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        fontFamily: appFontFamily,
      ),
    ),
  );

  ThemeData _themeData = ThemeData();
  ThemeData getTheme() => _themeData;

  /// Returns TextTheme for the given font family and brightness (for theme building).
  TextTheme _textThemeFor(String fontFamily, Brightness brightness) {
    final base = brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;
    switch (fontFamily) {
      case 'Inter':
        return GoogleFonts.interTextTheme(base);
      case 'Montserrat':
        return GoogleFonts.montserratTextTheme(base);
      case 'Poppins':
        return GoogleFonts.poppinsTextTheme(base);
      case 'Open Sans':
        return GoogleFonts.openSansTextTheme(base);
      case 'Lato':
        return GoogleFonts.latoTextTheme(base);
      case 'Roboto':
        return GoogleFonts.robotoTextTheme(base);
      case 'Nunito':
        return GoogleFonts.nunitoTextTheme(base);
      case 'Work Sans':
        return GoogleFonts.workSansTextTheme(base);
      case 'Source Sans 3':
        return GoogleFonts.sourceSans3TextTheme(base);
      case 'DM Sans':
        return GoogleFonts.dmSansTextTheme(base);
      case 'Plus Jakarta Sans':
        return GoogleFonts.plusJakartaSansTextTheme(base);
      case 'Manrope':
        return GoogleFonts.manropeTextTheme(base);
      case 'Outfit':
        return GoogleFonts.outfitTextTheme(base);
      default:
        return GoogleFonts.interTextTheme(base);
    }
  }

  /// Builds theme (dark or light) with the given font family and applies radii.
  ThemeData _buildThemeWithFont(bool isDark, String fontFamily) {
    final base = isDark ? darkTheme : lightTheme;
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final withFont = base.copyWith(
      textTheme: _textThemeFor(fontFamily, brightness),
    );
    final btnAdmin = getLocalAdministrationByName(buttonBorderRadiusKey);
    final surfaceAdmin = getLocalAdministrationByName(surfaceBorderRadiusKey);
    final buttonRadius = _parseRadius(
      btnAdmin?["administrationValue"]?.toString(),
      fallback: 5,
    );
    final surfaceRadius = _parseRadius(
      surfaceAdmin?["administrationValue"]?.toString(),
      fallback: 5,
    );
    return _applyRadiiToTheme(
      withFont,
      buttonRadius: buttonRadius,
      surfaceRadius: surfaceRadius,
    );
  }

  double _parseRadius(String? raw, {required double fallback}) {
    if (raw == null) return fallback;
    final v = double.tryParse(raw.toString().trim());
    if (v == null) return fallback;
    return v.clamp(0.0, 60.0).toDouble();
  }

  ThemeData _applyRadiiToTheme(
    ThemeData base, {
    required double buttonRadius,
    required double surfaceRadius,
  }) {
    final radiusBtn = BorderRadius.circular(buttonRadius);
    final radiusSurface = BorderRadius.circular(surfaceRadius);

    final buttonShape = RoundedRectangleBorder(borderRadius: radiusBtn);
    final surfaceShape = RoundedRectangleBorder(borderRadius: radiusSurface);

    final border = OutlineInputBorder(
      borderSide: const BorderSide(color: kGreyColor),
      borderRadius: BorderRadius.circular(surfaceRadius),
    );
    final focusedBorder = OutlineInputBorder(
      borderSide: const BorderSide(color: kPrimaryColor, width: 1.5),
      borderRadius: BorderRadius.circular(surfaceRadius),
    );

    final textTheme = base.textTheme;
    return base.copyWith(
      cardTheme: base.cardTheme.copyWith(shape: surfaceShape),
      dialogTheme: base.dialogTheme.copyWith(shape: surfaceShape),
      bottomSheetTheme:
          base.bottomSheetTheme.copyWith(shape: surfaceShape),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        border: border,
        enabledBorder: border,
        focusedBorder: focusedBorder,
        contentPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: kPaddingMedium),
        hintStyle: textTheme.bodyMedium,
        labelStyle: textTheme.bodySmall,
        floatingLabelStyle: textTheme.bodySmall,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(shape: buttonShape),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(shape: buttonShape),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: buttonShape),
      ),
    );
  }

  /// Apply global UI radiuses from administrations.
  /// Call this after administrations are loaded or updated to refresh UI live.
  void applyUiRadiiFromAdministrations() {
    final btnAdmin = getLocalAdministrationByName(buttonBorderRadiusKey);
    final surfaceAdmin = getLocalAdministrationByName(surfaceBorderRadiusKey);

    final buttonRadius = _parseRadius(
      btnAdmin?["administrationValue"]?.toString(),
      fallback: 5,
    );
    final surfaceRadius = _parseRadius(
      surfaceAdmin?["administrationValue"]?.toString(),
      fallback: 5,
    );

    // Update global radiuses (exact: if user sets 5, it must be 5 everywhere)
    appButtonRadiusValue = buttonRadius;
    appSurfaceRadiusValue = surfaceRadius;
    appButtonRadius = BorderRadius.circular(appButtonRadiusValue);
    appSurfaceRadius = BorderRadius.circular(appSurfaceRadiusValue);

    // roundedRadiusBy5, roundedRadiusBy10, etc. and containerDecoration are
    // getters in constants.dart that return appSurfaceRadius; no assignment needed.

    outlineInputBorder = OutlineInputBorder(
      borderSide: const BorderSide(color: kGreyColor),
      borderRadius: appSurfaceRadius,
    );

    // Update theme so Material widgets update live too
    _themeData = _applyRadiiToTheme(
      _themeData,
      buttonRadius: buttonRadius,
      surfaceRadius: surfaceRadius,
    );

    notifyListeners();
  }

  GlobalData() {
    _initTheme();
  }

  Future<void> _initTheme() async {
    final isNightMode = await MyStorageManager.readData('isNightMode') ?? false;
    final savedFont = await MyStorageManager.readData('appFontFamily');
    appFontFamily = (savedFont is String && savedFont.isNotEmpty)
        ? savedFont
        : kDefaultFontFamily;
    // Accessibility text scale (persisted as a String since MyStorageManager
    // only handles int/String/bool).
    final savedScale = await MyStorageManager.readData('appTextScale');
    final parsedScale = savedScale is String
        ? double.tryParse(savedScale)
        : (savedScale is num ? savedScale.toDouble() : null);
    appTextScale = (parsedScale ?? kDefaultTextScale)
        .clamp(kMinTextScale, kMaxTextScale)
        .toDouble();
    _themeData = _buildThemeWithFont(isNightMode, appFontFamily);
    if (isNightMode) {
      kTextColor = kTextWhiteColor;
    } else {
      kTextColor = kTextBlackColor;
    }
    outlineInputBorder = OutlineInputBorder(
      borderSide: const BorderSide(color: kGreyColor),
      borderRadius: appSurfaceRadius,
    );
    applyUiRadiiFromAdministrations();
    notifyListeners();
  }

// bool get isDarkMode => themeMode == ThemeMode.dark;
//   void toggleTheme(bool isOn) {
//     themeMode = isOn ? ThemeMode.dark : ThemeMode.light;
//     notifyListeners();
//   }


  void setThemeMode(bool isNightMode) async {
    kTextColor = isNightMode ? kTextWhiteColor : kTextBlackColor;
    MyStorageManager.saveData('isNightMode', isNightMode);
    _themeData = _buildThemeWithFont(isNightMode, appFontFamily);
    notifyListeners();
  }

  /// Updates app font (from Settings). Saves to storage, updates theme, notifies listeners.
  Future<void> setAppFontFamily(String fontFamily) async {
    if (fontFamily == appFontFamily) return;
    appFontFamily = fontFamily;
    MyStorageManager.saveData('appFontFamily', fontFamily);
    final isDark = _themeData.brightness == Brightness.dark;
    _themeData = _buildThemeWithFont(isDark, appFontFamily);
    notifyListeners();
  }

  // ── Accessibility: app-wide text scale ─────────────────────────────────────
  /// Current text scale (1.0 = 100%). Applied globally via the MediaQuery
  /// textScaler in main.dart.
  double get textScale => appTextScale;

  /// Sets the app-wide text scale (from Settings → Text size). Clamps to
  /// [kMinTextScale, kMaxTextScale], rounds to avoid +/- step drift, persists,
  /// and notifies so every screen re-renders at the new size.
  Future<void> setTextScale(double scale) async {
    final clamped = scale.clamp(kMinTextScale, kMaxTextScale).toDouble();
    final rounded = (clamped * 100).round() / 100; // kill float drift
    if (rounded == appTextScale) return;
    appTextScale = rounded;
    MyStorageManager.saveData('appTextScale', appTextScale.toString());
    notifyListeners();
  }

  Future<void> increaseTextScale() =>
      setTextScale(appTextScale + kTextScaleStep);
  Future<void> decreaseTextScale() =>
      setTextScale(appTextScale - kTextScaleStep);
  Future<void> resetTextScale() => setTextScale(kDefaultTextScale);
}


