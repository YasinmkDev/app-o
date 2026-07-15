import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';

class CustomDropdown extends StatelessWidget {
  const CustomDropdown({Key? key, required this.onChanged,required this.selectedItem, required this.items}) : super(key: key);

  final Function onChanged;
  final  selectedItem;
  final List items;
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 55,
      padding: EdgeInsets.only(left: 15,right: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Center(
        child: DropdownButtonFormField(

          onChanged: (value) {
            onChanged(value.toString());
          },
          initialValue: selectedItem,
          icon: const Icon(Icons.keyboard_arrow_down,size: 35,),

          items: items.map((e)=>DropdownMenuItem(
              value: e.administrationName,
              child:Text(e.administrationName))).toList(),

        ),
      ),
    );

  }
}
