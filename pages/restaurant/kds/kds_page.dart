import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';

class KdsPage extends StatefulWidget {
  const KdsPage({Key? key});


  @override
  _KdsPageState createState() => _KdsPageState();
}

class _KdsPageState extends State<KdsPage> {
  Map? lastOrder;

  var scrollController = ScrollController();


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
        title: Text("Kitchen display screen"),
        leading: IconButton(
            onPressed: () {

                Navigator.pop(context);
            },
            icon: Icon(
              Icons.arrow_back_ios,
            )),
      ),
      body:Column()
    );
  }

}
