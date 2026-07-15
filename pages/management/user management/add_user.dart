import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:resturantpos/controllers/users and employees/users_controller.dart';
import 'package:uuid/uuid.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../models/user.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/reusable_input.dart';

class AddUser extends ConsumerStatefulWidget {
  final User? user; // For update functionality

  const AddUser({Key? key, this.user}) : super(key: key);

  @override
  ConsumerState<AddUser> createState() => _AddUserState();
}

enum IsAdministration { No, Yes }

class _AddUserState extends ConsumerState<AddUser> {
  late TextEditingController txtUserName = TextEditingController();
  late TextEditingController txtPosPassword = TextEditingController();

  File? selImage;
  final formKey = GlobalKey<FormState>();
  Uint8List? selImageData;
  IsAdministration isAdministrator = IsAdministration.No;
  String selectedDropDownItem = "";
  final txtBirthDay = TextEditingController();

  bool get isUpdateMode => widget.user != null;

  @override
  void initState() {
    super.initState();
    if (isUpdateMode) {
      _populateFieldsForUpdate();
    }
  }

  void _populateFieldsForUpdate() {
    final user = widget.user!;
    txtUserName.text = user.username ?? '';
    txtPosPassword.text = user.posPassword ?? '';
    isAdministrator = user.isAdministrator == true
        ? IsAdministration.Yes
        : IsAdministration.No;
  }

  Widget build(BuildContext context) {
    print(isUpdateMode);
    final usersNotifier = ref.read(usersProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20),
            width: getWidth(context),
            height: getHeight(context),
            child: Form(
              key: formKey,
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.only(
                    bottom: 50, right: 10, left: 10, top: 20),
                children: [
                  Row(
                    children: [
                      CupertinoNavigationBarBackButton(
                        color: kTextColor,
                      ),
                      LocaleText(
                        isUpdateMode ? 'Edit User' : 'New User',
                        style: TextStyle(
                            color: kTextColor,
                            fontSize: 28,
                            fontWeight: FontWeight.bold),
                        textAlign: TextAlign.start,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Material(
                        elevation: 1,
                        borderRadius: BorderRadius.circular(150),
                        child: InkWell(
                          onTap: () {
                            showImagePickerOptions();
                          },
                          child: selImage == null
                              ? Container(
                                  padding: EdgeInsets.all(20),
                                  child: const Icon(
                                    Icons.add_photo_alternate_outlined,
                                    color: kGreyColor,
                                    size: 80,
                                  ))
                              : Container(
                                  width: 150,
                                  height: 150,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      image: DecorationImage(
                                          image: FileImage(selImage!),
                                          fit: BoxFit.cover)),
                                ),
                        ),
                      ),
                      Container(
                        child: selImage == null
                            ? null
                            : Material(
                                elevation: 5,
                                borderRadius: appSurfaceRadius,
                                color: kTextColor,
                                child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: appSurfaceRadius,
                                    ),
                                    child: IconButton(
                                      icon: const Icon(
                                        CupertinoIcons.delete,
                                        color: kPrimaryColor,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          selImage = null;
                                        });
                                      },
                                    )),
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: ReusableInput(
                        controller: txtUserName,
                        labelText: 'Username',
                        errorText: 'Name can\'t be empty',
                        keyboardType: TextInputType.text,
                      )),
                      sizedBoxWidth(10),
                      Expanded(
                          child: ReusableInput(
                        controller: txtPosPassword,
                        labelText: 'Pos password',
                        errorText: 'field can\'t be empty',
                        keyboardType: TextInputType.text,
                        eyeVisible: true,
                      )),
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  sizedBox20,
                  Row(
                    children: [
                      LocaleText(
                        "Is Company",
                        style: textMediumStyle.copyWith(color: kTextColor),
                      ),
                      sizedBoxWidth10,
                      Radio(
                          value: IsAdministration.No,
                          groupValue: isAdministrator,
                          onChanged: (IsAdministration? value) {
                            setState(() {
                              isAdministrator = value!;
                            });
                          }),
                      LocaleText(
                        "No",
                        style: textNormalBlackStyle,
                      ),
                      sizedBoxWidth10,
                      Radio(
                          value: IsAdministration.Yes,
                          groupValue: isAdministrator,
                          onChanged: (IsAdministration? value) {
                            setState(() {
                              isAdministrator = value!;
                            });
                          }),
                      Text(
                        "Yes",
                        style: textNormalBlackStyle,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 80,
                  ),
                  CustomButton(
                    onTap: () async {
                      showLoadingProgress(context);
                      if (await isValidate()) {
                        await _handleSave(usersNotifier);
                      } else {
                        Navigator.pop(context);
                      }
                    },
                    margin: 15,
                    borderRadius: 30,
                    widget: LocaleText(
                      isUpdateMode ? "Update" : "Save",
                      style: TextStyle(
                          color: kTextColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSave(UsersNotifier usersNotifier) async {
    try {
      Map<String, dynamic> userData = {
        "isAdministrator": isAdministrator == IsAdministration.Yes,
        "username": txtUserName.text,
        "posPassword": txtPosPassword.text,
      };

      if (isUpdateMode) {
        print("is update");
        userData["userId"] = widget.user!.userId;
        await usersNotifier.updateUser(userData);
        showAlert(context, "User updated successfully");
      } else {
        userData["userId"] = const Uuid().v4();
        await usersNotifier.addUser(userData);
        showAlert(context, "User added successfully");
      }

      Navigator.pop(context);
    } catch (e) {
      Navigator.pop(context); // Close loading
      showError(
          "Failed to ${isUpdateMode ? 'update' : 'add'} user: $e", context);
    }
  }

  Future<bool> isValidate() async {
    if (!(formKey.currentState!.validate())) {
      return false;
    }

    return true;
  }

  Future pickImage(ImageSource source) async {
    XFile? pickedFile =
        await ImagePicker().pickImage(imageQuality: 30, source: source);
    if (pickedFile != null) {
      selImageData = await pickedFile.readAsBytes();
      setState(() {
        selImage = File(pickedFile.path);
      });
    }
  }

  void showImagePickerOptions() {
    showCupertinoModalPopup(
        context: context,
        builder: (context) => Material(
              borderRadius:
                  BorderRadius.vertical(top: appSurfaceRadius.topLeft),
              child: CupertinoActionSheet(
                title: const Text(
                  'Select From',
                  style: TextStyle(fontSize: 16),
                ),
                cancelButton: CloseButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                actions: [
                  CupertinoActionSheetAction(
                      onPressed: () {
                        pickImage(ImageSource.camera);
                        Navigator.pop(context);
                      },
                      child: const Text("Camera")),
                  CupertinoActionSheetAction(
                      onPressed: () {
                        pickImage(ImageSource.gallery);
                        Navigator.pop(context);
                      },
                      child: const Text("Gallery")),
                ],
              ),
            ));
  }

  uploadImage() {
    return "";
  }
}
