import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';

class SelectBranch extends StatefulWidget {
  const SelectBranch({Key? key, this.onSelect}) : super(key: key);
  final Function? onSelect;

  @override
  State<SelectBranch> createState() => _SelectBranchState();
}

class _SelectBranchState extends State<SelectBranch> {
  ScrollController scrollController = ScrollController();

  // int offset = 0;
  List posBranches = [];

  // bool isLoading = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchBranches();
  }

  void fetchBranches() async {
    List brchs = branches;
    posBranches.addAll(brchs);
    setState(() {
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
      appBar: AppBar(
        title: const LocaleText('Select Branch'),
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
          height: MediaQuery.of(context).size.height,
          child: posBranches.isNotEmpty
              ? ListView.builder(
                  padding:
                      EdgeInsets.symmetric(vertical: kPaddingSmall, horizontal: kPaddingSmall),
                  itemCount: posBranches.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        widget.onSelect!(posBranches[index]);
                        Navigator.pop(context);
                      },
                      child: Card(
                        elevation: 10,
                        shape: RoundedRectangleBorder(
                            borderRadius: roundedRadiusBy15),
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              //icon + pickup
                              Row(
                                children: [
                                  const SizedBox(
                                    width: 8,
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: getWidth(context) - 150,
                                        child: Text(
                                          posBranches[index]["name"] ?? "",
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ],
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
              : Center(
                  child:const Text("No branch"),
                )),
    );
  }
}
