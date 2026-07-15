import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:hive_flutter/adapters.dart';
import '../constants.dart';
import '../constants/app_version.dart';
import '../global/global_functions.dart';
import '../services/hive_services.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  Map<String, String>? licenseInfo;
  bool isLoading = true;
  DateTime? buildDate;
  String appVersion = AppVersion.version;

  @override
  void initState() {
    super.initState();
    _loadLicenseInfo();
    _loadBuildDate();
  }

  Future<void> _loadBuildDate() async {
    try {
      buildDate = await AppVersion.loadBuildDate();
      if (mounted) {
        setState(() {});
      }
    } catch (_) {
      buildDate = DateTime.now();
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _loadLicenseInfo() async {
    try {
      final info = await HiveService().getLicenseInfo();
      setState(() {
        licenseInfo = info;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  String _formatDate(BuildContext context, String? dateStr) {
    if (dateStr == null || dateStr.isEmpty)
      return getLocaleString("N/A", context);
    try {
      // Format: YYYYMMDD -> DD-MM-YYYY
      if (dateStr.length == 8) {
        final year = dateStr.substring(0, 4);
        final month = dateStr.substring(4, 6);
        final day = dateStr.substring(6, 8);
        return "$day-$month-$year";
      }
      return dateStr;
    } catch (e) {
      return dateStr;
    }
  }

  String _getMonthName(int month) {
    const months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December"
    ];
    if (month >= 1 && month <= 12) {
      return months[month - 1];
    }
    return "Unknown";
  }

  String _getFormattedVersionWithMonth(
      BuildContext context, String? versionStr) {
    // Use build date if available, otherwise fallback to current date
    final date = buildDate ?? DateTime.now();
    final day = date.day;
    final monthName = _getMonthName(date.month);
    final year = date.year;

    // Use version from package_info_plus or license version
    final version = versionStr ?? AppVersion.version;

    return "$day $monthName $year.$version";
  }

  int? _parseTotalDays(String? daysStr) {
    if (daysStr == null || daysStr.isEmpty) return null;
    try {
      return int.parse(daysStr);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    print(licenseInfo);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: LocaleText(
          "About",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: kPrimaryColor,
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadLicenseInfo,
              color: kPrimaryColor,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Section
                    _buildHeaderSection(context, isDark, isMobile),
                    const SizedBox(height: 24),

                    // Reseller Info Card
                    if (licenseInfo?["ResellerCompanyName"] != null)
                    _buildInfoCard(
                      context: context,
                      title: "reseller_information",
                        isDark: isDark,
                        isMobile: isMobile,
                        children: [
                          _buildInfoRow(
                            context: context,
                          label: "reseller_name",
                            value: licenseInfo?["ResellerCompanyName"] ??
                                getLocaleString("N/A", context),
                            isDark: isDark,
                          ),
                          if (licenseInfo?["ResellerImageLength"] != null)
                            _buildInfoRow(
                              context: context,
                              label: "reseller_image_length",
                              value: licenseInfo?["ResellerImageLength"] ?? "0",
                              isDark: isDark,
                            ),
                        ],
                      ),

                    const SizedBox(height: 16),

                    // Version & Year Card
                    _buildInfoCard(
                      context: context,
                      title: "version_information",
                      isDark: isDark,
                      isMobile: isMobile,
                      children: [
                        _buildInfoRow(
                          context: context,
                          label: "version",
                          value: _getFormattedVersionWithMonth(
                              context, licenseInfo?["Version"]),
                          isDark: isDark,
                        ),
                        _buildInfoRow(
                          context: context,
                          label: "year",
                          value: licenseInfo?["Year"] ??
                              DateTime.now().year.toString(),
                          isDark: isDark,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Hardware & License Card
                    _buildInfoCard(
                      context: context,
                      title: "hardware_and_license",
                      isDark: isDark,
                      isMobile: isMobile,
                      children: [
                        _buildInfoRow(
                          context: context,
                          label: "hardware_name",
                          value: licenseInfo?["HardwareName"] ??
                              getLocaleString("N/A", context),
                          isDark: isDark,
                        ),
                        _buildInfoRow(
                          context: context,
                          label: "license_id",
                          value: licenseInfo?["LicenseKEY"] ??
                              getLocaleString("N/A", context),
                          isDark: isDark,
                          isMonospace: true,
                        ),
                        _buildInfoRow(
                          context: context,
                          label: "hardware_id",
                          value: licenseInfo?["HardwareKey"] ??
                              getLocaleString("N/A", context),
                          isDark: isDark,
                          isMonospace: true,
                        ),
                        _buildInfoRow(
                          context: context,
                          label: "license_type",
                          value: licenseInfo?["LicenseType"] ??
                              getLocaleString("N/A", context),
                          isDark: isDark,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Date Information Card
                    _buildInfoCard(
                      context: context,
                      title: "license_period",
                      isDark: isDark,
                      isMobile: isMobile,
                      children: [
                        _buildInfoRow(
                          context: context,
                          label: "starting_date",
                          value: _formatDate(
                              context, licenseInfo?["StartingDate"]),
                          isDark: isDark,
                        ),
                        _buildInfoRow(
                          context: context,
                          label: "ending_date",
                          value:
                              _formatDate(context, licenseInfo?["EndingDate"]),
                          isDark: isDark,
                        ),
                        _buildTotalDaysRow(
                          context: context,
                          days: _parseTotalDays(licenseInfo?["TotalDays"]),
                          isDark: isDark,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // App Version Footer
                    Center(
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  "${getLocaleString("App Version", context)}: ",
                              style: TextStyle(
                                fontFamily: appFontFamily,
                                color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                                fontSize: 12,
                              ),
                            ),
                            TextSpan(
                              text: AppVersion.fullVersion,
                              style: TextStyle(
                                fontFamily: appFontFamily,
                                color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, bool isDark, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 32,
        vertical: isMobile ? 16 : 20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            kPrimaryColor,
            kPrimaryColor.withValues(alpha: 0.8),
          ],
        ),
        borderRadius: appSurfaceRadius,
        boxShadow: [
          BoxShadow(
            color: kPrimaryColor.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kWhiteColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              "assets/images/app_icon0.png",
              width: isMobile ? 40 : 50,
              height: isMobile ? 40 : 50,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 12),
          LocaleText(
            "Select POS",
            style: const TextStyle(
              color: kWhiteColor,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required BuildContext context,
    required String title,
    required bool isDark,
    required bool isMobile,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : kWhiteColor,
        borderRadius: appSurfaceRadius,
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(kPaddingMedium),
            child: LocaleText(
              title,
              style: TextStyle(
                color: isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: EdgeInsets.all(kPaddingMedium),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required BuildContext context,
    required String label,
    required String value,
    required bool isDark,
    bool isMonospace = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                LocaleText(
                  label,
                  style: TextStyle(
                    color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  ":",
                  style: TextStyle(
                    color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                color: isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: isMonospace ? 'monospace' : null,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalDaysRow({
    required BuildContext context,
    required int? days,
    required bool isDark,
  }) {
    final daysStr = days?.toString() ?? getLocaleString("N/A", context);
    final isNegative = days != null && days < 0;
    final isLow = days != null && days <= 5 && days >= 0;

    Color textColor;
    if (isNegative) {
      textColor = kRedColor;
    } else if (isLow) {
      textColor = kOrangeColor;
    } else {
      textColor = isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87);
    }

    return Container(
      padding: EdgeInsets.all(12),
      margin: EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: (isNegative || isLow)
            ? (isNegative
                ? kRedColor.withValues(alpha: 0.1)
                : kOrangeColor.withValues(alpha: 0.1))
            : kTransparentColor,
        borderRadius: appSurfaceRadius,
        border: (isNegative || isLow)
            ? Border.all(
                color: textColor.withValues(alpha: 0.3),
                width: 1,
              )
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Row(
                  children: [
                    LocaleText(
                      "total_days",
                      style: TextStyle(
                        color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      ":",
                      style: TextStyle(
                        color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                if (isNegative || isLow) ...[
                  const SizedBox(width: 8),
                  Icon(
                    isNegative ? Icons.error : Icons.warning,
                    size: 18,
                    color: textColor,
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              daysStr,
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
