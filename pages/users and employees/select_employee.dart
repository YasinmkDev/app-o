import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';

class SelectEmployee extends StatefulWidget {
  final Function onSelect;
  const SelectEmployee({
    Key? key,
    required this.onSelect,
  }) : super(key: key);

  @override
  State<SelectEmployee> createState() => _SelectEmployeeState();
}

class _SelectEmployeeState extends State<SelectEmployee> {
  int offset = 0;
  List posUsers = [];
  List posUsersMaster = [];
  final scrollController = ScrollController();
  final txtSearch = TextEditingController();
  // bool isLoadingMore = false;
  // bool isLoading = true;
  // var imageData;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    manageEmployees();
    // scrollController.addListener(scrollListener);
  }

  String signedBranch = "";
  void manageEmployees() {
    posUsers.clear();
    for (final user in users) {
      final branchesCsv = user["branches"]?.toString();
      if (branchesCsv != null && branchesCsv.split(",").contains(branchId)) {
        final emp = employees.firstWhereOrNull(
          (e) => e["employeeId"] == user["employeeId"],
        );
        final u = Map<String, dynamic>.from(user);
        u["employee_obj"] = emp; // 👈 safe map
        posUsers.add(u);
      }
    }
    posUsersMaster = List.from(posUsers);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Column(
      children: [
        Container(
          padding:
              EdgeInsets.only(right: 20, left: 20, bottom: 10, top: 20),
          height: 150,
          decoration: BoxDecoration(
              color: kPrimaryColor,
              borderRadius: BorderRadius.vertical(bottom: appSurfaceRadius.topLeft)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoNavigationBarBackButton(
                    color: kTextColor,
                  ),
                  LocaleText(
                    "Select Employee",
                    style: textLargeStyle.copyWith(
                        color: kTextColor, fontSize: 22),
                  ),
                  Text(
                    "",
                    style: textLargeStyle.copyWith(
                        color: kTextColor, fontSize: 22),
                  ),
                ],
              ),
              sizedBox20,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  sizedBoxWidth10,
                  Expanded(
                      child: CupertinoTextField(
                    onChanged: (String v) {
                      final query = v.trim().toLowerCase();
                      if (query.isEmpty) {
                        setState(() {
                          posUsers = List.from(posUsersMaster);
                        });
                        return;
                      }
                      final filteredItems = posUsersMaster.where((item) {
                        final uname =
                            item["username"]?.toString().toLowerCase() ?? "";
                        final fname =
                            item["firstName"]?.toString().toLowerCase() ?? "";
                        final lname =
                            item["lastName"]?.toString().toLowerCase() ?? "";
                        return uname.contains(query) ||
                            fname.contains(query) ||
                            lname.contains(query);
                      }).toList();
                      setState(() {
                        posUsers = filteredItems;
                      });
                    },
                    padding: paddingBy10,
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                      child: Icon(
                        Icons.search,
                        color: kGreyColor,
                      ),
                    ),
                    decoration: BoxDecoration(
                        borderRadius: roundedRadiusBy30, color: kWhiteColor),
                    placeholderStyle:
                        const TextStyle(fontSize: 14, color: kGreyColor),
                    placeholder: Locales.string(context, 'Name'),
                    controller: txtSearch,
                  )),
                  sizedBoxWidth10,
                ],
              ),
              sizedBox10,
            ],
          ),
        ),
        sizedBox10,
        Expanded(
          child: SizedBox(
              width: getWidth(context),
              child: posUsers.isNotEmpty
                  ? GridView.builder(
                      padding: EdgeInsets.zero,
                      controller: scrollController,
                      shrinkWrap: true,
                      itemCount: posUsers.length,
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 300,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.82,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final emp = posUsers[index]["employee_obj"] as Map?;
                        final photoB64 = emp?["photo"] as String?;
                        return GestureDetector(
                          onTap: () {
                            widget.onSelect((posUsers[index]));
                            Navigator.pop(context);
                          },
                          child: Card(
                            color: Theme.of(context).cardColor,
                            elevation: 10,
                            margin: EdgeInsets.all(5),
                            shape: RoundedRectangleBorder(
                              borderRadius: roundedRadiusBy10,
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: photoB64 != null
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.vertical(
                                                  top: appSurfaceRadius.topLeft),
                                          child: Image.memory(
                                            base64Decode(photoB64),
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : Center(
                                          child: SizedBox(
                                            width: 90,
                                            child: Image.asset(
                                              "assets/images/manager.png",
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                ),
                                Divider(
                                  height: 1,
                                  color: Theme.of(context)
                                      .dividerColor
                                      .withValues(alpha: 0.3),
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: roundedRadiusBy15,
                                        ),
                                        padding: EdgeInsets.symmetric(
                                            vertical: kPaddingSmall),
                                        child: Text(
                                          posUsers[index]["firstName"] ??
                                              posUsers[index]["username"],
                                          textAlign: TextAlign.center,
                                          style: textSmallStyle.copyWith(
                                              color: kTextColor,
                                              fontSize: 14,
                                              overflow: TextOverflow.ellipsis),
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : Center(
                      child: Text(
                      "No employee",
                      style: textMediumStyle,
                    ))),
        ),
      ],
    ));
  }
}
