import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:resturantpos/pages/management/Product%20management/add_product.dart';

import '../constants.dart';
import '../global/global_functions.dart';
import '../models/item.dart';
import '../pages/catalogs/product_info.dart';

class ProductCard extends StatelessWidget {
  Map item;
  final bool isManagement;
  final VoidCallback? onTapOverride;
  ProductCard({
    Key? key,
    required this.item,
    required this.index,
    required this.isManagement,
    this.onTapOverride,
  }) : super(key: key);

  final String  index ;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (onTapOverride != null) {
          onTapOverride!();
          return;
        }
        if (isManagement) {
          Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => AddProduct(
                product: Product.fromJson(item),
              ),
            ),
          );
        } else {
          Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => selectedAppType == AppType.Jobber
                  ? ProductInfoScreen(item: item)
                  : ProductInfoScreen(item: item),
            ),
          );
        }

      },
      child: Card(
        color: Theme.of(context).brightness == Brightness.dark
            ? kGreyColor.withValues(alpha: 0.9)
            : kWhiteColor,
        shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
        child: Padding(
          padding: EdgeInsets.symmetric( vertical: kPaddingSmall),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 20,
              ),

              //icon + pickup
              Row(
                children: [
                  const SizedBox(
                    width: 8,
                  ),

                  (item["item_image"]!=null)?
                  ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                      child: Image.memory(base64Decode(item["item_image"]),fit: BoxFit.cover,width: 100,))
                      :
                  Center(child: SizedBox(width:100,child: Icon(Icons.error,color: kPrimaryColor,)),)
                  ,
                  sizedBoxWidth10,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item["name"] ?? "",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            color: Theme.of(context).brightness ==
                                    Brightness.dark
                                ? kWhiteColor
                                : kBlackColor,
                          ),
                        ),
                        sizedBox10,
                        Text(
                          "${getDisplayPriceForItem(Map<String, dynamic>.from(item)).toStringAsFixed(2)} USD",
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: kGreyColor,
                          ),
                        ),
                        sizedBox10,
                        if (item["barcode"] != null)
                          Text(
                            item["barcode"]!,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: kGreyColor.withValues(alpha: 0.6),
                            ),
                          ),
                        if (item["description"] != null)
                          Text(
                            item["description"]!,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: kGreyColor.withValues(alpha: 0.6),
                            ),
                          ),
                      ],
                    ),
                  ),

                ],
              ),
              //trip time and date
            ],
          ),
        ),
      ),
    );
  }
}
