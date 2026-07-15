import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:resturantpos/global/global_data.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/management/administration%20management/add_administration.dart';
import 'package:resturantpos/repositories/administrations/administrations_repository.dart';

import '../../../constants.dart';

class AdministrationsPage extends StatefulWidget {
  const AdministrationsPage({Key? key}) : super(key: key);

  @override
  State<AdministrationsPage> createState() => _AdministrationsPageState();
}

class _AdministrationsPageState extends State<AdministrationsPage> {
  ScrollController scrollController = ScrollController();

  int offset = 0;
  List posAdministrations = [];
  List allAdministrations = [];
  // bool isLoading = true;

  var txtSearch = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchAdministrations();
  }

  void fetchAdministrations() async {
    List params = administrations;
    posAdministrations.addAll(params);
    allAdministrations.addAll(params);
    setState(() {
      // isLoading = false;
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context,
              CupertinoPageRoute(builder: (_) => const AddAdministration())).then((value) async{
                administrations = await AdministrationsRepository().getAllAdministrationsByBranchAndNames();
                setState(() {});
          });
        },
        child:  Center(
          child: Icon(
            Icons.add,
            color: kWhiteColor,
          ),
        ),
      ),
      appBar: AppBar(
        title: const LocaleText('Administrations'),
        elevation: 0,
        centerTitle: true,
        actions: [
          Container(
            margin: EdgeInsets.all(5.0),
            width: getWidth(context) / 5,
            child: Material(
              shape: RoundedRectangleBorder(
                borderRadius: roundedRadiusBy15,
              ),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              elevation: 0,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                child: Center(
                  child: TextField(
                    controller: txtSearch,

                    onChanged: (String v) {
                      posAdministrations = administrations;
                      List filteredItems = posAdministrations
                          .where((item) =>
                              item["administrationName"].toString().toLowerCase().contains(v))
                          .toList();
                      setState(() {
                        posAdministrations = filteredItems;
                      });
                      if (txtSearch.text.isEmpty) {
                        posAdministrations.clear();
                        posAdministrations.addAll(allAdministrations);
                        setState(() {});
                      }
                    },
                    decoration: InputDecoration(

                        border: InputBorder.none,
                        hintStyle:
                            const TextStyle(fontSize: 12, color: kGreyColor),
                        hintText: Locales.string(context, 'Name')),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
          height: MediaQuery.of(context).size.height,
          child: posAdministrations.isNotEmpty
              ? ListView.builder(
                  padding:
                      EdgeInsets.symmetric(vertical: kPaddingSmall, horizontal: kPaddingSmall),
                  itemCount: posAdministrations.length,
                  itemBuilder: (context, index) {
                    return InkWell(
                      onTap: () {
                        // Navigator.push(context, CupertinoPageRoute(builder: (_)=>EditAdministration(administration: Administration.fromMap(administrations[index]))));
                        debugPrint(posAdministrations[index].toString());
                      },
                      child: Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: roundedRadiusBy15),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              //icon + pickup
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  sizedBoxWidth20,
                                  Padding(
                                    padding: EdgeInsets.all(kPaddingSmall),
                                    child: Text(
                                      posAdministrations[index]["administrationName"] ?? "",
                                      overflow: TextOverflow.ellipsis,
                                      style:  TextStyle(
                                        color: kTextColor,
                                        fontSize: 16,
                                      ),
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
                  })
              : const Center(
                  child:  LocaleText("No item"),
                )),
    );
  }
}
