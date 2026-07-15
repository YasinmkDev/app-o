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

class TasksPage extends StatefulWidget {
  const TasksPage({Key? key}) : super(key: key);

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  ScrollController scrollController = ScrollController();
  int offset = 0;
  List todos = [];
  bool isLoadingMore = false;
  bool isLoading = true;
  bool isMarking = false;

  @override
  void initState() {
    // TODO: implement initState
    fetchTodos();
    scrollController.addListener(scrollListener);
  }

  void scrollListener() async {
    if (isLoadingMore) return;
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      offset += 15;
      setState(() {
        isLoadingMore = true;
      });
      await fetchTodos();
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  Future<void> fetchTodos() async {
    print(offset);
    List newItems = await getTodos(
        Provider.of<GlobalData>(context, listen: false).signedUser.employeeId!,
        offset);
    todos.addAll(newItems);
    setState(() {
      isLoading = false;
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
        title: const LocaleText('Tasks'),
        elevation: 0,
        centerTitle: true,
      ),
      body: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: todos.isNotEmpty
              ? ListView.builder(
                  controller: scrollController,
                  padding:
                      EdgeInsets.symmetric(vertical: 20, horizontal: kPaddingSmall),
                  itemCount: todos.length + 1,
                  itemBuilder: (context, index) {
                    if (index < todos.length) {
                      return buildCard(
                        todo: todos[index],
                        index: index,
                      );
                    } else {
                    return isLoadingMore ?  const Center(
                          child: CupertinoActivityIndicator(
                        color: kPrimaryColor,
                        radius: 15,
                      )):Container();
                    }
                  })
              :  Center(
                  child: isLoading? const CupertinoActivityIndicator(): LocaleText("Empty",style: textNormalBlackStyle.copyWith(color:kTextColor),),
                )),
    );
  }

  Widget buildCard({required Map todo, required int index}) {
    print(todo);
    bool isRead = todo["isReaded"];
    bool isDeleting = false;

    return InkWell(
      onLongPress: () {
        showCupertinoModalPopup(
            context: context,
            builder: (_) {
              return CustomCupertinoDialog(
                alertText: 'Do you want to delete this lead',
                contentText: '',
                yesPressed: () async {
                  isDeleting = true;
                  showLoadingProgress(context);
                  await deleteTodo(todo["employee_pm_id"]);
                  showToast("todo deleted successfully");
                  setState(() {});
                  Navigator.pop(context);
                  Navigator.pop(context);
                  await fetchTodos();
                  isDeleting = false;

                },
                noPressed: () {
                  Navigator.pop(context);
                },
              );
            });
      },
      child: StatefulBuilder(
        builder: (context, setNewState) {
          return Card(
            margin: EdgeInsets.only(bottom: 10),
            shape:
                RoundedRectangleBorder(borderRadius: appSurfaceRadius),
            elevation: 5,
            child: Center(
                child: Padding(
              padding: EdgeInsets.all(15.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ((index + 1).toString()).toString(),
                    style: textLargeStyle.copyWith(
                        color: kPrimaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 16),
                  ),
                  SizedBox(
                    width: getWidth(context) / 1.5,
                    child: Text(
                      todo["message"],
                      style: textLargeStyle.copyWith(
                          color: kTextColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 16),
                    ),
                  ),
                  isMarking
                      ? Padding(
                          padding: EdgeInsets.all(kPaddingSmall),
                          child: Center(
                            child: CupertinoActivityIndicator(),
                          ),
                        )
                      : Checkbox(
                          value: isRead,
                          onChanged: (value) async {
                            if(isMarking== false) {
                                isMarking = true;
                              todos.clear();
                              setNewState(() {
                                isRead = value!;
                                print(isRead);
                              });
                              await markTodoAsRead(todo["employee_pm_id"]);
                              await fetchTodos();
                              setNewState(() {
                                isMarking = false;
                              });
                            }
                          })

                ],
              ),
            )),
          );
        },
      ),
    );
  }
}

// class CustomCard extends StatefulWidget {
//   const CustomCard({Key? key, required this.todo, required this.index}) : super(key: key);
//   final Map todo;
//   final int index;
//   @override
//   State<CustomCard> createState() => _CustomCardState();
// }
//
// class _CustomCardState extends State<CustomCard> {
//   bool isRead = false;
//   bool isMarking = false;
//
//   bool  isDeleting = false;
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//   }
//   void fetchTodoValue()async{
//     Map value = await getTodoValue(widget.todo['employee_pm_id']);
//     isRead = value["isReaded"] == 1 ? true : false;
//     if(mounted) {
//       setState(() {});
//     }
//   }
//   @override
//   Widget build(BuildContext context) {
//     if(!isDeleting){
//     fetchTodoValue();
//     }
//     return InkWell(
//       onLongPress: (){
//         showCupertinoModalPopup(
//             context: context, builder: (_) {
//           return CustomCupertinoDialog(
//             alertText: 'Do you want to delete this lead',
//             contentText: '',
//             yesPressed: () async{
//               isDeleting = true;
//               showLoadingProgress(context);
//               await deleteTodo(widget.todo["employee_pm_id"]);
//               showToast("todo deleted successfully");
//               setState(() {
//               });
//               Navigator.pop(context);
//               Navigator.pop(context);
//               setState(() {
//               });
//               isDeleting = false;
//             }, noPressed: () {Navigator.pop(context);},
//           );
//         });
//       },
//       child: Card(
//         margin: EdgeInsets.only(bottom: 10),
//         shape: RoundedRectangleBorder(
//             borderRadius: appSurfaceRadius
//         ),
//         elevation: 5,
//         child: Center(
//             child: Padding(
//               padding: EdgeInsets.all(15.0),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     ((widget.index+1).toString()).toString(),
//                     style: textLargeStyle.copyWith(
//                         color: kPrimaryColor,
//                         fontWeight: FontWeight.w500,
//                         fontSize: 16),),
//                   Container(
//                     width: getWidth(context)/1.5,
//                     child: Text(
//                       widget.todo["message"],
//                       style: textLargeStyle.copyWith(
//                           color: kBlackColor,
//                           fontWeight: FontWeight.w500,
//                           fontSize: 16),),
//                   ),
//                   isMarking? Padding(
//                     padding: EdgeInsets.all(kPaddingSmall),
//                     child: Center(child: CupertinoActivityIndicator(),),
//                   ): Checkbox(
//                       value: isRead,
//                       onChanged: (value)async{
//                     setState(() {
//                       isRead = value!;
//                       print(isRead);
//                       isMarking = true;
//                     });
//                       await markTodoAsRead(isRead?"1":"0", widget.todo["employee_pm_id"]);
//                       setState(() {
//                         isMarking = false;
//                       });
//                   })
//                 ],
//               ),
//             )
//         ),
//       ),
//     );
//   }
// }
