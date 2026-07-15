import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/widgets/custom_button.dart';
import '../../../services/api_services.dart';
import '../../../services/hive_services.dart';
import '../../../widgets/single_button_alert_cupertino_ok_dialog.dart';

class DashboardDetailsPage extends StatefulWidget {
  const DashboardDetailsPage({Key? key, required this.dashboard})
      : super(key: key);
  final Map dashboard;
  @override
  State<DashboardDetailsPage> createState() => _DashboardDetailsPageState();
}

class _DashboardDetailsPageState extends State<DashboardDetailsPage> {
  String adWebsite = "";
  InAppWebViewController? inAppWebViewController;
  bool isLoading = true;
  bool hasError = false;
  String? errorMessage;
  double loadingProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _initializeAndLoad();
  }

  Future<void> _initializeAndLoad() async {
    await fetchDashboardUrl();
    // Give WebView time to establish connection
    if (adWebsite.isNotEmpty && mounted) {
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  Future<void> fetchDashboardUrl() async {
    try {
      // Ensure webBackUrl is initialized
      if (webBackUrl.isEmpty) {
        webBackUrl = await HiveService().getWebBackUrl();
      }

      // Try different possible ID field names
      final String id = widget.dashboard["id"] ??
          widget.dashboard["dashboardLayoutId"] ??
          widget.dashboard["dashboard_id"] ??
          widget.dashboard["dashboardId"] ??
          "";

      if (id.isEmpty) {
        print("Dashboard object keys: ${widget.dashboard.keys}");
        throw Exception(
            "Dashboard ID is missing. Available keys: ${widget.dashboard.keys}");
      }

      if (webBackUrl.isEmpty) {
        throw Exception("Web backend URL is not configured");
      }

      final String basicUrl = "$webBackUrl/api/iframe_dashboard_url";
      final String dashboardToken = await getReportAndDashBoardToken();
      adWebsite = "$basicUrl?id=$id&token=$dashboardToken";

      print("Dashboard URL: $adWebsite");

      if (mounted) {
        setState(() {
          isLoading = false;
          hasError = false;
        });
      }
    } catch (e) {
      print("Error loading dashboard: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
          hasError = true;
          errorMessage = e.toString().replaceAll("Exception: ", "");
          adWebsite = ""; // Clear URL to prevent WebView from trying to load
        });
      }
    }
  }

  @override
  void dispose() {
    inAppWebViewController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _buildWebViewContent(),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildWebViewContent() {
    if (isLoading) {
      return const Center(child: CupertinoActivityIndicator());
    }

    if (hasError || adWebsite.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(kPaddingMedium),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: kRedColor),
              const SizedBox(height: 16),
              Text(
                'Failed to load dashboard',
                style: textNormalWhiteStyle.copyWith(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  errorMessage!,
                  style: textNormalWhiteStyle.copyWith(
                    fontSize: 12,
                    color: kGreyColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () async {
                  setState(() {
                    isLoading = true;
                    hasError = false;
                    errorMessage = null;
                    loadingProgress = 0.0;
                  });
                  // Add a small delay to ensure state is updated
                  await Future.delayed(const Duration(milliseconds: 100));
                  await fetchDashboardUrl();
                  // If URL was successfully fetched, reload the WebView
                  if (adWebsite.isNotEmpty && inAppWebViewController != null) {
                    await inAppWebViewController!.loadUrl(
                      urlRequest: URLRequest(url: WebUri(adWebsite)),
                    );
                  }
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: kWhiteColor,
                  padding:
                      EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        if (isLoading && loadingProgress < 1.0)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
              value: loadingProgress,
              backgroundColor: kGreyColor.withValues(alpha: 0.3),
              valueColor: AlwaysStoppedAnimation<Color>(kPrimaryColor),
            ),
          ),
        InAppWebView(
          initialUrlRequest: URLRequest(
            url: WebUri(adWebsite),
            headers: {
              'Connection': 'keep-alive',
            },
          ),
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            useHybridComposition: true,
            useShouldOverrideUrlLoading: true,
            mediaPlaybackRequiresUserGesture: false,
            allowsInlineMediaPlayback: true,
            iframeAllow: "camera; microphone",
            iframeAllowFullscreen: true,
            transparentBackground: true,
            cacheEnabled: true,
            clearCache: false,
            // Network and storage settings
            supportMultipleWindows: false,
            domStorageEnabled: true,
            databaseEnabled: true,
            // Additional settings for better connection handling
            verticalScrollBarEnabled: true,
            horizontalScrollBarEnabled: true,
            disableVerticalScroll: false,
            disableHorizontalScroll: false,
          ),
          onWebViewCreated: (controller) {
            inAppWebViewController = controller;
            // Set a manual timeout check after WebView is created
            Future.delayed(const Duration(seconds: 30), () {
              if (mounted && isLoading && loadingProgress < 0.1) {
                print("Manual timeout check: Still loading after 30 seconds");
                // Don't fail immediately, just log - let the WebView handle it
              }
            });
          },
          onLoadStart: (controller, url) {
            print("Loading started: $url");
            if (mounted) {
              setState(() {
                isLoading = true;
                hasError = false;
                errorMessage = null;
                loadingProgress = 0.0;
              });
            }
          },
          onLoadStop: (controller, url) async {
            print("Loading stopped: $url");
            if (mounted) {
              setState(() {
                isLoading = false;
                hasError = false;
                loadingProgress = 1.0;
              });
            }
          },
          onProgressChanged: (controller, progress) {
            if (mounted) {
              setState(() {
                loadingProgress = progress / 100;
              });
            }
          },
          onReceivedError: (controller, request, error) {
            print("WebView Error: ${error.description} (Type: ${error.type})");
            // Don't treat connection timeouts as fatal errors immediately
            // Allow retry with longer timeout
            String errorMsg = error.description.isNotEmpty
                ? error.description
                : "Failed to load dashboard";

            // Check if it's a network/connection error
            if (error.description.toLowerCase().contains('connection') ||
                error.description.toLowerCase().contains('timeout') ||
                error.description.toLowerCase().contains('network')) {
              errorMsg =
                  "Connection issue detected. Please check your internet connection and try again.";
            }

            if (mounted) {
              setState(() {
                hasError = true;
                errorMessage = errorMsg;
                isLoading = false;
              });
            }
          },
          onReceivedHttpError: (controller, request, response) {
            print(
                "HTTP Error: ${response.statusCode} - ${response.reasonPhrase}");
            if (mounted) {
              setState(() {
                hasError = true;
                errorMessage =
                    "HTTP ${response.statusCode}: ${response.reasonPhrase}";
                isLoading = false;
              });
            }
          },
        ),
        Positioned(
          top: 8,
          left: 8,
          child: Container(
            decoration: BoxDecoration(
              color: kBlackColor.withValues(alpha: 0.5),
              borderRadius: appSurfaceRadius,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () async {
                    if (inAppWebViewController != null &&
                        await inAppWebViewController!.canGoBack()) {
                      inAppWebViewController!.goBack();
                    }
                  },
                  icon: const Icon(
                    Icons.arrow_back_ios_new_outlined,
                    size: 18,
                    color: kWhiteColor,
                  ),
                  padding: EdgeInsets.all(kPaddingSmall),
                  constraints: const BoxConstraints(),
                ),
                IconButton(
                  onPressed: () async {
                    if (inAppWebViewController != null &&
                        await inAppWebViewController!.canGoForward()) {
                      inAppWebViewController!.goForward();
                    }
                  },
                  icon: const Icon(
                    Icons.arrow_forward_ios_outlined,
                    size: 18,
                    color: kWhiteColor,
                  ),
                  padding: EdgeInsets.all(kPaddingSmall),
                  constraints: const BoxConstraints(),
                ),
                IconButton(
                  onPressed: () {
                    inAppWebViewController?.reload();
                  },
                  icon: const Icon(
                    Icons.refresh_outlined,
                    size: 20,
                    color: kWhiteColor,
                  ),
                  padding: EdgeInsets.all(kPaddingSmall),
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
      decoration: BoxDecoration(
        color: kPrimaryColor,
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: CustomButton(
              onTap: () {
                showCupertinoDialog(
                  context: context,
                  builder: (_) => SingleButtonAlertCupertinoOkDialog(
                    alertText: "",
                    contentText: widget.dashboard["description"] ?? "",
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                );
              },
              widget: Center(
                child: Text(
                  "Description",
                  style: textNormalWhiteStyle.copyWith(fontSize: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: CustomButton(
              onTap: () {
                Navigator.pop(context);
              },
              color: kOrangeColor,
              widget: Center(
                child: Text(
                  "Back",
                  style: textNormalWhiteStyle.copyWith(fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
