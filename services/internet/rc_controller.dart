import 'dart:async';

// import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:resturantpos/constants.dart';


class RcController extends GetxController {
  final connected = false.obs;
  // final Connectivity _connectivity = Connectivity();
  late StreamSubscription _streamSubscription;
  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    // _streamSubscription =
    //     _connectivity.onConnectivityChanged.listen(_updateState);
  }

  // getConnectionType() async {
  //   ConnectivityResult connectivityResult =
  //       await _connectivity.checkConnectivity();
  //   // _updateState(connectivityResult);
  // }

  // _updateState(ConnectivityResult result) {
  //   String message = '';
  //   if (result == ConnectivityResult.none) {
  //     message = "You're not connected to the internet";
  //     connected.value = true;
  //     Get.showSnackbar(
  //       GetSnackBar(
  //         title: 'Message',
  //         message: message,
  //         icon:  Icon(
  //           CupertinoIcons.bell_circle,
  //           color: kTextColor == kWhiteColor ?kBlackColor:kTextColor,
  //         ),
  //         duration: const Duration(seconds: 3),
  //         snackPosition: SnackPosition.BOTTOM,
  //         padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 12.5),
  //         borderRadius: 10,
  //         backgroundColor:
  //         result == ConnectivityResult.none ? kTextColor == kWhiteColor?kBlackColor:kTextColor : kGreenColor,
  //         margin: EdgeInsets.all(kPaddingSmall),
  //       ),
  //     );
  //
  //   }
  //
  // }

  @override
  void onClose() {
    // TODO: implement onClose
    super.onClose();
    _streamSubscription.cancel();
  }
}
