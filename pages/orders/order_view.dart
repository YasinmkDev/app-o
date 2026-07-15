// import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
// import 'package:flutter/material.dart';
//
// import '../../constants.dart';
// import '../../global/global_functions.dart';
// import '../../models/branch.dart';
// import '../../models/order.dart';
// import '../../models/order_line.dart';
//
// class OrderView extends StatefulWidget {
//  final Order order;
//   OrderView({required this.order});
//
//   @override
//   State<OrderView> createState() => _OrderViewState();
// }
//
// class _OrderViewState extends State<OrderView> {
//   late TextEditingController discountCont;
//   late TextEditingController remarksCont;
//   late Branch branchSender;
//   late Branch branchReceiver;
//   late List<OrderItem> orderItems = [];
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     discountCont = TextEditingController(text: widget.order.discount.toString());
//     remarksCont = TextEditingController(text: widget.order.isOpen);
//   }
//   @override
//   Widget build(BuildContext context) {
//     return  Scaffold(
//       appBar: AppBar(
//         leading: Padding(
//           padding: EdgeInsets.only(left: 10),
//           child: IconButton(onPressed: (){
//             Navigator.pop(context);
//           }, icon: Icon(CupertinoIcons.back,size: 28,)),
//         ),
//         centerTitle: true,
//         elevation: 0,
//         backgroundColor: kTextWhiteColor,
//         title: Text('تحویل',style: textLargeStyle.copyWith(color: kTextColor,fontSize: 24),textAlign: TextAlign.center,),
//         actions: [
//           Center(
//             child: Row(
//               children: [
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 7.5,vertical: 7.5),
//                   decoration: BoxDecoration(
//                     borderRadius: appSurfaceRadius,
//                   ),
//                   child:  Text(('Confirmed' "Pending").toUpperCase(),style: TextStyle(fontWeight: FontWeight.bold,fontSize: 12),),
//                 ),
//                 SizedBox(width: 10,)
//               ],
//             ),
//           )],
//       ),
//       body: Column(
//         children: [
//           Container(
//             padding: EdgeInsets.all(kPaddingSmall),
//             decoration: BoxDecoration(
//                 color: kTextWhiteColor,
//                 borderRadius: appSurfaceRadius,
//                 boxShadow: const [BoxShadow(color: kGreyColor,blurRadius: 1)]
//             ),
//           ),
//           Expanded(
//               child: ListView(
//                 padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
//                 children: [
//                   ...orderItems.map((i) => getItemCard(i)),
//                   getOrderDetails(orderItems),
//                 ],
//               )          ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         heroTag: '2',
//         onPressed: () async {
//         },
//         child: Icon(CupertinoIcons.printer_fill,color: kTextWhiteColor,size: 28,),
//       ),
//       floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
//     );
//   }
//   getItemCard(OrderItem item){
//     var height = MediaQuery.of(context).size.height;
//     return Container(
//       margin: EdgeInsets.symmetric(horizontal: 5,vertical: 5),
//       padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
//       decoration: BoxDecoration(
//           color: kTextWhiteColor,
//           borderRadius: appSurfaceRadius,
//           boxShadow: const [BoxShadow(color: kGreyColor,blurRadius: 3)]
//       ),
//       height: height * 0.1,
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               Spacer(),
//               Text('مجموعه: ${doFormat(item.price! * item.quantity!)} SAR',style: TextStyle(color: kGreenColor,fontSize: 14,fontWeight: FontWeight.bold),textDirection: TextDirection.rtl,textAlign: TextAlign.right,),
//             ],
//           ),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               Text('${item.name}',style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold,color: Theme.of(context).primaryColor),textDirection: TextDirection.rtl,textAlign: TextAlign.right),
//               Text('${doFormat(item.quantity!.toDouble())}' + ' * ' '${doFormat(item.price!)} SAR',style: TextStyle(fontSize: 14),textDirection: TextDirection.rtl,textAlign: TextAlign.right,),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//   getOrderDetails(List<OrderItem> orderItems){
//     double total = 0;
//     orderItems.forEach((oi) {
//       total += oi.quantity! * oi.price!;
//     });
//     return Container(
//       margin: EdgeInsets.symmetric(horizontal: 5,vertical: 5),
//       padding: EdgeInsets.all(kPaddingSmall),
//       decoration: BoxDecoration(
//           color: kTextWhiteColor,
//           borderRadius: appSurfaceRadius,
//           boxShadow: const [BoxShadow(color: kGreyColor,blurRadius: 1)]
//       ),
//       child: Column(
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 textDirection: TextDirection.rtl,
//                 children: [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Text('مجموعه:  ' + '${doFormat(total)} SAR',style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),textDirection: TextDirection.rtl,),
//                       Text('عدد الاصناف: ' + '${orderItems.length}',style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),textDirection: TextDirection.rtl,),
//                     ],
//                   ),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: const [
//                           Icon(CupertinoIcons.calendar_circle),
//                           SizedBox(width: 5,),
//                           Text('تاریخ',style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold)),
//                         ],
//                       ),
//                       Text(widget.order.orderDate??"")
//                     ],
//                   )
//                 ],
//               ),
//               SizedBox(height: 10,),
//               Row(
//                 children: [
//                   Text('${doFormat(total * (double.parse(widget.order.discount!) / 100))} SAR',style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),textDirection: TextDirection.rtl,),
//                   SizedBox(width: 10,),
//                   Expanded(
//                     child: Directionality(
//                       textDirection: TextDirection.rtl,
//                       child: TextFormField(
//                           controller: discountCont,
//                           textAlignVertical: TextAlignVertical.center,
//                           maxLines: null,
//                           keyboardType: TextInputType.datetime,
//                           enabled: false,
//                           decoration: InputDecoration(
//                             suffixText: '%',
//                             alignLabelWithHint: true,
//                             labelText: 'تخفیض',
//                             labelStyle: TextStyle(color: kTextColor,fontSize: 14),
//                             contentPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
//                             border: outlineInputBorder,
//                             disabledBorder: outlineInputBorder,
//                           )
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 10,),
//               Text('المجموع الاجمالی:  ' + '${doFormat(total * (1 - double.parse(widget.order.discount! )/ 100))} SAR',style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold),textDirection: TextDirection.rtl,),
//             ],
//           ),
//           SizedBox(height: 10,),
//           Directionality(
//             textDirection: TextDirection.rtl,
//             child: TextFormField(
//                 textAlignVertical: TextAlignVertical.center,
//                 maxLines: null,
//                 controller: remarksCont,
//                 enabled: false,
//                 decoration: InputDecoration(
//                     alignLabelWithHint: true,
//                     labelText: 'ملاحظات',
//                     labelStyle: TextStyle(color: kTextColor,fontSize: 18),
//                     contentPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
//                     disabledBorder: outlineInputBorder
//                 )
//             ),
//           ),
//           SizedBox(height: 10,),
//         ],
//       ),
//     );
//   }
// }
