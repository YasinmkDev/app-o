import 'dart:convert';
import 'package:resturantpos/constants.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/global/global_functions.dart';

import '../../../constants.dart';
import '../../../models/order_line.dart';
import '../../../widgets/order_item_Card.dart';

class EventWidget extends StatefulWidget {
  final WindowController controller;

  const EventWidget({Key? key, required this.controller}) : super(key: key);

  @override
  State<EventWidget> createState() => _EventWidgetState();
}

class _EventWidgetState extends State<EventWidget> {
  String? orderNo;
  Map<String, List> splitLists = {"Guest-1": []};
  final orderLinesScrollController = ScrollController();
  int selectedGuestIndex = 0;
  Map? posSecondScreenImage;
  Map? secondScreenDigitalSignageWebsite;
  InAppWebViewController? inAppWebViewController;

  Map? defaultCompany;
  bool _isWebViewLoading = false;

  Widget _buildImageFromBase64(String? base64String,
      {double? width, double? height, BoxFit? fit}) {
    if (base64String == null || base64String.isEmpty) {
      return Container();
    }
    try {
      return Image.memory(
        base64Decode(base64String),
        fit: fit ?? BoxFit.contain,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: width,
            height: height,
            color: kGreyColor.withValues(alpha: 0.3),
            child: const Icon(Icons.error_outline, color: kGreyColor),
          );
        },
      );
    } catch (e) {
      return Container(
        width: width,
        height: height,
        color: kGreyColor.withValues(alpha: 0.3),
        child: const Icon(Icons.error_outline, color: kGreyColor),
      );
    }
  }

  Widget _buildCompanyLogoCard() {
    final logo = defaultCompany?["logo"];
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: fullRoundedRadius),
      child: SizedBox(
        width: 220,
        height: 220,
        child: logo != null
            ? Padding(
                padding: EdgeInsets.all(12),
                child: _buildImageFromBase64(
                  logo,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    DesktopMultiWindow.setMethodHandler((call, fromWindowId) async {
      if (call.method == 'broadcast') {
        final data = Map<String, dynamic>.from(call.arguments);
        final orderNo = data['orderNo'];
        final rawOrderLines = Map<String, dynamic>.from(data['orderLines']);
        Map<String, List<OrderLine>> splitLists = {
          for (var entry in rawOrderLines.entries)
            entry.key: (entry.value as List)
                .map((e) => OrderLine.fromMap(Map<String, dynamic>.from(e)))
                .toList()
        };
        setState(() {
          this.orderNo = orderNo;
          this.splitLists = splitLists;
          this.secondScreenDigitalSignageWebsite = data["secondScreenUrl"];
          this.posSecondScreenImage = data["secondScreenImage"];
          this.defaultCompany = data["company"];
        });
      }
      return null;
    });
  }

  @override
  void dispose() {
    orderLinesScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasAnyOrderLines =
        splitLists.values.any((lines) => lines.isNotEmpty);

    return Container(
      width: getWidth(context),
      height: getHeight(context),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(
            padding: paddingBy10,
            height: 50,
            child: Row(
              children: [
                LocaleText(
                  "Order No",
                  style: textNormalBlackStyle,
                ),
                Text(
                  ":",
                  style: textNormalBlackStyle,
                ),
                Text(
                  orderNo ?? "—",
                  style: textNormalBlackStyle,
                )
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: paddingBy5,
                              decoration: BoxDecoration(
                                color: kPrimaryColor,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: LocaleText(
                                      "product",
                                      style: textNormalWhiteStyle.copyWith(
                                          fontSize: 12),
                                    ),
                                  ),
                                  Expanded(
                                    child: LocaleText("Quantity",
                                        style: textNormalWhiteStyle.copyWith(
                                            fontSize: 12)),
                                  ),
                                  Expanded(
                                    child: LocaleText("Price",
                                        style: textNormalWhiteStyle.copyWith(
                                            fontSize: 12)),
                                  ),
                                  Expanded(
                                    child: LocaleText("Total",
                                        style: textNormalWhiteStyle.copyWith(
                                            fontSize: 12)),
                                  )
                                ],
                              ),
                            ),
                          )
                        ],
                      ),
                      Expanded(
                        child: hasAnyOrderLines
                            ? Scrollbar(
                                controller: orderLinesScrollController,
                                thumbVisibility: true,
                                interactive: true,
                                trackVisibility: true,
                                thickness: 15,
                                radius: Radius.circular(10),
                                child: ListView.builder(
                                    controller: orderLinesScrollController,
                                    itemCount: splitLists.length,
                                    itemBuilder: (context, index) {
                                      String newGuestKey =
                                          splitLists.keys.elementAt(index);

                                      /// drag and drop orderLines
                                      /// Single Group
                                      return DragTarget<Map<String, dynamic>>(
                                          key: UniqueKey(),
                                          onWillAcceptWithDetails: (data) {
                                            return true;
                                          },
                                          onLeave: (data) {},
                                          onAcceptWithDetails: (data) {
                                            //Swap
                                          },
                                          builder: (BuildContext context,
                                              List<Map<dynamic, dynamic>?>
                                                  candidateData,
                                              List<dynamic> rejectedData) {
                                            return Column(
                                              key: UniqueKey(),
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Column(
                                                    children:
                                                        (splitLists[newGuestKey] ??
                                                                [])
                                                            .map((orderLine) {
                                                  ///Single Item
                                                  return Draggable<
                                                      Map<String, dynamic>>(
                                                    data: {
                                                      "orderLine": orderLine,
                                                      "fromGuest": newGuestKey
                                                    },
                                                    onDragEnd: (details) {},
                                                    onDragStarted: () {
                                                      selectedGuestIndex = index;
                                                      setState(() {});
                                                    },
                                                    feedback: Material(
                                                        child: SizedBox(
                                                      height: 50,
                                                      width: 250,
                                                      child: OrderLineCard(
                                                        orderLine: orderLine,
                                                      ),
                                                    )),
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        // selectedOrderLine =
                                                        //     orderLine;
                                                        // selectedOrderLineIndex =
                                                        //     index;
                                                        // setState(() {});
                                                        // txtKeyboardInput.text = "";
                                                      },
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment.start,
                                                        children: [
                                                          OrderLineCard(
                                                              orderLine: orderLine),
                                                          orderLine.matrix != null
                                                              ? Container(
                                                                  color: Colors
                                                                      .grey[200],
                                                                  padding:
                                                                      paddingBy10,
                                                                  child: Row(
                                                                    children: [
                                                                      Text(
                                                                        orderLine.matrix[
                                                                                "matrix_atributes_name"] ??
                                                                            "",
                                                                        style: TextStyle(
                                                                            fontSize: textSmallStyle.fontSize,
                                                                            color:
                                                                                kPrimaryColor),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                )
                                                              : Column(
                                                                  children: orderLine
                                                                          .modifiers
                                                                          .isNotEmpty
                                                                      ? orderLine
                                                                          .modifiers
                                                                          .map<Widget>(
                                                                              (e) {
                                                                          return e !=
                                                                                  null
                                                                              ? Container(
                                                                                  color:
                                                                                      kGreyColor.withValues(alpha: 0.2),
                                                                                  padding:
                                                                                      paddingBy10,
                                                                                  child:
                                                                                      Row(
                                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                    children: [
                                                                                      Text(
                                                                                        e["name"] ?? e["product_name"],
                                                                                        style: TextStyle(fontSize: textSmallStyle.fontSize, color: kPrimaryColor),
                                                                                      ),
                                                                                    ],
                                                                                  ),
                                                                                )
                                                                              : Container();
                                                                        }).toList()
                                                                      : [])
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                }).toList()),
                                              ],
                                            );
                                          });
                                    }),
                              )
                            : Center(
                                child: _buildCompanyLogoCard(),
                              ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: this.secondScreenDigitalSignageWebsite != null &&
                          (this.secondScreenDigitalSignageWebsite?[
                                      "administrationValue"] !=
                                  null ||
                              this
                                  .secondScreenDigitalSignageWebsite?[
                                      "administrationValue"]
                                  .isNotEmpty)
                      ? Column(
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  InAppWebView(
                                    initialUrlRequest: URLRequest(
                                      url: WebUri(
                                          this.secondScreenDigitalSignageWebsite?[
                                                  "administrationValue"] ??
                                              ""),
                                    ),
                                    onWebViewCreated: (controller) {
                                      setState(() {
                                        inAppWebViewController = controller;
                                      });
                                    },
                                    onLoadStart: (controller, url) {
                                      if (mounted) {
                                        setState(() {
                                          _isWebViewLoading = true;
                                        });
                                      }
                                    },
                                    onLoadStop: (controller, url) {
                                      if (mounted) {
                                        setState(() {
                                          _isWebViewLoading = false;
                                        });
                                      }
                                    },
                                  ),
                                  if (_isWebViewLoading)
                                    const Positioned.fill(
                                      child: Center(
                                        child: CupertinoActivityIndicator(
                                          color: kWhiteColor,
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    child: Row(
                                      children: [
                                        IconButton(
                                          onPressed: () async {
                                            if (inAppWebViewController !=
                                                null) {
                                              if (await inAppWebViewController!
                                                  .canGoBack()) {
                                                inAppWebViewController!
                                                    .goBack();
                                              } else {
                                                if (mounted) {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                        content: Text(
                                                            'No previous page')),
                                                  );
                                                }
                                              }
                                            }
                                          },
                                          icon: const Icon(
                                              Icons.arrow_back_ios_new_outlined,
                                              size: 20),
                                        ),
                                        IconButton(
                                          onPressed: () async {
                                            if (inAppWebViewController !=
                                                null) {
                                              if (await inAppWebViewController!
                                                  .canGoForward()) {
                                                inAppWebViewController!
                                                    .goForward();
                                              } else {
                                                if (mounted) {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                        content: Text(
                                                            'No forward page')),
                                                  );
                                                }
                                              }
                                            }
                                          },
                                          icon: const Icon(
                                              Icons.arrow_forward_ios_outlined,
                                              size: 20),
                                        ),
                                        IconButton(
                                          onPressed: () async {
                                            inAppWebViewController?.reload();
                                          },
                                          icon: const Icon(
                                              Icons.refresh_outlined,
                                              size: 24),
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ],
                        )
                      : posSecondScreenImage != null &&
                              posSecondScreenImage?["administrationValue"] !=
                                  null &&
                              (posSecondScreenImage?["administrationValue"]
                                          as String?)
                                      ?.isNotEmpty ==
                                  true
                          ? Column(
                              children: [
                                Expanded(
                                  child: _buildImageFromBase64(
                                    posSecondScreenImage?[
                                        "administrationValue"],
                                    fit: BoxFit.fill,
                                    width: double.infinity,
                                    height: 200,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ClipRRect(
                                  borderRadius: fullRoundedRadius,
                                  child: defaultCompany != null &&
                                          defaultCompany?["logo"] != null
                                      ? _buildImageFromBase64(
                                          defaultCompany?["logo"],
                                          height: 200,
                                          width: 200,
                                        )
                                      : Container(),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  defaultCompany != null
                                      ? defaultCompany!["companyName"] ?? "..."
                                      : "",
                                  style: textMediumStyle.copyWith(
                                    color: kTextColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
