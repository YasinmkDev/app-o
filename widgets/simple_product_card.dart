import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../constants.dart';
import '../pages/catalogs/product_info.dart';

class SimpleProductCard extends StatelessWidget {
  final Map item;

   SimpleProductCard({Key? key, required this.item, required this.index}) : super(key: key);

  final String  index ;

  var imageData = [];

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {

          Navigator.push(context, CupertinoPageRoute(
              builder: (_) =>
                selectedAppType == AppType.Jobber?   ProductInfoScreen(item: item, ):
                ProductInfoScreen(item: item, )
          ));
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: kPaddingMedium,
            vertical: kPaddingMedium,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  item["name"] ?? "",
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
