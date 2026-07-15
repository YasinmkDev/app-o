import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';

import '../../../constants.dart';
import '../../../global/global_data.dart';
import '../../../global/global_functions.dart';
import '../../../services/crm_api_services.dart';
import '../../../widgets/custom_cupertino_dialog.dart';
import 'add_lead.dart';
import 'edit_lead.dart';
class LeadsPage extends StatefulWidget {
  const LeadsPage({Key? key}) : super(key: key);

  @override
  State<LeadsPage> createState() => _LeadsPageState();
}

class _LeadsPageState extends State<LeadsPage> {
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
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
        onPressed: (){
          Navigator.push(context, CupertinoPageRoute(builder: (_)=>const AddLead())).then((value) {
            setState(() {
            });
          });
        },
        child: const Center(child: Icon(Icons.add,color: kWhiteColor,),),
      ),
      appBar: AppBar(
        title: const LocaleText('Leads'),
        elevation: 0,
        centerTitle: true,
      ),
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: FutureBuilder(
          future: getLeads(Provider.of<GlobalData>(context,listen: false).signedUser.employeeId!),
          builder: ( context, snapshot) {
            if(snapshot.hasData){
              List leads = snapshot.data;
              if(leads.isNotEmpty) {
                return ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: 20,horizontal: kPaddingSmall),
                  itemCount: leads.length,
                    itemBuilder: (context, index) {
                      return Card(
                        margin: EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: appSurfaceRadius
                        ),
                        elevation: 5,
                        child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.all(kPaddingSmall),
                                      child: Container(
                                        padding: EdgeInsets.all(kPaddingSmall),
                                        decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                                50),
                                            border: Border.all(
                                                color: kPrimaryColor, width: 3)
                                        ),
                                        child: const Center(child: Icon(
                                          Icons.person, color: kPrimaryColor,
                                          size: 25,)),),
                                    ),
                                    const SizedBox(width: 10,),
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment
                                          .start,
                                      crossAxisAlignment: CrossAxisAlignment
                                          .start,
                                      children: [
                                        Text(
                                          leads[index]["first_name"] +" "+ leads[index]["last_name"],
                                          style: textLargeStyle.copyWith(color: kWhiteColor,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 18),),
                                        const SizedBox(height: 5,),
                                        Text(leads[index]["phone"],style: textSmallStyle.copyWith(color: kGreyColor.withValues(alpha: 0.6),fontSize: 13),),


                                      ],
                                    ),
                                  ],

                                ),
                                PopupMenuButton(
                                  // Callback that sets the selected popup menu item.

                                    itemBuilder: (BuildContext context) =>
                                    <PopupMenuEntry>[
                                      PopupMenuItem(
                                        child: const LocaleText('Delete'),
                                        onTap: () {
                                          Future.delayed(const Duration(
                                              milliseconds: 100), () {
                                              showCupertinoModalPopup(
                                                  context: context, builder: (_) {
                                                return CustomCupertinoDialog(
                                                  alertText: 'Do you want to delete this lead',
                                                  contentText: '',
                                                  yesPressed: () async{
                                                    showLoadingProgress(context);
                                                    await deleteLead(leads[index]["lead_ID"]);
                                                    setState(() {
                                                    });
                                                    Navigator.pop(context);
                                                    Navigator.pop(context);
                                                  }, noPressed: () {Navigator.pop(context);},
                                                );
                                              });
                                          });
                                        },
                                      ),
                                      PopupMenuItem(child: const LocaleText('Edit'),
                                        onTap: () {
                                          Future.delayed(const Duration(
                                              milliseconds: 100), () {
                                            Navigator.push(context,
                                                CupertinoPageRoute(
                                                    builder: (_) =>
                                                        EditLead(
                                                            lead: leads[index])));
                                          });
                                        },
                                      ),
                                    ])
                              ],
                            )
                        ),
                      );
                    });
              }else{
                return const Center(child: LocaleText("No Leads"),);
              }
            }else{
              return const Center(child: CupertinoActivityIndicator(),);
            }
          },
        )
      ),

    );
  }
}




