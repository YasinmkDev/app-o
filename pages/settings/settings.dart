// settings.dart

import 'dart:ui';
import 'package:resturantpos/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'package:resturantpos/data/administration_defaults.dart';
import 'package:resturantpos/global/global_data.dart';
import 'package:resturantpos/pages/management/administration management/modify_parameters.dart';
import 'package:resturantpos/pages/management/payment_gateway_settings/payment_gateway_settings.dart';
import 'package:resturantpos/pages/printing%20page/print_repository.dart';
import 'package:resturantpos/services/hive_services.dart';
import 'package:resturantpos/services/isar_services/isar_services.dart';

import '../../constants.dart';
import '../../constants/app_version.dart';
import '../../global/global_functions.dart' hide showSuccess;
import '../../global/global_vars.dart';
import '../../models/user.dart';
import '../../models/language.dart';
import '../../widgets/components/general/success dialog.dart';
import '../branch/branches.dart';
import '../inventories/inventory pages/select_inventory.dart';
import '../logs/logs_page.dart';
import '../splash_screen.dart';
import '../users and employees/change_user.dart';

/// Font options for the Typography settings section (name = persistence/key, label = short tag).
const List<Map<String, String>> _typographyFonts = [
  {'name': 'Inter', 'label': 'Professional'},
  {'name': 'Montserrat', 'label': 'Geometric'},
  {'name': 'Poppins', 'label': 'Friendly'},
  {'name': 'Open Sans', 'label': 'Neutral'},
  {'name': 'Lato', 'label': 'Warm'},
  {'name': 'Roboto', 'label': 'Classic'},
  {'name': 'Nunito', 'label': 'Rounded'},
  {'name': 'Work Sans', 'label': 'Modern'},
  {'name': 'Source Sans 3', 'label': 'Clear'},
  {'name': 'DM Sans', 'label': 'Minimal'},
  {'name': 'Plus Jakarta Sans', 'label': 'Contemporary'},
  {'name': 'Manrope', 'label': 'Soft'},
  {'name': 'Outfit', 'label': 'Clean'},
];

/// Returns a TextStyle for the given font family (preview in typography grid).
TextStyle _previewStyleForFont(String fontFamily, Color color) {
  const double fontSize = 16;
  switch (fontFamily) {
    case 'Inter':
      return GoogleFonts.inter(fontSize: fontSize, color: color);
    case 'Montserrat':
      return GoogleFonts.montserrat(fontSize: fontSize, color: color);
    case 'Poppins':
      return GoogleFonts.poppins(fontSize: fontSize, color: color);
    case 'Open Sans':
      return GoogleFonts.openSans(fontSize: fontSize, color: color);
    case 'Lato':
      return GoogleFonts.lato(fontSize: fontSize, color: color);
    case 'Roboto':
      return GoogleFonts.roboto(fontSize: fontSize, color: color);
    case 'Nunito':
      return GoogleFonts.nunito(fontSize: fontSize, color: color);
    case 'Work Sans':
      return GoogleFonts.workSans(fontSize: fontSize, color: color);
    case 'Source Sans 3':
      return GoogleFonts.sourceSans3(fontSize: fontSize, color: color);
    case 'DM Sans':
      return GoogleFonts.dmSans(fontSize: fontSize, color: color);
    case 'Plus Jakarta Sans':
      return GoogleFonts.plusJakartaSans(fontSize: fontSize, color: color);
    case 'Manrope':
      return GoogleFonts.manrope(fontSize: fontSize, color: color);
    case 'Outfit':
      return GoogleFonts.outfit(fontSize: fontSize, color: color);
    default:
      return GoogleFonts.inter(fontSize: fontSize, color: color);
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Keep your supported languages here
  final List<String> _languages = [
    "English",
    "Spanish",
    "Hebrew",
    "Arabic",
    "Portuguese",
    "German"
  ];
  String _selectedLang = "English";
  GlobalData _theme = GlobalData();
  late AppType _currentAppType;
  bool _adminEmployeeWarningShown = false;

  final _flag = <String, String>{
    'English': '🇺🇸',
    'Spanish': '🇪🇸',
    'Hebrew': '🇮🇱',
    'Arabic': '🇸🇦',
    'Portuguese': '🇵🇹',
    'German': '🇩🇪',
  };
  PrinterInfo? printerInfo;
  String _updatedOnLabel = '—';

  @override
  void initState() {
    super.initState();
    _currentAppType = selectedAppType ?? AppType.Restaurant;
    _loadAppBuildInfo();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final code = Locales.currentLocale(context)?.languageCode ?? 'en';
      _selectedLang = switch (code) {
        'en' => "English",
        'es' => "Spanish",
        'he' => "Hebrew",
        'ar' => "Arabic",
        'pt' => "Portuguese",
        'de' => "German",
        _ => "English",
      };
      loadPrinterInfo();
    });
  }

  void loadPrinterInfo() async {
    printerInfo = await PrinterStore.load();
    setState(() {});
  }

  Future<void> _loadAppBuildInfo() async {
    final buildDate = await AppVersion.loadBuildDate();
    if (!mounted) return;
    setState(() {
      _updatedOnLabel = AppVersion.formatBuildDate(buildDate);
    });
  }

  Future<void> _applyAppTypeChange(AppType newType) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    final primary = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    strokeWidth: 3.5,
                    valueColor: AlwaysStoppedAnimation<Color>(primary),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Updating profile",
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF1A1D29),
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                "Please wait",
                style: TextStyle(
                  color: isDark ? const Color(0xFFADB5C2) : const Color(0xFF6B7280),
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );

    try {
      await AdministrationDefaults.createMissing(context, appType: newType);
      await AdministrationDefaults.applyOverrides(context, newType);
      categorizeAdministrations();
      selectedAppType = newType;
      await HiveService().updateAppType(newType.name);
      if (mounted) {
        showSuccess(
          '${Locales.string(context, 'business_profile_updated_to')} ${Locales.string(context, newType.name)}',
          context,
        );
      }
    } catch (e) {
      if (mounted) {
        showError('${Locales.string(context, 'failed_to_update_profile')}: $e', context);
      }
      rethrow;
    } finally {
      if (navigator.mounted) {
        navigator.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GlobalData>(
      builder: (context, globalData, _) {
        _theme = globalData;
        final theme = globalData.getTheme();
        final isDark = theme.brightness == Brightness.dark;
        final onSurface = theme.colorScheme.onSurface;
        final surfaceColor = theme.colorScheme.surface;
        final User signedUser = globalData.signedUser;
        if (!_adminEmployeeWarningShown &&
            (signedUser.posAdministrator == true) &&
            hasUnsetEmployeeId(signedUser)) {
          _adminEmployeeWarningShown = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            showAdminEmployeeNotSetDialog(context);
          });
        }
        final defaultTextStyle = (theme.textTheme.bodyMedium ?? const TextStyle())
            .copyWith(fontFamily: appFontFamily);

        return DefaultTextStyle(
          style: defaultTextStyle,
          child: Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A1E) : kWhiteColor,
        surfaceTintColor: kTransparentColor,
        elevation: 0,
        scrolledUnderElevation: 0.6,
        shadowColor: kBlackColor.withValues(alpha: 0.15),
        iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
        title: LocaleText("Settings",
            style: textMediumStyle.copyWith(color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w800,
                fontSize: 20)),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Change user',
            onPressed: () {
              Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (_) =>
                          const ChangeUserScreen(isLogging: false)));
            },
            icon: Icon(Icons.switch_account_rounded,
                color: kPrimaryColor, size: 24),
          ),
          const SizedBox(width: 4),
          Padding(
            padding: EdgeInsets.symmetric(vertical: kPaddingSmall, horizontal: 4),
            child: TextButton.icon(
              onPressed: () {
                Navigator.push(context,
                    CupertinoPageRoute(builder: (_) => const LogViewer()));
              },
              icon: const Icon(Icons.description_outlined, size: 18),
              label: LocaleText("Logs",
                  style: textNormalStyle.copyWith(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              style: TextButton.styleFrom(
                foregroundColor: kPrimaryColor,
                backgroundColor: kPrimaryColor.withValues(alpha: 0.10),
                padding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            // Guard against layout issues - only build if we have valid constraints
            if (c.maxWidth <= 0 || c.maxHeight <= 0) {
              return const SizedBox.shrink();
            }

            final maxW = c.maxWidth;
            // Responsive grid: 1 col on phones, 2 on tablets, 3 on desktop.
            final avail = maxW - 32;
            final cols = avail >= 1180 ? 3 : (avail >= 720 ? 2 : 1);
            final cardW = (avail - (cols - 1) * 16) / cols;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------------- PREMIUM HERO ----------------
                  _heroHeader(signedUser, isDark),
                  const SizedBox(height: 16),
                  _buildMasonry(cols, 16, [

                  // ---------------- LANGUAGE ----------------
                  _GlassCard(
                    width: cardW,
                    child: _Section(
                      icon: Icons.translate_rounded,
                      title: "Languages",
                      subtitle: "Localization",
                      child: Row(
                        children: [
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedLang,
                                isExpanded: true,
                                borderRadius: roundedRadiusBy15,
                                dropdownColor: surfaceColor,
                                icon: Icon(Icons.arrow_drop_down_rounded,
                                    color: kPrimaryColor),
                                items: _languages.map((value) {
                                  return DropdownMenuItem(
                                    value: value,
                                    child: Row(
                                      children: [
                                        Text(_flag[value] ?? '🌐',
                                            style: textLargeStyle.copyWith(
                                                color: onSurface, fontSize: 16)),
                                        const SizedBox(width: 8),
                                        Text(value,
                                            style: textMediumStyle.copyWith(
                                                color: onSurface,
                                                fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) async {
                                  if (value == null) return;
                                  final code = switch (value) {
                                    "English" => "en",
                                    "Spanish" => "es",
                                    "Hebrew" => "he",
                                    "Arabic" => "ar",
                                    "Portuguese" => "pt",
                                    "German" => "de",
                                    _ => "en",
                                  };

                                  // Find languageId from languages list
                                  final selectedLanguage = languages.firstWhere(
                                    (lang) => lang.languageCode == code,
                                    orElse: () => Language(
                                        languageId: null,
                                        languageName: null,
                                        languageCode: null),
                                  );

                                  if (selectedLanguage.languageId != null &&
                                      selectedLanguage.languageId!.isNotEmpty) {
                                    // NOTE:
                                    // Saving language preference to backend via UsersRepository.updateUser(...)
                                    // is intentionally disabled (commented) to avoid triggering user-update
                                    // during language changes.
                                    //
                                    // If you want to re-enable later, restore the previous updateUser flow here.

                                    // Update signedUser in memory only (no API call)
                                    signedUser.languageId =
                                        selectedLanguage.languageId;
                                    Provider.of<GlobalData>(context,
                                            listen: false)
                                        .setSignedUser(signedUser);

                                    // Persist the manual choice so it survives
                                    // restarts and is not overwritten by the
                                    // backend value on the next sign-in.
                                    await HiveService()
                                        .updateManualLanguageCode(code);

                                    // Change locale
                                    await Locales.change(context, code);
                                    if (mounted) {
                                      setState(() => _selectedLang = value);
                                    }
                                  } else {
                                    // If no languageId found, just change locale
                                    await HiveService()
                                        .updateManualLanguageCode(code);
                                    await Locales.change(context, code);
                                    setState(() => _selectedLang = value);
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ---------------- APPEARANCE ----------------
                  _GlassCard(
                    width: cardW,
                    child: _Section(
                      icon: Icons.palette_outlined,
                      title: "Appearance",
                      subtitle: "Display and theme",
                      child: Row(
                        children: [
                          Icon(
                              isDark
                                  ? Icons.dark_mode_rounded
                                  : Icons.light_mode_rounded,
                              color: kPrimaryColor,
                              size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                LocaleText("Night mode",
                                    style: textNormalStyle.copyWith(
                                        fontWeight: FontWeight.w700)),
                                Text(isDark ? "On" : "Off",
                                    style: textSmallStyle.copyWith(
                                        color: kGreyColor)),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value:
                                _theme.getTheme().brightness == Brightness.dark,
                            onChanged: (v) {
                              _theme.setThemeMode(v);
                              isDarkMode = _theme.getTheme().brightness ==
                                  Brightness.dark;
                              setState(() {});
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ---------------- TEXT SIZE (accessibility) ----------------
                  _GlassCard(
                    width: cardW,
                    child: _Section(
                      icon: Icons.format_size_rounded,
                      title: "Text size",
                      subtitle: "Bigger or smaller text for readability",
                      child: _TextScaleControl(
                        scale: globalData.textScale,
                        onDecrease: () => globalData.decreaseTextScale(),
                        onIncrease: () => globalData.increaseTextScale(),
                        onReset: () => globalData.resetTextScale(),
                      ),
                    ),
                  ),

                  // ---------------- BUSINESS TYPE ----------------
                  _GlassCard(
                    width: cardW,
                    child: _Section(
                      icon: Icons.storefront_outlined,
                      title: "business_type",
                      subtitle: "choose_the_app_profile",
                      child: DropdownButtonFormField<AppType>(
                        value: _currentAppType,
                        borderRadius: roundedRadiusBy15,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Theme.of(context)
                              .colorScheme
                              .surface
                              .withValues(alpha: .6),
                          border: OutlineInputBorder(
                              borderRadius: roundedRadiusBy15,
                              borderSide: BorderSide(
                                  color: kPrimaryColor.withValues(alpha: .25))),
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                        ),
                        icon: const Icon(Icons.keyboard_arrow_down),
                        items: AppType.values.map((e) {
                          return DropdownMenuItem(
                            value: e,
                            child: LocaleText(e.name,
                                style: textNormalStyle.copyWith(
                                    color: kTextColor)),
                          );
                        }).toList(),
                        onChanged: (v) async {
                          if (v == null || v == _currentAppType) return;
                          final previous = _currentAppType;

                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) {
                              final isDark = Theme.of(context).brightness == Brightness.dark;
                              final primary = Theme.of(context).colorScheme.primary;
                              final bg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
                              final textCol = isDark ? Colors.white : const Color(0xFF1A1D29);
                              final subtextCol = isDark ? const Color(0xFFADB5C2) : const Color(0xFF6B7280);

                              return Dialog(
                                backgroundColor: bg,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Container(
                                  width: 440,
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          color: primary.withValues(alpha: 0.10),
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.storefront_rounded,
                                          color: primary,
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      LocaleText(
                                        'change_profile',
                                        style: TextStyle(
                                          color: textCol,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 12),
                                      RichText(
                                        textAlign: TextAlign.center,
                                        text: TextSpan(
                                          style: TextStyle(
                                            color: subtextCol,
                                            fontSize: 14.5,
                                            height: 1.4,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: Locales.string(context, 'apply_recommended_settings_for'),
                                            ),
                                            const TextSpan(text: ' '),
                                            TextSpan(
                                              text: Locales.string(context, v.name),
                                              style: TextStyle(
                                                color: textCol,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const TextSpan(text: '?'),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () => Navigator.pop(ctx, false),
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: subtextCol,
                                                side: BorderSide(
                                                  color: isDark
                                                      ? const Color(0xFF3A3D45)
                                                      : const Color(0xFFE3E6EE),
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                padding: const EdgeInsets.symmetric(vertical: 14),
                                              ),
                                              child: LocaleText(
                                                'cancel',
                                                style: TextStyle(
                                                  color: textCol,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () => Navigator.pop(ctx, true),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: primary,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                padding: const EdgeInsets.symmetric(vertical: 14),
                                                elevation: 0,
                                              ),
                                              child: LocaleText(
                                                'apply',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );

                          if (confirmed != true) {
                            if (mounted) setState(() => _currentAppType = v);
                            if (mounted)
                              setState(() => selectedAppType = _currentAppType);
                            return;
                          }

                          try {
                            await _applyAppTypeChange(v);
                            if (!mounted) return;
                            setState(() => _currentAppType = v);
                          } catch (_) {
                            if (!mounted) return;
                            setState(() => _currentAppType = previous);
                          }
                        },
                      ),
                    ),
                  ),

                  // ---------------- ADMIN TOOLS ----------------
                  // if (signedUser.isAdministrator ?? false)
                  _GlassCard(
                    width: cardW,
                    child: _Section(
                      icon: Icons.admin_panel_settings_outlined,
                      title: "Admin tools",
                      subtitle: "Data and configuration",
                      child: Column(
                        children: [
                          _ActionTile(
                            icon: Icons.inventory_2_rounded,
                            value: selectedInventory?["name"] != null
                                ? "${Locales.string(context, "inventory")}: ${selectedInventory?["name"]}"
                                : Locales.string(context, "inventory"),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SelectInventory(
                                    isSelecting: true,
                                    onSelect: (inventory) {
                                      setState(() {
                                        selectedInventory = inventory;
                                      });
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                          _ActionTile(
                            icon: Icons.apartment_rounded,
                            value: signedBranch?["name"] != null
                                ? "${Locales.string(context, "branch")}: ${signedBranch?["name"]}"
                                : Locales.string(context, "branch"),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BranchesPage(
                                    isSelecting: true,
                                    onSelect: (branch) {
                                      signedBranch = branch;
                                      branchId = branch["branchId"];
                                      HiveService()
                                          .updateSignedBranchId(branchId);
                                      Provider.of<GlobalData>(context,
                                              listen: false)
                                          .setSignedBranch(branch);
                                      setState(() {});
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                          _ActionTile(
                            icon: Icons.tune_rounded,
                            value: Locales.string(context, "Modify Parameters"),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ModifyParameters())),
                          ),
                          _ActionTile(
                            icon: Icons.tune_rounded,
                            value: Locales.string(
                                context, "Payment process Settings"),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        PaymentGatewaySettingsPage())),
                          ),
                          _ActionTile(
                            icon: Icons.clear_all_rounded,
                            value: "Clear Cache",
                            onTap: () async {
                              final yes = await showCupertinoDialog<bool>(
                                context: context,
                                builder: (ctx) => CupertinoAlertDialog(
                                  title: LocaleText('Clear Cache',
                                      style: textLargeStyle.copyWith(color: CupertinoColors.label)),
                                  content: LocaleText(
                                      'Are you sure you want to delete all cache data',
                                      style: textNormalStyle),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: LocaleText('Yes',
                                          style: textNormalStyle),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: LocaleText('No',
                                          style: textNormalStyle),
                                    ),
                                  ],
                                ),
                              );
                              if (yes != true) return;
                              try {
                                await IsarDbService.clearAllCache();
                                if (!mounted) return;
                                showSuccess(
                                    "Cache cleared successfully", context);
                              } catch (e) {
                                if (!mounted) return;
                                showError(
                                    "Error clearing cache: $e", context);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ---------------- ABOUT / DIAGNOSTICS ----------------
                  _GlassCard(
                    width: cardW,
                    child: _Section(
                      icon: Icons.info_outline_rounded,
                      title: 'about',
                      subtitle: 'app_information',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _InfoRow(
                              icon: Icons.tag,
                              label: 'version',
                              value: AppVersion.fullVersion),
                          _InfoRow(
                              icon: Icons.update,
                              label: 'updated_on',
                              value: _updatedOnLabel),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _LabeledPill(label: "API"),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  baseUrl,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textNormalStyle.copyWith(
                                      fontFeatures: const [
                                        FontFeature.tabularFigures()
                                      ]),
                                ),
                              ),
                              IconButton(
                                tooltip: "Copy",
                                onPressed: () async {
                                  await Clipboard.setData(
                                      ClipboardData(text: baseUrl));
                                  if (!mounted) return;
                                  showSuccess(
                                      "API copied to clipboard", context);
                                },
                                icon: const Icon(Icons.copy_rounded),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  // ---------------- Printer ----------------
                  _GlassCard(
                    width: cardW,
                    tint: kGreyColor.withValues(alpha: 0.2),
                    child: _Section(
                      icon: Icons.print_outlined,
                      isNormalText: true,
                      title: "Printer Configuration",
                      subtitle: printerInfo?.name ?? "",
                      child: _DangerButton(
                        label: "Change Printer",
                        onTap: () async {
                          PrinterManager.showPrinterPicker(context);
                        },
                      ),
                    ),
                  ),
                  // ---------------- DANGER / API RESET ----------------
                  _GlassCard(
                    width: cardW,
                    tint: kRedColor,
                    child: _Section(
                      icon: Icons.dns_outlined,
                      accent: const Color(0xFFDC2626),
                      title: "Reconfigure API",
                      subtitle: "Reset API and choose integration",
                      child: _DangerButton(
                        color: const Color(0xFFDC2626),
                        label: "Back to API integration",
                        onTap: () async {
                          final yes = await showCupertinoDialog<bool>(
                            context: context,
                            builder: (ctx) => CupertinoAlertDialog(
                              title: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: LocaleText('exit',
                                    style: textLargeStyle.copyWith(
                                        color: CupertinoColors.label)),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: LocaleText('Yes',
                                      style: textNormalStyle),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: LocaleText('No',
                                      style: textNormalStyle),
                                ),
                              ],
                            ),
                          );
                          if (yes != true) return;
                          await HiveService().updateSignedBaseUrl("");
                          await HiveService().updateSignedBranchId("");
                          baseUrl = "";
                          await IsarDbService.clearAllCache();
                          if (!mounted) return;
                          Navigator.pushAndRemoveUntil(
                            context,
                            CupertinoPageRoute(
                                builder: (_) => const SplashScreen()),
                            (route) => false,
                          );
                        },
                      ),
                    ),
                  ),

                  ]),
                  const SizedBox(height: 24),
                  // ---------------- TYPOGRAPHY (bottom of page, full width) ----------------
                  _GlassCard(
                    width: avail,
                    child: _Section(
                      icon: Icons.text_fields_rounded,
                      title: "typography",
                      subtitle: "typography_subtitle",
                      child: LayoutBuilder(
                        builder: (context, layout) {
                          final textColor = Theme.of(context).colorScheme.onSurface;
                          final isDark = Theme.of(context).brightness == Brightness.dark;
                          const double cardMinWidth = 140;
                          const double cardHeight = 110;
                          const double spacing = 10;
                          final primary = Theme.of(context).colorScheme.primary;
                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: List.generate(_typographyFonts.length, (index) {
                              final entry = _typographyFonts[index];
                              final name = entry['name']!;
                              final isSelected = appFontFamily == name;
                              final borderColor = isSelected
                                  ? primary
                                  : (isDark
                                      ? kWhiteColor.withValues(alpha: 0.10)
                                      : kBlackColor.withValues(alpha: 0.08));
                              final bgColor = isSelected
                                  ? primary.withValues(alpha: isDark ? 0.18 : 0.10)
                                  : (isDark
                                      ? kWhiteColor.withValues(alpha: 0.03)
                                      : kBlackColor.withValues(alpha: 0.02));
                              return SizedBox(
                                width: cardMinWidth,
                                height: cardHeight,
                                child: Material(
                                  color: kTransparentColor,
                                  child: InkWell(
                                    onTap: () async {
                                      await Provider.of<GlobalData>(context, listen: false)
                                          .setAppFontFamily(name);
                                      if (mounted) setState(() {});
                                      if (mounted) {
                                        showSuccess(
                                          '${Locales.string(context, "font_updated_to")} $name',
                                          context,
                                          duration: const Duration(seconds: 2),
                                        );
                                      }
                                    },
                                    borderRadius: appButtonRadius,
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      decoration: BoxDecoration(
                                        borderRadius: appButtonRadius,
                                        border: Border.all(
                                          color: borderColor,
                                          width: isSelected ? 2 : 1,
                                        ),
                                        color: bgColor,
                                        boxShadow: isSelected
                                            ? [
                                                BoxShadow(
                                                  color: primary.withValues(alpha: 0.20),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 3),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Stack(
                                        children: [
                                          // ── Aa preview + font name ──
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 8),
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              crossAxisAlignment: CrossAxisAlignment.center,
                                              children: [
                                                // Big "Aa" in the font's own typeface
                                                Text(
                                                  'Aa',
                                                  style: _previewStyleForFont(name, textColor)
                                                      .copyWith(
                                                    fontSize: 34,
                                                    fontWeight: FontWeight.w700,
                                                    height: 1.0,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                                const SizedBox(height: 6),
                                                // Font name in its own typeface
                                                Text(
                                                  name,
                                                  style: _previewStyleForFont(
                                                          name,
                                                          isSelected
                                                              ? primary
                                                              : textColor.withValues(alpha: 0.55))
                                                      .copyWith(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    letterSpacing: 0.2,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          // ── Checkmark badge ──
                                          if (isSelected)
                                            Positioned(
                                              top: 6,
                                              right: 6,
                                              child: Container(
                                                width: 18,
                                                height: 18,
                                                decoration: BoxDecoration(
                                                  color: primary,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.check_rounded,
                                                  size: 12,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          );

                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
        );
      },
    );
  }
  /// Masonry layout: distributes [cards] across [cols] independent columns so
  /// there are no row-aligned vertical gaps (each card already carries its
  /// column width). Falls back to a single stacked column when cols == 1.
  Widget _buildMasonry(int cols, double spacing, List<Widget> cards) {
    if (cols <= 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) SizedBox(height: spacing),
            cards[i],
          ],
        ],
      );
    }
    final columns = List.generate(cols, (_) => <Widget>[]);
    for (var i = 0; i < cards.length; i++) {
      final column = columns[i % cols];
      if (column.isNotEmpty) column.add(SizedBox(height: spacing));
      column.add(cards[i]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var col = 0; col < cols; col++) ...[
          if (col > 0) SizedBox(width: spacing),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: columns[col],
          ),
        ],
      ],
    );
  }

  Widget _heroHeader(User signedUser, bool isDark) {
    final name =
        (signedUser.username ?? '').isEmpty ? '—' : signedUser.username!;
    final isAdmin = (signedUser.posAdministrator == true) ||
        (signedUser.isAdministrator ?? false);
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'U';
    final branch = (signedBranch?["name"] ?? "Not selected").toString();
    final inventory = (selectedInventory?["name"] ?? "Not selected").toString();

    final textColor = isDark ? kWhiteColor : kBlackColor;
    final subTextColor = isDark ? kWhiteColor.withValues(alpha: 0.7) : kBlackColor.withValues(alpha: 0.6);
    final chipColor = isDark ? kWhiteColor.withValues(alpha: 0.1) : kBlackColor.withValues(alpha: 0.06);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Theme.of(context).cardColor,
        border: Border.all(color: kBlackColor.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 62,
                height: 62,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: chipColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: kBlackColor.withValues(alpha: 0.08), width: 1.5),
                ),
                child: Text(initial,
                    style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 26)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('SIGNED IN AS',
                        style: TextStyle(
                            color: subTextColor,
                            fontSize: textSmallStyle.fontSize,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2)),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: Text(name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 22)),
                        ),
                        if (isAdmin) ...[
                          const SizedBox(width: 10),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: chipColor,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified_rounded,
                                    color: textColor, size: 13),
                                const SizedBox(width: 4),
                                Text('Admin',
                                    style: TextStyle(
                                        color: textColor,
                                        fontSize: textSmallStyle.fontSize,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _heroChip(Icons.store_mall_directory_outlined,
                  Locales.string(context, "branch"), branch, isDark),
              _heroChip(Icons.inventory_2_outlined,
                  Locales.string(context, "inventory"), inventory, isDark),
              _heroChip(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  "Theme",
                  isDark ? "Dark" : "Light", isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroChip(IconData icon, String label, String value, bool isDark) {
    final textColor = isDark ? kWhiteColor : kBlackColor;
    final subTextColor = isDark ? kWhiteColor.withValues(alpha: 0.7) : kBlackColor.withValues(alpha: 0.6);
    final chipColor = isDark ? kWhiteColor.withValues(alpha: 0.1) : kBlackColor.withValues(alpha: 0.06);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
      decoration: BoxDecoration(
        color: chipColor,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: kBlackColor.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 15),
          const SizedBox(width: 7),
          Text('$label  ',
              style: TextStyle(
                  color: subTextColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

/* ------------------------- UI helpers ------------------------- */

class _GlassCard extends StatelessWidget {
  const _GlassCard({
    required this.child,
    this.width,
    this.tint,
  });

  final Widget child;
  final double? width;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF1F1F24) : kWhiteColor;
    // `tint` now acts as a subtle semantic accent (danger, debug, neutral)
    // blended into a solid surface instead of a washed-out glass overlay.
    final surface = tint != null
        ? Color.alphaBlend(tint!.withValues(alpha: isDark ? 0.16 : 0.06), base)
        : base;
    final border = tint != null
        ? tint!.withValues(alpha: isDark ? 0.5 : 0.32)
        : (isDark ? kWhiteColor.withValues(alpha: 0.08) : Color(0xFFE4E7EE));
    return ConstrainedBox(
      constraints: BoxConstraints.tightFor(width: width),
      child: Container(
        padding: EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border),
          boxShadow: [
            BoxShadow(
              color: kBlackColor.withValues(alpha: isDark ? 0.28 : 0.05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(
      {required this.title,
      required this.subtitle,
      required this.child,
      this.isNormalText,
      this.icon,
      this.accent});

  final String title;
  final String subtitle;
  final Widget child;
  final bool? isNormalText;
  final IconData? icon;

  /// Accent color for the icon badge (defaults to neutral).
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final badge = accent ?? cs.onSurfaceVariant;
    final titleStyle = textMediumStyle.copyWith(
        fontSize: 17, fontWeight: FontWeight.w800, color: cs.onSurface);
    final subtitleStyle =
        textSmallStyle.copyWith(color: cs.onSurfaceVariant, fontSize: 12.5);

    final titleColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: titleStyle),
        const SizedBox(height: 3),
        isNormalText == true
            ? _ActionTile(
                icon: Icons.print,
                value: subtitle,
                onTap: () {},
              )
            : Text(subtitle, style: subtitleStyle),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon == null)
          titleColumn
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: badge.withValues(alpha: 0.12),
                ),
                child: Icon(icon, color: badge, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(child: titleColumn),
            ],
          ),
        const SizedBox(height: 14),
        child,
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile(
      {required this.icon, required this.value, required this.onTap});

  final IconData icon;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: kTransparentColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: cs.onSurfaceVariant.withValues(alpha: .12),
                ),
                child: Icon(icon, color: cs.onSurfaceVariant, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textNormalStyle.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface)),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded,
                  size: 20, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final labelStyle =
        textNormalStyle.copyWith(color: cs.onSurfaceVariant, fontSize: 14);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: cs.onSurfaceVariant),
          const SizedBox(width: 10),
          SizedBox(
              width: 104, child: LocaleText(label, style: labelStyle)),
          Expanded(
              child: Text(value,
                  style: textNormalStyle.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface),
                  overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}

class _LabeledPill extends StatelessWidget {
  const _LabeledPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
      decoration: BoxDecoration(
        color: cs.onSurfaceVariant.withValues(alpha: .12),
        borderRadius: roundedRadiusBy15,
      ),
      child: Text(label,
          style: textSmallStyle.copyWith(
              color: cs.onSurfaceVariant, fontWeight: FontWeight.w700)),
    );
  }
}

class _DangerButton extends StatelessWidget {
  const _DangerButton({required this.label, required this.onTap, this.color});

  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = color ?? cs.onSurface;
    final textColor = color == null ? Theme.of(context).scaffoldBackgroundColor : kWhiteColor;
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: Material(
        color: c,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Center(
            child: LocaleText(label,
                style: textNormalStyle.copyWith(
                    color: textColor, fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ),
      ),
    );
  }
}

/// Accessibility text-size control: − / current % / + with a live sample and a
/// reset. The percentage and sample themselves scale (they live under the
/// app-wide MediaQuery textScaler) so the user sees the effect immediately.
class _TextScaleControl extends StatelessWidget {
  const _TextScaleControl({
    required this.scale,
    required this.onDecrease,
    required this.onIncrease,
    required this.onReset,
  });

  final double scale;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pct = '${(scale * 100).round()}%';
    final atMin = scale <= kMinTextScale + 0.001;
    final atMax = scale >= kMaxTextScale - 0.001;
    final isDefault = (scale - kDefaultTextScale).abs() < 0.001;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _StepButton(
              icon: Icons.remove_rounded,
              enabled: !atMin,
              onTap: onDecrease,
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    pct,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Aa Bb Cc 123',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            _StepButton(
              icon: Icons.add_rounded,
              enabled: !atMax,
              onTap: onIncrease,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 150),
            opacity: isDefault ? 0 : 1,
            child: TextButton.icon(
              onPressed: isDefault ? null : onReset,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reset to 100%'),
              style: TextButton.styleFrom(foregroundColor: kPrimaryColor),
            ),
          ),
        ),
      ],
    );
  }
}

/// Square +/- key for [_TextScaleControl]; dims and disables at the scale bounds.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Material(
        color: kPrimaryColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(icon, color: kPrimaryColor, size: 26),
          ),
        ),
      ),
    );
  }
}
