import 'dart:ui';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../constants.dart';
import '../constants/app_version.dart';
import '../global/global_functions.dart';
import '../pages/splash_screen.dart';
import '../services/api_services.dart';
import '../services/hive_services.dart';
import '../widgets/custom_button.dart';
import '../widgets/reusable_input.dart';

class ChooseApiIntegrationPage extends StatefulWidget {
  const ChooseApiIntegrationPage({Key? key}) : super(key: key);

  @override
  State<ChooseApiIntegrationPage> createState() =>
      _ChooseApiIntegrationPageState();
}

enum Privacy { apiFromLicense, defaultApi, manualApi }

enum Demo {
  ApiDemo,
  Restaurant,
  Boutique,
  ShoeStore,
  RetailStore,
  Pharmacy,
  Wholesale
}

class _ChooseApiIntegrationPageState extends State<ChooseApiIntegrationPage> {
  final txtManualApi = TextEditingController();
  final txtLicense = TextEditingController(text: "api.cizaro.com");

  final HiveService _service = HiveService();

  Privacy selectedPrivacy = Privacy.apiFromLicense;
  Demo selectedApi = Demo.ApiDemo;

  final List<String> _schemes = const ["https://", "http://"];
  String _selectedScheme = "https://";
  String _apiFromLicense = "";

  // Demo endpoints
  final String apiDemo = "https://api-demo.cizaro.com";
  final String apiDemoRest = "https://api-demo-rest.cizaro.com";
  final String apiDemoBoutique = "https://api-demo-boutique.cizaro.com";
  final String apiDemoShoe = "https://api-demo-shoe.cizaro.com";
  final String apiDemoPharm = "https://api-demo-pharm.cizaro.com";
  final String apiDemoWholeSale = "https://api-demo-wholesale.cizaro.com";

  @override
  void initState() {
    super.initState();
    _loadLicenseApi();
  }

  Future<void> _loadLicenseApi() async {
    _apiFromLicense = await _service.getApiLicense();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isPhone = size.width < 600;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: kPrimaryGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                  kPaddingLarge, kPaddingLarge, kPaddingLarge, kPaddingSmall),
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isPhone ? kPaddingMedium : kPaddingLarge,
                        vertical: 28,
                      ),
                      decoration: BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: kBlackColor.withValues(alpha: 0.18),
                            blurRadius: 40,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (Navigator.canPop(context))
                            Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                icon: const Icon(Icons.arrow_back_ios_new,
                                    size: 18, color: kGreyColor),
                                onPressed: () => Navigator.maybePop(context),
                                tooltip: "Back",
                              ),
                            ),

                          // Header
                          Center(
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                gradient: kPrimaryGradient,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: kBlueColor.withValues(alpha: 0.35),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.hub_outlined,
                                  color: kWhiteColor, size: 34),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            Locales.string(
                                context, "Choose your API integration"),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: kBlackColor,
                              fontSize: isPhone ? 22 : 26,
                              fontWeight: FontWeight.w900,
                              fontFamily: appFontFamily,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Select how the app connects to your backend.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: kGreyColor,
                              fontSize: 14,
                              fontFamily: appFontFamily,
                            ),
                          ),
                          const SizedBox(height: 26),

                          // Mode selection
                          _ModeCard(
                            title: "API From License",
                            subtitle: _apiFromLicense.isEmpty
                                ? "License server"
                                : _apiFromLicense,
                            icon: Icons.verified_user_outlined,
                            selected:
                                selectedPrivacy == Privacy.apiFromLicense,
                            onTap: () => setState(() {
                              selectedPrivacy = Privacy.apiFromLicense;
                            }),
                            semanticLabel: "API From License option",
                          ),
                          const SizedBox(height: 10),
                          _ModeCard(
                            title: "Manual customize",
                            subtitle: Locales.string(
                                context, "Enter your own base URL"),
                            icon: Icons.edit_outlined,
                            selected: selectedPrivacy == Privacy.manualApi,
                            onTap: () => setState(() {
                              selectedPrivacy = Privacy.manualApi;
                            }),
                            semanticLabel: "Manual API configuration option",
                          ),
                          const SizedBox(height: 10),
                          _ModeCard(
                            title: "Demo",
                            subtitle: "Pick a demo environment",
                            icon: Icons.explore_outlined,
                            selected: selectedPrivacy == Privacy.defaultApi,
                            onTap: () => setState(() {
                              selectedPrivacy = Privacy.defaultApi;
                            }),
                            semanticLabel: "Demo API environment option",
                          ),

                          const SizedBox(height: 20),

                          // Panels (animate in/out)
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (child, animation) {
                              return FadeTransition(
                                opacity: animation,
                                child: SizeTransition(
                                  sizeFactor: animation,
                                  child: child,
                                ),
                              );
                            },
                            child: _buildModePanel(isPhone),
                          ),

                          const SizedBox(height: 24),

                          // Actions
                          CustomButton(
                            width: double.infinity,
                            onTap: _continue,
                            widget: LocaleText("Continue",
                                style: textNormalWhiteStyle),
                          ),
                          const SizedBox(height: 12),
                          CustomButton(
                            width: double.infinity,
                            style: CustomButtonStyle.neutral,
                            color: kWhiteColor,
                            borderColor: kBlueColor.withValues(alpha: 0.4),
                            onTap: _testCurrentSelection,
                            widget: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.wifi_tethering,
                                    size: 18, color: kBlueColor),
                                const SizedBox(width: 8),
                                LocaleText(
                                  "Test URL",
                                  style: textNormalStyle.copyWith(
                                    color: kBlueColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      "v${AppVersion.fullVersion}",
                      style: textNormalWhiteStyle.copyWith(
                        fontSize: 12,
                        color: kWhiteColor.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Mode content panels ----------------------------------------------------

  Widget _buildModePanel(bool isPhone) {
    switch (selectedPrivacy) {
      case Privacy.apiFromLicense:
        return _LicensePanel(
          url: _apiFromLicense,
          key: const ValueKey('license'),
        );
      case Privacy.manualApi:
        return _ManualPanel(
          key: const ValueKey('manual'),
          schemes: _schemes,
          selectedScheme: _selectedScheme,
          onSchemeChanged: (v) => setState(() => _selectedScheme = v),
          controller: txtManualApi,
          isPhone: isPhone,
        );
      case Privacy.defaultApi:
        return _DemoPanel(
          key: const ValueKey('demo'),
          selected: selectedApi,
          onSelected: (d) => setState(() => selectedApi = d),
        );
    }
  }

  // --- Actions ---------------------------------------------------------------

  Future<void> _continue() async {
    String selectedBase = "";

    try {
      if (selectedPrivacy == Privacy.manualApi) {
        final host = txtManualApi.text.trim();
        if (host.isEmpty) {
          showErrorSnackBar(context, "Please enter a URL!");
          return;
        }
        // build a clean base url
        final cleanHost =
            host.replaceAll(RegExp(r'^\s*https?://', caseSensitive: false), '');
        selectedBase = _selectedScheme + cleanHost;

        // Validate URL format
        if (!_isLikelyBaseUrl(selectedBase)) {
          showErrorSnackBar(context, "Please enter a valid URL format!");
          return;
        }
      } else if (selectedPrivacy == Privacy.apiFromLicense) {
        if (_apiFromLicense.isEmpty) {
          showError(
              "Can't set API from license. Please contact the administrator.",
              context);
          return;
        }
        selectedBase = _apiFromLicense;
      } else {
        // demo picker
        switch (selectedApi) {
          case Demo.ApiDemo:
            selectedBase = apiDemo;
            break;
          case Demo.Restaurant:
            selectedBase = apiDemoRest;
            break;
          case Demo.Boutique:
            selectedBase = apiDemoBoutique;
            break;
          case Demo.ShoeStore:
            selectedBase = apiDemoShoe;
            break;
          case Demo.RetailStore:
            // if you have a dedicated retail endpoint, put it here
            selectedBase = apiDemo; // fallback to main demo
            break;
          case Demo.Pharmacy:
            selectedBase = apiDemoPharm;
            break;
          case Demo.Wholesale:
            selectedBase = apiDemoWholeSale;
            break;
        }
      }

      baseUrl = selectedBase;
      await _service.updateSignedBaseUrl(baseUrl);

      // Update DioClient with the new baseUrl
      dio.updateBaseUrl(baseUrl);

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        CupertinoPageRoute(builder: (_) => const SplashScreen()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        showErrorSnackBar(context, "An error occurred: ${e.toString()}");
      }
    }
  }

  Future<void> _testCurrentSelection() async {
    String candidate = "";

    if (selectedPrivacy == Privacy.manualApi) {
      if (txtManualApi.text.trim().isEmpty) {
        showErrorSnackBar(context, "Enter a URL to test.");
        return;
      }
      final cleanHost = txtManualApi.text
          .trim()
          .replaceAll(RegExp(r'^\s*https?://', caseSensitive: false), '');
      candidate = _selectedScheme + cleanHost;
    } else if (selectedPrivacy == Privacy.apiFromLicense) {
      candidate = _apiFromLicense;
    } else {
      switch (selectedApi) {
        case Demo.ApiDemo:
          candidate = apiDemo;
          break;
        case Demo.Restaurant:
          candidate = apiDemoRest;
          break;
        case Demo.Boutique:
          candidate = apiDemoBoutique;
          break;
        case Demo.ShoeStore:
          candidate = apiDemoShoe;
          break;
        case Demo.RetailStore:
          candidate = apiDemo;
          break;
        case Demo.Pharmacy:
          candidate = apiDemoPharm;
          break;
        case Demo.Wholesale:
          candidate = apiDemoWholeSale;
          break;
      }
    }

    final ok = _isLikelyBaseUrl(candidate);
    if (!ok) {
      showError("Invalid URL format:\n$candidate", context);
      return;
    }

    // Perform actual network check dynamically
    showLoadingProgress(context);
    try {
      final dioTemp = Dio(BaseOptions(
        baseUrl: candidate,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        headers: const {
          'Content-Type': 'application/json; charset=UTF-8',
          'accept': 'application/json',
        },
      ));

      // Try hitting a known endpoint
      await dioTemp.get('/security/createtokenByKey/APIKey123');

      if (mounted) Navigator.pop(context); // Close loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Connection successful! API is online.\n$candidate",
                textAlign: TextAlign.center),
            backgroundColor: kGreenColor,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } on DioException catch (e) {
      if (mounted) Navigator.pop(context); // Close loading indicator

      // If server responds (even with error status codes), the host is alive
      if (e.response != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  "Server reachable (Status: ${e.response?.statusCode})\n$candidate",
                  textAlign: TextAlign.center),
              backgroundColor: kOrangeColor,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      } else {
        String errorMsg = e.message ?? "Connection timed out";
        if (e.type == DioExceptionType.connectionTimeout) {
          errorMsg =
              "Connection timed out. Check your server address and network connection.";
        } else if (e.type == DioExceptionType.connectionError) {
          errorMsg = "Host unreachable. Verify if the server is up and running.";
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Connection Failed: $errorMsg",
                  textAlign: TextAlign.center),
              backgroundColor: kRedColor,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // Close loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Unexpected Error: ${e.toString()}",
                textAlign: TextAlign.center),
            backgroundColor: kRedColor,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  bool _isLikelyBaseUrl(String s) {
    final uri = Uri.tryParse(s.trim());
    if (uri == null) return false;
    final schemeOk = uri.scheme == 'http' || uri.scheme == 'https';
    return schemeOk && uri.host.isNotEmpty;
  }
}

// === UI Pieces ===============================================================

/// Selectable integration-mode row. Light card with a leading icon badge and a
/// trailing check, matching the onboarding (license) screen aesthetic.
class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.semanticLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    const accent = kBlueColor;
    final radius = BorderRadius.circular(14);

    return Semantics(
      label: semanticLabel ?? title,
      selected: selected,
      button: true,
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: selected
                  ? accent.withValues(alpha: 0.07)
                  : kBackgroundColor,
              borderRadius: radius,
              border: Border.all(
                color: selected ? accent : kLabelColor,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: selected
                        ? accent.withValues(alpha: 0.14)
                        : kGreyColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon,
                      color: selected ? accent : kGreyColor, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: kBlackColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          fontFamily: appFontFamily,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: kGreyColor,
                            fontSize: 13,
                            fontFamily: appFontFamily,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Icon(
                  selected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: selected ? accent : kGreyColor.withValues(alpha: 0.5),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LicensePanel extends StatelessWidget {
  const _LicensePanel({super.key, required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    final hasUrl = url.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kBlueColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBlueColor.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            hasUrl ? Icons.dns_outlined : Icons.info_outline,
            color: kBlueColor,
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "API from license",
                  style: TextStyle(
                    color: kGreyColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFamily: appFontFamily,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasUrl ? url : "No API found on this license yet",
                  style: TextStyle(
                    color: hasUrl ? kBlackColor : kGreyColor,
                    fontSize: 15,
                    fontWeight: hasUrl ? FontWeight.w600 : FontWeight.w400,
                    fontFamily: appFontFamily,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ManualPanel extends StatelessWidget {
  const _ManualPanel({
    super.key,
    required this.schemes,
    required this.selectedScheme,
    required this.onSchemeChanged,
    required this.controller,
    required this.isPhone,
  });

  final List<String> schemes;
  final String selectedScheme;
  final ValueChanged<String> onSchemeChanged;
  final TextEditingController controller;
  final bool isPhone;

  Widget _schemeSelector({required bool expanded}) {
    return Container(
      width: expanded ? double.infinity : 130,
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: kBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kLabelColor),
      ),
      child: Center(
        child: DropdownButton<String>(
          isExpanded: expanded,
          value: selectedScheme,
          underline: const SizedBox(),
          dropdownColor: kWhiteColor,
          iconEnabledColor: kGreyColor,
          style: TextStyle(
            color: kBlackColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: appFontFamily,
          ),
          items: schemes
              .map((s) => DropdownMenuItem(
                    value: s,
                    child: Text(s),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) onSchemeChanged(v);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final input = ReusableInput(
      borderRadius: 12,
      textColor: kBlackColor,
      labelColor: kGreyColor,
      labelText: "your api example",
      controller: controller,
    );

    return isPhone
        ? Column(
            children: [
              _schemeSelector(expanded: true),
              const SizedBox(height: 12),
              input,
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _schemeSelector(expanded: false),
              const SizedBox(width: 12),
              Expanded(child: input),
            ],
          );
  }
}

class _DemoPanel extends StatelessWidget {
  const _DemoPanel({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Demo selected;
  final ValueChanged<Demo> onSelected;

  @override
  Widget build(BuildContext context) {
    const accent = kBlueColor;
    final options = Demo.values;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.map((d) {
        final isSel = d == selected;
        return InkWell(
          onTap: () => onSelected(d),
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSel
                  ? accent.withValues(alpha: 0.10)
                  : kBackgroundColor,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isSel ? accent : kLabelColor,
                width: isSel ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSel
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: isSel ? accent : kGreyColor,
                ),
                const SizedBox(width: 8),
                Text(
                  d.name,
                  style: TextStyle(
                    color: isSel ? accent : kBlackColor,
                    fontSize: 14,
                    fontWeight: isSel ? FontWeight.w600 : FontWeight.w500,
                    fontFamily: appFontFamily,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// --- Shared UI: Glass helper (kept for compatibility) ------------------------

class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child, this.padding});
  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding ?? EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: kWhiteColor.withValues(alpha: .06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kWhiteColor.withValues(alpha: .14)),
            boxShadow: [
              BoxShadow(
                color: kBlackColor.withValues(alpha: .10),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
