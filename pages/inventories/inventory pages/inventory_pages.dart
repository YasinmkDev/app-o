import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import '../../../global/global_data.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../widgets/item_card.dart';
import '../../catalogs/products.dart';
import 'inventory counting/inventory_countings.dart';
import 'inventory management/inventory_management.dart';
import 'inventory movement/inventory_movements.dart';
import 'package:resturantpos/constants.dart';

class InventoryPages extends StatefulWidget {
  const InventoryPages({Key? key, this.payload}) : super(key: key);

  final String? payload;
  @override
  State<InventoryPages> createState() => _InventoryPagesState();
}

class _InventoryPagesState extends State<InventoryPages> {
  @override
  Widget build(BuildContext context) {
    var user = Provider.of<GlobalData>(context).signedUser;
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: kTransparentColor,
        statusBarIconBrightness: Brightness.light));
    return Scaffold(
        appBar: AppBar(
          title: LocaleText("In Counting"),
          centerTitle: true,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(top: 20),
            child: Wrap(
              direction: Axis.horizontal,
              children:  [
                ItemCard(
                  imgPath: "assets/images/products.png",
                  text: "products",
                  callBack: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                Products()));
                  },
                ),
                if (user.isAdministrator!)
                  ItemCard(
                  imgPath: "assets/images/adjustment.png",
                  text: "Inventory Changes",
                  callBack: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                InventoryManagementPage()
                        ));
                  },
                ) else SizedBox.shrink(),
                ItemCard(
                  imgPath: "assets/images/counting.png",
                  text: "inventory_counting",
                  callBack: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                InventoryCountings()));
                  },
                ),
                if (getLocalAdministrationByName(requestInventoryMovementKey)?[
                        "administrationValue"] ==
                    "true")
                  ItemCard(
                    imgPath: "assets/images/inventory_movement.png",
                    text: "inventory_movement",
                    callBack: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const InventoryMovementsPage(),
                        ),
                      );
                    },
                  ),
                // ItemCard(
                //   imgPath: "assets/images/return.png",
                //   text: "Return To Seller",
                //   callBack: () {
                //     Navigator.push(
                //         context,
                //         MaterialPageRoute(
                //             builder: (_) => InventoryReturningsPage()));
                //   },
                // ),
                // ItemCard(
                //   imgPath: "assets/images/reception.png",
                //   text: "Inventory Receptions",
                //   callBack: () {
                //     Navigator.push(
                //         context,
                //         MaterialPageRoute(
                //             builder: (_) => InventoryReceptionsPage()));
                //   },
                // )
              ],
            ),
          ),
        )
    );
  }
}
