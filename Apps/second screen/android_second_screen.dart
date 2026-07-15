// import 'dart:convert';
import 'package:resturantpos/constants.dart';
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_inappwebview/flutter_inappwebview.dart';
// import 'package:flutter_locales/flutter_locales.dart';
// import 'package:flutter_presentation_display/flutter_presentation_display.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../constants.dart';
// import '../../global/global_functions.dart';
// import '../../models/order_line.dart';
// import '../../widgets/order_item_Card.dart';
//
//
// /// On the secondary screen:
// @pragma('vm:entry-point')
// void secondaryDisplayEntryPoint() {
//   runApp(
//     ScreenUtilInit(
//         designSize: const Size(360, 690),
//         minTextAdapt: true,
//         splitScreenMode: true,
//       builder: (context,child) {
//         return LocaleBuilder(
//           builder: (locale) {
//             return MaterialApp(
//               debugShowCheckedModeBanner: false,
//               localizationsDelegates: Locales.delegates,
//               supportedLocales: Locales.supportedLocales,
//               locale: locale,
//               initialRoute: '/client_screen',
//               onGenerateRoute: _routeBuilder,
//             );
//           }
//         );
//       }
//     ),
//   );
// }
//
// Route<dynamic> _routeBuilder(RouteSettings settings) {
//   if (settings.name == '/client_screen') {
//     return MaterialPageRoute(builder: (_) =>
//     const AndroidSecondScreen(data: {},));
//   }
//   return MaterialPageRoute(builder: (_) => const SizedBox());
// }
//
// class AndroidSecondScreen extends StatefulWidget {
//   final Map<String, dynamic> data;
//
//   const AndroidSecondScreen({super.key, required this.data});
//
//   @override
//   State<AndroidSecondScreen> createState() => _AndroidSecondScreenState();
// }
//
// class _AndroidSecondScreenState extends State<AndroidSecondScreen> {
//     String? orderNo;
//     Map<String, List> splitLists = {"Guest-1": []};
//     final orderLinesScrollController = ScrollController();
//     int selectedGuestIndex = 0;
//     Map? posSecondScreenImage;
//     Map? secondScreenDigitalSignageWebsite;
//     late InAppWebViewController inAppWebViewController;
//
//     Map? defaultCompany ;
//
//     @override
//     void initState() {
//       super.initState();
//       FlutterPresentationDisplay()
//           .listenDataFromPresentationDisplay((message) {
//         final data =jsonDecode(message);
//         final orderNo = data['orderNo'];
//         final rawOrderLines = Map<String, dynamic>.from(data['orderLines']);
//         Map<String, List<OrderLine>> splitLists = {
//           for (var entry in rawOrderLines.entries)
//             entry.key: (entry.value as List)
//                 .map((e) => OrderLine.fromMap(Map<String, dynamic>.from(e)))
//                 .toList()
//         };
//         setState(() {
//           this.orderNo = orderNo;
//           this.splitLists = splitLists;
//           this.secondScreenDigitalSignageWebsite = data["secondScreenUrl"];
//           this.posSecondScreenImage = data["secondScreenImage"];
//           this.defaultCompany = data["company"];
//         });
//       });
//   }
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Client Display")),
//       body:  Container(
//         width: getWidth(context),
//         height: getHeight(context),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//           children: [
//             Container(
//               padding: paddingBy10,
//               height: 50,
//               child: Row(
//                 children: [
//                   LocaleText(
//                     "Order No",
//                     style: textNormalBlackStyle,
//                   ),
//                   Text(
//                     ":",
//                     style: textNormalBlackStyle,
//                   ),
//                   Text(
//                     orderNo.toString(),
//                     style: textNormalBlackStyle,
//                   )
//                 ],
//               ),
//             ),
//             Expanded(
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       children: [
//                         Row(
//                           children: [
//                             Expanded(
//                               child: Container(
//                                 padding: paddingBy5,
//                                 decoration: BoxDecoration(
//                                   color: kPrimaryColor,
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     Expanded(
//                                       flex: 2,
//                                       child: LocaleText(
//                                         "product",
//                                         style: textNormalWhiteStyle.copyWith(
//                                             fontSize: 12),
//                                       ),
//                                     ),
//                                     Expanded(
//                                       child: LocaleText("Quantity",
//                                           style: textNormalWhiteStyle.copyWith(
//                                               fontSize: 12)),
//                                     ),
//                                     Expanded(
//                                       child: LocaleText("Price",
//                                           style: textNormalWhiteStyle.copyWith(
//                                               fontSize: 12)),
//                                     ),
//                                     Expanded(
//                                       child: LocaleText("Total",
//                                           style: textNormalWhiteStyle.copyWith(
//                                               fontSize: 12)),
//                                     )
//                                   ],
//                                 ),
//                               ),
//                             )
//                           ],
//                         ),
//                         Expanded(
//                           child: Scrollbar(
//                             controller: orderLinesScrollController,
//                             thumbVisibility: true,
//                             interactive: true,
//                             trackVisibility: true,
//                             thickness: 15,
//                             radius: Radius.circular(10),
//                             child: ListView.builder(
//                                 controller: orderLinesScrollController,
//                                 itemCount: splitLists.length,
//                                 itemBuilder: (context, index) {
//                                   String newGuestKey =
//                                   splitLists.keys.elementAt(index);
//
//                                   /// drag and drop orderLines
//                                   /// Single Group
//                                   return DragTarget<Map<String, dynamic>>(
//                                       key: UniqueKey(),
//                                       onWillAcceptWithDetails: (data) {
//                                         print('dragging started');
//                                         return true;
//                                       },
//                                       onLeave: (data) {},
//                                       onAcceptWithDetails: (data) {
//                                         //Swap
//                                       },
//                                       builder: (BuildContext context,
//                                           List<Map<dynamic, dynamic>?>
//                                           candidateData,
//                                           List<dynamic> rejectedData) {
//                                         return Column(
//                                           key: UniqueKey(),
//                                           crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                           children: [
//                                             Column(
//                                                 children: splitLists[newGuestKey]!
//                                                     .map((orderLine) {
//                                                   ///Single Item
//                                                   return Draggable<
//                                                       Map<String, dynamic>>(
//                                                     data: {
//                                                       "orderLine": orderLine,
//                                                       "fromGuest": newGuestKey
//                                                     },
//                                                     onDragEnd: (details) {},
//                                                     onDragStarted: () {
//                                                       selectedGuestIndex = index;
//                                                       setState(() {});
//                                                     },
//                                                     feedback: Material(
//                                                         child: SizedBox(
//                                                           height: 50,
//                                                           width: 250,
//                                                           child: OrderLineCard(
//                                                             orderLine: orderLine,
//                                                           ),
//                                                         )),
//                                                     child: GestureDetector(
//                                                       onTap: () {
//                                                         // selectedOrderLine =
//                                                         //     orderLine;
//                                                         // selectedOrderLineIndex =
//                                                         //     index;
//                                                         // setState(() {});
//                                                         // txtKeyboardInput.text = "";
//                                                       },
//                                                       child: Column(
//                                                         crossAxisAlignment:
//                                                         CrossAxisAlignment.start,
//                                                         children: [
//                                                           OrderLineCard(
//                                                               orderLine: orderLine),
//                                                           orderLine.matrix != null
//                                                               ? Container(
//                                                             color: Colors
//                                                                 .grey[200],
//                                                             padding:
//                                                             paddingBy10,
//                                                             child: Row(
//                                                               children: [
//                                                                 Text(
//                                                                   orderLine.matrix[
//                                                                   "matrix_atributes_name"] ??
//                                                                       "",
//                                                                   style: const TextStyle(
//                                                                       fontSize:
//                                                                       10,
//                                                                       color:
//                                                                       kPrimaryColor),
//                                                                 ),
//                                                               ],
//                                                             ),
//                                                           )
//                                                               : Column(
//                                                               children: orderLine
//                                                                   .modifiers
//                                                                   .isNotEmpty
//                                                                   ? orderLine
//                                                                   .modifiers
//                                                                   .map<Widget>(
//                                                                       (e) {
//                                                                     return e !=
//                                                                         null
//                                                                         ? Container(
//                                                                       color:
//                                                                       kGreyColor.withValues(alpha: 0.2),
//                                                                       padding:
//                                                                       paddingBy10,
//                                                                       child:
//                                                                       Row(
//                                                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                                         children: [
//                                                                           Text(
//                                                                             e["name"] ?? e["product_name"],
//                                                                             style: TextStyle(fontSize: textSmallStyle.fontSize, color: kPrimaryColor),
//                                                                           ),
//                                                                         ],
//                                                                       ),
//                                                                     )
//                                                                         : Container();
//                                                                   }).toList()
//                                                                   : [])
//                                                         ],
//                                                       ),
//                                                     ),
//                                                   );
//                                                 }).toList()),
//                                           ],
//                                         );
//                                       });
//                                 }),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Expanded(
//                     child: this.secondScreenDigitalSignageWebsite != null &&
//                         (this.secondScreenDigitalSignageWebsite?["administrationValue"] !=
//                             null ||
//                             this.secondScreenDigitalSignageWebsite?["administrationValue"]
//                                 .isNotEmpty)
//                         ? Column(
//                       children: [
//                         Expanded(
//                           child: Stack(
//                             children: [
//                               InAppWebView(
//                                 initialUrlRequest: URLRequest(
//                                   url: WebUri(
//                                       this.secondScreenDigitalSignageWebsite?[
//                                       "administrationValue"] ??
//                                           ""),
//                                 ),
//                                 onWebViewCreated: (controller) {
//                                   setState(() {
//                                     inAppWebViewController = controller;
//                                   });
//                                 },
//                                 onLoadStart: (controller, url) =>
//                                 const CupertinoActivityIndicator(
//                                     color: kWhiteColor),
//                                 onLoadStop: (controller, url) {
//                                   if (url != null) {
//                                     setState(() {});
//                                   }
//                                 },
//                               ),
//                               Positioned(
//                                 child: Row(
//                                   children: [
//                                     IconButton(
//                                       onPressed: () async {
//                                         if (await inAppWebViewController
//                                             .canGoBack()) {
//                                           inAppWebViewController.goBack();
//                                         } else {
//                                           ScaffoldMessenger.of(context)
//                                               .showSnackBar(
//                                             const SnackBar(
//                                                 content: Text(
//                                                     'No previous page')),
//                                           );
//                                         }
//                                       },
//                                       icon: const Icon(
//                                           Icons.arrow_back_ios_new_outlined,
//                                           size: 20),
//                                     ),
//                                     IconButton(
//                                       onPressed: () async {
//                                         if (await inAppWebViewController
//                                             .canGoForward()) {
//                                           inAppWebViewController
//                                               .goForward();
//                                         } else {
//                                           ScaffoldMessenger.of(context)
//                                               .showSnackBar(
//                                             const SnackBar(
//                                                 content: Text(
//                                                     'No forward page')),
//                                           );
//                                         }
//                                       },
//                                       icon: const Icon(
//                                           Icons.arrow_forward_ios_outlined,
//                                           size: 20),
//                                     ),
//                                     IconButton(
//                                       onPressed: () async {
//                                         inAppWebViewController.reload();
//                                       },
//                                       icon: const Icon(
//                                           Icons.refresh_outlined,
//                                           size: 24),
//                                     ),
//                                   ],
//                                 ),
//                               )
//                             ],
//                           ),
//                         ),
//                       ],
//                     )
//                         : posSecondScreenImage != null &&
//                         posSecondScreenImage?["administrationValue"].isNotEmpty
//                         ? Column(
//                       children: [
//                         Expanded(
//                           child: Image.memory(
//                             base64Decode(posSecondScreenImage?["administrationValue"]),
//                             fit: BoxFit.fill,
//                             width: double.infinity,
//                             height: 200,
//                           ),
//                         ),
//                       ],
//                     )
//                         : Column(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         ClipRRect(
//                           borderRadius: fullRoundedRadius,
//                           child: defaultCompany != null &&
//                               defaultCompany?["logo"] != null
//                               ? Image.memory(
//                             base64Decode(defaultCompany!["logo"]),
//                             height: 200,
//                             width: 200,
//                           )
//                               : Container(),
//                         ),
//                         SizedBox(width: 20),
//                         Text(
//                           defaultCompany != null
//                               ? defaultCompany!["companyName"] ?? "..."
//                               : "",
//                           style: textMediumStyle.copyWith(
//                             color: kTextColor,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
