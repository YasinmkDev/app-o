import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/widgets/custom_button.dart';

class WebBackendPage extends StatefulWidget {
  const WebBackendPage({Key? key}) : super(key: key);
  @override
  State<WebBackendPage> createState() => _WebBackendPageState();
}

class _WebBackendPageState extends State<WebBackendPage> {
  String adWebsite = "";
  InAppWebViewController? inAppWebViewController;

  /// test dashboard   // "https://demoboutique.cizaro.com/api/test_dashboard_url?id=2cfd4480-47b3-44d5-b080-8f53ac8a883a";
  bool isError = false;
  String errText = '';
  double progress = 0;
  bool isLoading = true;
  @override
  void initState() {
    super.initState();
    fetchDashboardUrl();
  }

  fetchDashboardUrl() async {
    var id = "2cfd4480-47b3-44d5-b080-8f53ac8a883a";
    var basic_url = "$webBackUrl/api/iframe_dashboard_url";
    adWebsite = "$basic_url";
    setState(() {
      isLoading = false;
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            isLoading
                ? Expanded(child: Center(child: CupertinoActivityIndicator()))
                : Expanded(
                    child: Stack(
                      children: [
                        InAppWebView(
                          initialUrlRequest: URLRequest(
                            url: WebUri((adWebsite)),
                          ),
                          initialSettings: InAppWebViewSettings(
                            javaScriptEnabled: true,
                          ),
                          // initialData: InAppWebViewInitialData(
                          //   data: adWebsite, // Ensure this is valid HTML
                          //   mimeType: "text/html",
                          //   encoding: "utf-8",
                          // ),
                          onWebViewCreated: (controller) {
                            setState(() {
                              inAppWebViewController = controller;
                            });
                          },
                          onConsoleMessage: (controller, consoleMessage) {
                            print("Console: ${consoleMessage.message}");
                          },
                          onLoadStart: (controller, url) {
                            // Loading state handled by onLoadStop
                          },
                          onLoadStop: (controller, url) {
                            if (url != null) {
                              setState(() {});
                            }
                          },
                        ),
                        Positioned(
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () async {
                                  if (inAppWebViewController != null) {
                                    if (await inAppWebViewController!
                                        .canGoBack()) {
                                      inAppWebViewController!.goBack();
                                    } else {
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text('No previous page'),
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                                icon: Icon(
                                  Icons.arrow_back_ios_new_outlined,
                                  size: 20,
                                ),
                              ),
                              IconButton(
                                onPressed: () async {
                                  if (inAppWebViewController != null) {
                                    if (await inAppWebViewController!
                                        .canGoForward()) {
                                      inAppWebViewController!.goForward();
                                    } else {
                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text('No forward page'),
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                                icon: Icon(
                                  Icons.arrow_forward_ios_outlined,
                                  size: 20,
                                ),
                              ),
                              IconButton(
                                onPressed: () async {
                                  inAppWebViewController?.reload();
                                },
                                icon: Icon(Icons.refresh_outlined, size: 24),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 5),
              height: 60,
              width: getWidth(context),
              child: Row(
                children: [
                  sizedBoxWidth(10),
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
            ),
          ],
        ),
      ),
    );
  }
}
