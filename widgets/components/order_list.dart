// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:resturantpos/constants.dart';
// import 'package:resturantpos/models/order_line.dart';
//
// import '../../global/pos_order_state.dart';
//
// class OrderList extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: roundedRadiusBy15,
//         border:Border.all(width: 1,color: kGreyColor.withValues(alpha: 0.5)),
//       ),
//       child: ListView.builder(
//       padding: EdgeInsets.zero,
//       itemCount: context.read<SplitOrderState>().splitOrdersLines.length,
//       itemBuilder: (context, index) {
//         final order = context.read<SplitOrderState>().splitOrdersLines[index];
//         return context.read<SplitOrderState>().splitOrdersLines.length>1? Draggable<OrderLine>(
//           data: order,
//           feedback: SizedBox(
//             width: 200,
//             height: 50,
//             child: Material(
//               child: ListTile(
//                 title: Text(order.name??""),
//                 trailing: Text('\$${order.price}'),
//               ),
//             ),
//           ),
//           child: Material(
//             child: ListTile(
//               title: Text(order.name??""),
//               trailing: Text('\$${order.price}'),
//             ),
//           ),
//         ):
//         Material(
//           child: ListTile(
//             title: Text(order.name??""),
//             trailing: Text('\$${order.price}'),
//           ),
//         );
//       },
//     )
//
//     );
//   }
// }
