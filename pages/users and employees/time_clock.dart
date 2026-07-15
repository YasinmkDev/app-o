// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/users%20and%20employees/select_employee.dart';
import '../../constants.dart';
import '../../constants/app_version.dart';
import '../../global/administration_value_normalizer.dart';
import '../../global/global_data.dart';
import '../../global/global_functions.dart';
import '../../repositories/administrations/cached_administrations_repository.dart';
import '../../models/employee.dart';
import '../../models/user.dart';
import '../../services/api_services.dart';
import '../../services/hive_services.dart';
import '../../services/isar_services/isar_services.dart';
import '../../services/log_service.dart';
import '../../widgets/LanguageSelector.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/number_keyboard.dart';
import '../../widgets/reusable_input.dart';
import '../../widgets/time_widget.dart';
import '../home_page.dart';
import '../splash_screen.dart';

bool isCreating = false;

class TimeClockScreen extends StatefulWidget {
  const TimeClockScreen({Key? key, this.timeClockValue}) : super(key: key);
  final TimeClockValue? timeClockValue;

  @override
  State<TimeClockScreen> createState() => _TimeClockScreenState();
}

class _TimeClockScreenState extends State<TimeClockScreen> {
  late TextEditingController txtPassword = TextEditingController();
  late TextEditingController txtComment = TextEditingController();
  var txtEmployee = TextEditingController();
  int offset = 0;
  List posUsers = [];
  final scrollController = ScrollController();

  bool isInitial = true;

  int selectedIndex = -1;
  Employee? selectedEmployee;

  User? selectedUser;
  bool isLoading = false;
  Map? employeeTimeClock;

  // Kiosk (wide-screen) UI state
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _searchQuery = '';
  String? _roleFilter; // null = "All"
  bool _clockMode = false; // true = Clock in/out, false = Log in to POS

  // Per-employee live shift status (employeeId -> latest entry_type).
  // 0 = checked in, 1 = checked out, 2 = break, 3 = working, null = no record.
  final Map<String, int?> _statusByEmployee = {};
  bool _loadingStatuses = false;
  bool _statusesRequested = false;
  bool _submittingClock = false;
  bool _employeeTapBusy = false;

  // Timer? refreshTokenTimer;
  //
  // void refreshToken() async {
  //     Duration fetchInterval = Duration(seconds: 1500);
  //     refreshTokenTimer = Timer.periodic(fetchInterval, (timer) async{
  //         debugPrint("updating token");
  //         token = await getApiAuthKey();
  //     });
  //
  // }

  @override
  void initState() {
    // TODO: implement initState
    // refreshToken();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: kTransparentColor,
        statusBarIconBrightness: Brightness.light));
    if (widget.timeClockValue != null) {
      selectedTimeClock = widget.timeClockValue!;
    }
    // scrollController.addListener(scrollListener);
    txtPassword.addListener(_onPinChanged);
    manageEmployees();
    super.initState();
  }

  void _onPinChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    txtPassword.removeListener(_onPinChanged);
    super.dispose();
  }

  /// Returns the "Time clock" locale string in title case (e.g. "Rolej De Hora")
  String _timeClockTitle(BuildContext context) {
    final raw = Locales.string(context, "Time clock");
    if (raw.isEmpty) return raw;
    return raw.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  void setUser(User user) async {
    HiveService service = HiveService();
    service.updateSignedUserId(user.userId!);
    signedUser = user;
    Provider.of<GlobalData>(context, listen: false).setSignedUser(user);
    // Apply user language after setting user
    if (mounted) {
      await applyUserLanguage(context, user);
    }
  }

  void manageEmployees() {
    posUsers.clear();
    // Re-arm live status loading whenever the staff list is rebuilt.
    _statusesRequested = false;
    for (final user in users) {
      if (user is! Map) continue;
      final userMap = Map<dynamic, dynamic>.from(user);
      if (!mapIndicatesActive(userMap)) continue;
      final branchesCsv = userMap["branches"]?.toString();
      if (branchesCsv != null && branchesCsv.split(",").contains(branchId)) {
        final emp = employees.firstWhereOrNull(
          (e) => e["employeeId"] == userMap["employeeId"],
        );
        if (emp != null &&
            emp is Map &&
            !mapIndicatesActive(Map<dynamic, dynamic>.from(emp))) {
          continue;
        }
        final u = Map<String, dynamic>.from(userMap);
        u["employee_obj"] = emp;
        posUsers.add(u);
      }
    }
    setState(() {});
  }

  // void scrollListener() async {
  //   if (isLoadingMore) return;
  //   if (scrollController.position.pixels >=
  //       scrollController.position.maxScrollExtent * (70 / 100)) {
  //     offset += 15;
  //     setState(() {
  //       isLoadingMore = true;
  //     });
  //     await fetchEmployees();
  //     setState(() {
  //       isLoadingMore = false;
  //     });
  //   }
  // }
  void fetchEmployeeTimeClock() async {
    final empId = selectedUser?.employeeId;
    if (empId == null || empId.isEmpty) return;
    try {
      employeeTimeClock = await getEmployeeTimeClockById(empId);
      final type = employeeTimeClock?["entry_type"] as int?;
      _statusByEmployee[empId] = type;
      if (!mounted) return;
      setState(() {
        selectedTimeClock = _nextClockStateFor(type);
      });
    } catch (e) {
      await LogService()
          .log('ERROR', 'fetchEmployeeTimeClock', stackTrace: e.toString());
      if (mounted) {
        _showFailure("Couldn't load time clock status. Please try again.");
      }
    }
  }

  /// Next allowed action given the employee's latest entry_type.
  /// 0: Check In -> Check Out · 1: Check Out -> Check In
  /// 2: Break -> (Work/Check Out) · 3: Work -> Check Out
  TimeClockValue _nextClockStateFor(int? type) {
    switch (type) {
      case 0:
        return TimeClockValue.checkOut;
      case 1:
        return TimeClockValue.checkIn;
      case 2:
        return TimeClockValue.breaking;
      case 3:
        return TimeClockValue.checkOut;
      default:
        return TimeClockValue.checkIn;
    }
  }

  /// True when the employee is currently on the clock (in, on break, or working).
  bool _isOnShift(int? type) => type == 0 || type == 2 || type == 3;

  /// Live shift status (colour + label) for a given latest entry type.
  ({Color color, String label}) _shiftStatus(int? type) {
    if (type == 2) {
      return (color: kOrangeColor, label: 'On break');
    }
    if (_isOnShift(type)) {
      return (color: kGreenColor, label: 'On shift');
    }
    return (color: const Color(0xFF9AA4B2), label: 'Off the clock');
  }

  /// Best-effort load of every listed employee's live clock status.
  /// Individual failures are tolerated (left as "unknown").
  Future<void> _loadAllStatuses() async {
    if (_loadingStatuses) return;
    if (mounted) setState(() => _loadingStatuses = true);
    try {
      final ids = <String>[];
      for (final u in posUsers) {
        final id = (u as Map)["employeeId"]?.toString();
        if (id != null &&
            id.isNotEmpty &&
            id != nullId &&
            !_statusByEmployee.containsKey(id)) {
          ids.add(id);
        }
      }
      const batchSize = 4; // bounded concurrency – don't hammer the API
      for (var i = 0; i < ids.length; i += batchSize) {
        final end = (i + batchSize) > ids.length ? ids.length : i + batchSize;
        final slice = ids.sublist(i, end);
        await Future.wait(slice.map((id) async {
          try {
            final res = await getEmployeeTimeClockById(id);
            _statusByEmployee[id] = res?["entry_type"] as int?;
          } catch (_) {
            // leave unknown; a single failure shouldn't break the whole grid
          }
        }));
        if (mounted) setState(() {});
      }
    } catch (e) {
      await LogService()
          .log('ERROR', 'loadAllStatuses', stackTrace: e.toString());
    } finally {
      if (mounted) setState(() => _loadingStatuses = false);
    }
  }

  int get _onShiftCount {
    var n = 0;
    for (final u in posUsers) {
      final id = (u as Map)["employeeId"]?.toString();
      if (id != null && _isOnShift(_statusByEmployee[id])) n++;
    }
    return n;
  }

  /// Green = on shift, amber = on break, grey = off/unknown.
  Color _statusDotColor(Map u, ColorScheme cs) {
    final id = u["employeeId"]?.toString();
    if (id == null || !_statusByEmployee.containsKey(id)) {
      return cs.outlineVariant; // not loaded yet / unknown
    }
    final type = _statusByEmployee[id];
    if (type == 2) return kOrangeColor; // break
    if (_isOnShift(type)) return kGreenColor; // in / working
    return const Color(0xFFCBD2E0); // checked out
  }

  /// Red failure snackbar. Unlike the shared `showError`, this is NOT gated by
  /// the global `suppressErrorPopups` flag, so user-initiated actions on this
  /// screen always get feedback when they fail.
  void _showFailure(Object error) {
    if (!mounted) return;
    var msg = error is String ? error : error.toString();
    msg = msg.split('\n').first.trim();
    if (msg.startsWith('Exception: ')) msg = msg.substring(11).trim();
    final atIdx = msg.indexOf(' at ');
    if (atIdx > 0) msg = msg.substring(0, atIdx).trim();
    if (msg.isEmpty) msg = 'Something went wrong. Please try again.';
    if (msg.length > 160) msg = '${msg.substring(0, 160).trim()}…';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: kWhiteColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(msg,
                    style: const TextStyle(
                        color: kWhiteColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
              ),
            ],
          ),
          backgroundColor: kRedColor,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          showCloseIcon: true,
        ),
      );
  }

  /// Green success snackbar (the shared helpers only cover errors).
  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: kWhiteColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message,
                  style: const TextStyle(
                      color: kWhiteColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15)),
            ),
          ],
        ),
        backgroundColor: kPayGreenColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        showCloseIcon: true,
      ),
    );
  }

  /// Submit a time-clock entry with loading guard + success/error feedback.
  Future<void> _submitTimeClock(int shiftEntryType) async {
    if (_submittingClock) return;
    final empId = selectedUser?.employeeId;
    if (empId == null || empId.isEmpty) {
      _showFailure(Locales.string(context, "please_select_employee"));
      return;
    }
    setState(() => _submittingClock = true);
    try {
      // Field names/casing must match the server's EmployeeClockDTO (camelCase).
      // ISO 8601 is required for the date-time fields (System.Text.Json).
      final nowIso = DateTime.now().toIso8601String();
      // selectedUser's branch/company can be empty strings (not null), so `??`
      // would not fall back. Pick the first id that is actually present.
      String pickId(List<String?> ids) {
        for (final id in ids) {
          if (id != null && id.isNotEmpty && id != nullId) return id;
        }
        return nullId;
      }

      final res = await addTimeClockValue({
        "employeeId": empId,
        "branchId": pickId([selectedUser?.branchId, branchId]),
        "companyId": pickId([
          selectedUser?.companyId,
          defaultCompany?["companyId"]?.toString(),
        ]),
        "entryType": shiftEntryType,
        "entryTime": nowIso,
        "shiftDate": nowIso,
        "employeeMessage": "",
        "automaticallyEnter": true,
        "employeeComments": txtComment.text,
      }, context);

      // Some endpoints return 200 with an isSuccessful=false envelope.
      if (res is Map && res["isSuccessful"] == false) {
        throw res["message"]?.toString() ?? "Failed to save time clock entry";
      }

      txtComment.clear();
      txtPassword.clear();
      _statusByEmployee[empId] = shiftEntryType;
      selectedTimeClock = _nextClockStateFor(shiftEntryType);

      const labels = {
        0: 'Checked in',
        1: 'Checked out',
        2: 'Break started',
        3: 'Back to work',
      };
      _showSuccess('${labels[shiftEntryType] ?? 'Saved'}'
          '${selectedUser?.username != null ? ' · ${selectedUser!.username}' : ''}');
      if (mounted) setState(() {});
    } catch (e) {
      await LogService()
          .log('ERROR', 'submitTimeClock', stackTrace: e.toString());
      _showFailure(e);
    } finally {
      if (mounted) setState(() => _submittingClock = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF6F7FB);
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: _kioskScheme(isDark),
        scaffoldBackgroundColor: bgColor,
      ),
      child: Scaffold(
      key: _scaffoldKey,
      // The kiosk header (with company, clock and menu) replaces the app bar on
      // every screen size now, so it's always null. (>= 0 is always true.)
      appBar: getWidth(context) >= 0
          ? null
          : AppBar(
        title: isMobileView
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      "${Locales.string(context, "Welcome to")} ${Provider.of<GlobalData>(context, listen: false).branch["name"]}",
                      style: textSmallStyle.copyWith(
                          color: kWhiteColor, fontSize: 16),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  Text(
                    _timeClockTitle(context),
                    style: textSmallStyle.copyWith(
                        color: kWhiteColor, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  const SizedBox(width: 32),
                ],
              )
            : Text(
                _timeClockTitle(context),
                style: const TextStyle(color: kWhiteColor),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
        centerTitle: true,
        elevation: 0,
        actions: [
          !isMobileView
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: 15.0),
                      child: TimeWidget(
                        color: kTextColor == kBlackColor
                            ? kWhiteColor
                            : kTextColor,
                      ),
                    )
                  ],
                )
              : SizedBox.shrink(),
        ],
      ),
      drawer: _buildAppDrawer(),
      // All widths now use the responsive kiosk layout. (< 0 is never true; the
      // legacy phone ListView below is kept but unreachable.)
      body: getWidth(context) < 0
          ? Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 20.0, vertical: kPaddingSmall),
              child: ListView(
                children: [
                  sizedBox20,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TimeWidget(
                        color: kTextColor,
                      ),
                    ],
                  ),
                  sizedBoxHeight(10),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                          context,
                          CupertinoPageRoute(
                              builder: (_) =>
                                  SelectEmployee(onSelect: (value) async {
                                    if (value["username"] != null) {
                                      selectedUser = User.fromMap(value);
                                      fetchEmployeeTimeClock();
                                      if (selectedUser != null) {
                                        setUser(selectedUser!);
                                      }
                                    } else {
                                      selectedEmployee =
                                          Employee.fromJson(value);
                                      Provider.of<GlobalData>(context,
                                              listen: false)
                                          .setEmployee(selectedEmployee!);
                                      var user = users.firstWhere(
                                          (element) =>
                                              element["employee_id"] ==
                                              selectedEmployee!.employeeId,
                                          orElse: () => null);
                                      if (user != null) {
                                        selectedUser = User.fromMap(user);
                                        if (selectedUser != null) {
                                          setUser(selectedUser!);
                                        }
                                      } else {
                                        selectedUser = await getUserByEmployee(
                                            selectedEmployee!.employeeId ??
                                                nullId,
                                            context);
                                        if (selectedUser != null) {
                                          setUser(selectedUser!);
                                        }
                                      }
                                    }
                                    setState(() {
                                      txtEmployee.text =
                                          selectedUser!.username!;
                                    });
                                    if (selectedUser != null) {
                                      setUser(selectedUser!);
                                    }
                                  })));
                    },
                    child: ReusableInput(
                      controller: txtEmployee,
                      enabled: false,
                      labelText: "Select Employee",
                    ),
                  ),
                  sizedBox10,
                  ReusableInput(
                      controller: txtPassword,
                      labelText: 'password',
                      labelSize: 20,
                      fontSize: 20,
                      
                      textColor: kGreyColor,
                      errorText:
                          Locales.string(context, 'Password cant be empty'),
                      eyeVisible: true,
                      suppressKeyboard: true,
                      onSubmitted: (_) => _submitLogin()),
                  sizedBox10,
                  const SizedBox(
                    height: 10,
                  ),
                  Row(children: [
                    Expanded(
                      child: CustomButton(
                        borderColor: isDarkMode ? kBlackColor : kWhiteColor,
                        onTap: () async {
                          if (await isValidate()) {
                            showGeneralDialog(
                              barrierDismissible: false,
                              barrierLabel: "",
                              context: context,
                              pageBuilder: (ctx, a1, a2) {
                                return Container();
                              },
                              transitionBuilder: (ctx, a1, a2, child) {
                                var curve =
                                    Curves.easeInOut.transform(a1.value);
                                return Transform.scale(
                                  scale: curve,
                                  child: _dialog(),
                                );
                              },
                              transitionDuration:
                                  const Duration(milliseconds: 300),
                            );
                          }
                        },
                        widget: LocaleText(
                          "Time clock",
                          style: TextStyle(
                              color: kWhiteColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ]),
                  sizedBox10,
                  Row(
                    children: [
                      Expanded(
                          child: CustomButton(
                        color: kGreyColor,
                        onTap: () async {
                          setState(() {
                            isLoading = true;
                          });

                          if (await isValidate()) {
                            // Call the new method that handles setup with loading dialog
                            await handleLoginAndSetup();
                          } else {
                            setState(() {
                              isLoading = false;
                            });
                          }
                        },
                        widget: isLoading
                            ? Center(
                                child: CupertinoActivityIndicator(
                                color: kTextColor,
                              ))
                            : LocaleText(
                                "Login",
                                style: textNormalWhiteStyle,
                              ),
                      ))
                    ],
                  ),
                  sizedBox10,
                  SizedBox(
                    height: 200,
                    width: 200,
                    child: NumberKeyboard(
                        textEditingController: txtPassword,
                        fontSize: 14,
                        onLoginTapped: () {},
                        isLogin: false),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                ],
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                // Every width uses the responsive kiosk now.
                return _buildKioskLayout(constraints);
                // ignore: dead_code
                final availableHeight = constraints.maxHeight;
                return Padding(
                  padding: paddingBy10,
                  child: OrientationBuilder(
                    builder: (context, orientation) {
                      final screenWidth = getWidth(context);
                      // Check if device is actually a tablet AND screen size matches tablet range

                      // For horizontal tablets, use Column layout (grid on top, keypad below)
                      if (screenWidth <900 ) {
                        return Column(
                          children: [
                            // Grid section - flexible, takes available space
                            Flexible(
                              flex: 6,
                              child: Container(
                                constraints: BoxConstraints(
                                  maxHeight: availableHeight * 0.65,
                                ),
                                child: posUsers.isNotEmpty
                                    ? GridView.builder(
                                        controller: scrollController,
                                        shrinkWrap: true,
                                        itemCount: posUsers.length,
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: screenWidth < 900 ? 4 : 6,
                                          childAspectRatio: 0.75,
                                          crossAxisSpacing: 10,
                                          mainAxisSpacing: 10,
                                        ),
                                    itemBuilder: (BuildContext context,
                                        int index) {
                                      return GestureDetector(
                                        onTap: () => _onEmployeeTap(index),
                                        child: _employeeCardContent(index),
                                      );
                                    },
                                  )
                                : const Center(
                                        child: LocaleText("No employee"),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Keypad section - flexible, but takes remaining space
                            Flexible(
                              flex: 4,
                              child: LayoutBuilder(
                                builder: (context, keypadConstraints) {
                                  // Calculate available height for keypad section
                                  final keypadMaxHeight = keypadConstraints.maxHeight;
                                  // Reserve space for password input (60), spacing (24), and button (60)
                                  const reservedSpace = 144.0;
                                  final keyboardMaxHeight = (keypadMaxHeight - reservedSpace).clamp(160.0, 280.0);
                                  
                                  return SingleChildScrollView(
                                    physics: const ClampingScrollPhysics(),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _buildSelectedUserHeader(),
                                        const SizedBox(height: 12),
                                        ReusableInput(
                                            controller: txtPassword,
                                            textColor: kGreyColor,
                                            labelText: 'Password',
                                            labelSize: 20,
                                            fontSize: 20,
                                            errorText: Locales.string(
                                                context, 'Password cant be empty'),
                                            eyeVisible: true,
                                            suppressKeyboard: true,
                                            onSubmitted: (_) => _submitLogin()),
                                        const SizedBox(height: 12),
                                        Card(
                                          elevation: 10,
                                          shape: RoundedRectangleBorder(
                                              borderRadius: roundedRadiusBy15),
                                          child: Padding(
                                            padding: EdgeInsets.all(kPaddingMedium),
                                            child: Center(
                                              child: ConstrainedBox(
                                                constraints: BoxConstraints(
                                                  maxWidth: 400, // Limit width for square buttons
                                                ),
                                                child: NumberKeyboard(
                                                  textEditingController: txtPassword,
                                                  isLogin: true,
                                                  isLoading: isLoading,
                                                  onLoginTapped: () async {
                                                    setState(() => isLoading = true);
                                                    if (await isValidate()) {
                                                      setState(() => isLoading = false);
                                                      await handleLoginAndSetup();
                                                    } else {
                                                      setState(() => isLoading = false);
                                                    }
                                                  },
                                                  height: keyboardMaxHeight,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(children: [
                                          Expanded(
                                            child: CustomButton(
                                              borderColor: isDarkMode
                                                  ? kBlackColor
                                                  : kWhiteColor,
                                              onTap: () async {
                                                if (await isValidate()) {
                                                  showGeneralDialog(
                                                    barrierDismissible: false,
                                                    barrierLabel: "",
                                                    context: context,
                                                    pageBuilder: (ctx, a1, a2) {
                                                      return Container();
                                                    },
                                                    transitionBuilder:
                                                        (ctx, a1, a2, child) {
                                                      var curve = Curves.easeInOut
                                                          .transform(a1.value);
                                                      return Transform.scale(
                                                        scale: curve,
                                                        child: _dialog(),
                                                      );
                                                    },
                                                    transitionDuration: const Duration(
                                                        milliseconds: 300),
                                                  );
                                                }
                                              },
                                              widget: LocaleText(
                                                "Time clock",
                                                style: TextStyle(
                                                    color: kWhiteColor,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                        ]),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      }

                      // For portrait tablets and desktop, use Row layout (side by side)
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                              flex: 2,
                              child: Column(
                                children: [
                                  Flexible(
                                    child: Container(
                                      constraints: BoxConstraints(
                                        maxHeight: availableHeight,
                                      ),
                                      child: posUsers.isNotEmpty
                                      ? GridView.builder(
                                          controller: scrollController,
                                          shrinkWrap: true,
                                          itemCount: posUsers.length,
                                          gridDelegate:
                                              SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount:
                                                getWidth(context) < 900 ? 3 : 6,
                                          ),
                                          itemBuilder: (BuildContext context,
                                              int index) {
                                            return GestureDetector(
                                              onTap: () => _onEmployeeTap(index),
                                              child: _employeeCardContent(index),
                                            );
                                          },
                                          )
                                        : const Center(
                                            child: LocaleText("No employee"),
                                          ),
                                    ),
                                  ),
                                ],
                              )),
                          orientation == Orientation.landscape
                              ? const SizedBox(
                                  width: 50,
                                )
                              : sizedBoxWidth30,
                          Expanded(
                              child: LayoutBuilder(
                            builder: (context, keypadConstraints) {
                              // Calculate available height for keypad section
                              final keypadMaxHeight = keypadConstraints.maxHeight;
                              // Reserve space for password input (60), spacing (35), and button (60)
                              const reservedSpace = 155.0;
                              final keyboardMaxHeight = (keypadMaxHeight - reservedSpace).clamp(160.0, 400.0);
                              
                              return SingleChildScrollView(
                                physics: const ClampingScrollPhysics(),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    _buildSelectedUserHeader(),
                                    const SizedBox(height: 12),
                                    ReusableInput(
                                        controller: txtPassword,
                                        textColor: kGreyColor,
                                        labelText: 'Password',
                                        labelSize: 20,
                                        fontSize: 20,

                                        errorText: Locales.string(
                                            context, 'Password cant be empty'),
                                        eyeVisible: true,
                                        suppressKeyboard: true,
                                        onSubmitted: (_) => _submitLogin()),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Card(
                                      elevation: 10,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: roundedRadiusBy15),
                                      child: Padding(
                                        padding: EdgeInsets.all(kPaddingMedium),
                                        child: NumberKeyboard(
                                          textEditingController: txtPassword,
                                          isLogin: true,
                                          isLoading: isLoading,
                                          onLoginTapped: () async {
                                            setState(() => isLoading = true);
                                            if (await isValidate()) {
                                              setState(() => isLoading = false);
                                              // Call the new method that handles setup with loading dialog
                                              await handleLoginAndSetup();
                                            } else {
                                              setState(() => isLoading = false);
                                            }
                                          },
                                          height: keyboardMaxHeight,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 20,
                                    ),
                                    Row(children: [
                                      Expanded(
                                        child: CustomButton(
                                          borderColor: isDarkMode
                                              ? kBlackColor
                                              : kWhiteColor,
                                          onTap: () async {
                                            if (await isValidate()) {
                                              showGeneralDialog(
                                                barrierDismissible: false,
                                                barrierLabel: "",
                                                context: context,
                                                pageBuilder: (ctx, a1, a2) {
                                                  return Container();
                                                },
                                                transitionBuilder:
                                                    (ctx, a1, a2, child) {
                                                  var curve = Curves.easeInOut
                                                      .transform(a1.value);
                                                  return Transform.scale(
                                                    scale: curve,
                                                    child: _dialog(),
                                                  );
                                                },
                                                transitionDuration: const Duration(
                                                    milliseconds: 300),
                                              );
                                            }
                                          },
                                          widget: LocaleText(
                                            "Time clock",
                                            style: TextStyle(
                                                color: kWhiteColor,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ]),
                                    sizedBox10,
                                  ],
                                ),
                              );
                            },
                          ))
                        ],
                      );
                    },
                  ),
                );
              },
            ),
      ),
    );
  }

  /// Shared employee selection logic for every grid layout.
  Future<void> _onEmployeeTap(int index) async {
    if (_employeeTapBusy) return;
    _employeeTapBusy = true;
    // Reset any previously typed PIN so it can't apply to the new person.
    txtPassword.clear();
    if (mounted) setState(() => selectedIndex = index);
    try {
      if (posUsers[index]["username"] != null) {
        selectedUser = User.fromMap(posUsers[index]);
        if (selectedUser != null) setUser(selectedUser!);
        fetchEmployeeTimeClock();
      } else {
        selectedEmployee = Employee.fromJson(posUsers[index]);
        Provider.of<GlobalData>(context, listen: false)
            .setEmployee(selectedEmployee!);
        var user = users.firstWhere(
            (element) => element["employee_id"] == selectedEmployee!.employeeId,
            orElse: () => null);
        if (user != null) {
          selectedUser = User.fromMap(user);
        } else {
          selectedUser = await getUserByEmployee(
              selectedEmployee!.employeeId ?? nullId, context);
        }
        if (selectedUser == null && mounted) {
          _showFailure(
              "Couldn't load this employee's account. Please try again.");
        }
        if (selectedUser != null) setUser(selectedUser!);
      }
    } catch (e) {
      await LogService().log('ERROR', 'onEmployeeTap', stackTrace: e.toString());
      if (mounted) {
        _showFailure("Something went wrong selecting this employee.");
      }
    } finally {
      _employeeTapBusy = false;
      if (mounted) setState(() {});
    }
  }

  String _employeeName(int index) =>
      (posUsers[index]["firstName"] ?? posUsers[index]["username"] ?? "")
          .toString()
          .trim();

  /// Up to two initials from a name, e.g. "Jesus Marcano" -> "JM".
  String _initials(String name) {
    final parts =
        name.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final p = parts.first;
      return (p.length >= 2 ? p.substring(0, 2) : p).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  /// Deterministic, legible colour per employee (so avatars are distinguishable).
  Color _avatarColor(String seed) {
    var hash = 0;
    for (final c in seed.codeUnits) {
      hash = c + ((hash << 5) - hash);
    }
    final hue = (hash % 360).abs().toDouble();
    return HSLColor.fromAHSL(1, hue, 0.45, 0.5).toColor();
  }

  // ───────────────────────── Kiosk (wide screen) ─────────────────────────

  String? _roleNameForUser(Map u) {
    final rid = (u['roleId'] ?? u['role_id'])?.toString();
    if (rid == null || rid.isEmpty) return null;
    final r = roles.firstWhereOrNull(
        (e) => ((e['roleId'] ?? e['role_id'])?.toString() ?? '') == rid);
    final name = r?['roleName']?.toString().trim();
    return (name == null || name.isEmpty) ? null : name;
  }

  List<String> _roleChips() {
    final set = <String>{};
    for (final u in posUsers) {
      final rn = _roleNameForUser(u as Map);
      if (rn != null) set.add(rn);
    }
    final list = set.toList()..sort();
    return list;
  }

  List _filteredUsers() {
    final q = _searchQuery.trim().toLowerCase();
    return posUsers.where((u) {
      final m = u as Map;
      if (_roleFilter != null) {
        final rn = _roleNameForUser(m);
        if (rn == null || rn.toLowerCase() != _roleFilter!.toLowerCase()) {
          return false;
        }
      }
      if (q.isEmpty) return true;
      final name = (m['firstName'] ?? m['username'] ?? '').toString().toLowerCase();
      final uname = (m['username'] ?? '').toString().toLowerCase();
      return name.contains(q) || uname.contains(q);
    }).toList();
  }

  String _formattedDate() {
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December'
    ];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  void _showTimeClockDialog() {
    showGeneralDialog(
      barrierDismissible: false,
      barrierLabel: "",
      context: context,
      pageBuilder: (ctx, a1, a2) => Container(),
      transitionBuilder: (ctx, a1, a2, child) {
        final curve = Curves.easeInOut.transform(a1.value);
        return Transform.scale(scale: curve, child: _dialog());
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  Future<void> _onKioskPrimary() async {
    try {
      if (_clockMode) {
        if (await isValidate()) {
          _showTimeClockDialog();
        }
      } else {
        setState(() => isLoading = true);
        if (await isValidate()) {
          if (mounted) setState(() => isLoading = false);
          await handleLoginAndSetup();
        } else {
          if (mounted) setState(() => isLoading = false);
        }
      }
    } catch (e) {
      await LogService().log('ERROR', 'onKioskPrimary', stackTrace: e.toString());
      if (mounted) {
        setState(() => isLoading = false);
        _showFailure("Something went wrong. Please try again.");
      }
    }
  }

  ColorScheme _kioskScheme(bool isDark) {
    if (isDark) {
      return const ColorScheme.dark().copyWith(
        primary: kPrimaryColor,
        onPrimary: kWhiteColor,
        surface: const Color(0xFF1E1E1E),
        onSurface: kWhiteColor,
        surfaceContainerHighest: const Color(0xFF2D2D2D),
        onSurfaceVariant: const Color(0xFFADB5C2),
        outlineVariant: const Color(0xFF3A3D45),
      );
    }
    return const ColorScheme.light().copyWith(
      primary: kPrimaryColor,
      onPrimary: kWhiteColor,
      surface: kWhiteColor,
      onSurface: const Color(0xFF1A1D29),
      surfaceContainerHighest: const Color(0xFFEFF1F6),
      onSurfaceVariant: const Color(0xFF6B7280),
      outlineVariant: const Color(0xFFE3E6EE),
    );
  }

  Widget _buildKioskLayout(BoxConstraints constraints) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = _kioskScheme(isDark);
    // Lazily load live shift statuses the first time the kiosk is shown.
    if (!_statusesRequested && posUsers.isNotEmpty) {
      _statusesRequested = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadAllStatuses();
      });
    }

    final double w = constraints.maxWidth;
    final bool wide = w >= 820; // grid + keypad side by side
    final bool compact = w < 600; // phone
    final double pad = compact ? 10 : 16;

    return Container(
      color: isDark ? const Color(0xFF121212) : const Color(0xFFF6F7FB),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(pad, compact ? 8 : 12, pad, compact ? 8 : 12),
          child: wide ? _kioskWide(cs) : _kioskNarrow(cs, compact),
        ),
      ),
    );
  }

  /// Tablet/desktop: header on top, grid and keypad side by side.
  Widget _kioskWide(ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildKioskHeader(cs, compact: false),
        const SizedBox(height: 18),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildKioskTitleRow(cs, compact: false),
                    const SizedBox(height: 16),
                    _buildKioskSearchFilters(cs, narrow: false),
                    const SizedBox(height: 16),
                    Expanded(child: _buildKioskGrid(cs, narrow: false)),
                  ],
                ),
              ),
              const SizedBox(width: 22),
              SizedBox(width: 360, child: _buildKioskPanel(cs)),
            ],
          ),
        ),
      ],
    );
  }

  /// Phone / small tablet: two phases — pick a name (grid), then the keypad.
  Widget _kioskNarrow(ColorScheme cs, bool compact) {
    final bool showPanel =
        selectedIndex >= 0 && selectedIndex < posUsers.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildKioskHeader(cs, compact: compact),
        SizedBox(height: compact ? 12 : 16),
        if (!showPanel) ...[
          _buildKioskTitleRow(cs, compact: compact),
          SizedBox(height: compact ? 12 : 16),
          _buildKioskSearchFilters(cs, narrow: true),
          SizedBox(height: compact ? 12 : 16),
          Expanded(child: _buildKioskGrid(cs, narrow: true)),
        ] else
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Back to the staff grid.
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _clearSelection,
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Change employee'),
                    style: TextButton.styleFrom(
                      foregroundColor: cs.primary,
                      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SingleChildScrollView(
                      child: _buildKioskPanel(cs),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _clearSelection() {
    txtPassword.clear();
    setState(() {
      selectedIndex = -1;
      selectedUser = null;
      selectedEmployee = null;
    });
  }

  Widget _buildAppDrawer() {
    final cs = _kioskScheme(Theme.of(context).brightness == Brightness.dark);
    final gd = Provider.of<GlobalData>(context, listen: false);
    final company =
        (defaultCompany?["companyName"] ?? gd.branch["name"] ?? "POS").toString();
    final branchName = (gd.branch["name"] ?? "").toString();
    final stationName = (gd.station["name"] ?? "").toString();
    final subtitleParts = [branchName, stationName]
        .where((e) => e.trim().isNotEmpty)
        .toList();

    return Drawer(
      backgroundColor: cs.surface,
      child: Theme(
        data: Theme.of(context).copyWith(colorScheme: cs),
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              color: cs.primary,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 18, 20, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: cs.onPrimary.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            alignment: Alignment.center,
                            child: Icon(Icons.access_time_filled_rounded,
                                color: cs.onPrimary, size: 26),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(company,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: cs.onPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 17)),
                                if (subtitleParts.isNotEmpty)
                                  Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: Text(subtitleParts.join('  ·  '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            color:
                                                cs.onPrimary.withValues(alpha: 0.85),
                                            fontSize: 12)),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      LocaleText('Time clock',
                          style: TextStyle(
                              color: cs.onPrimary,
                              fontWeight: FontWeight.w900,
                              fontSize: 22)),
                    ],
                  ),
                ),
              ),
            ),
            // Body
            Expanded(
              child: ListView(
                padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
                children: [
                  // Language
                  Padding(
                    padding: EdgeInsets.fromLTRB(18, 8, 16, 8),
                    child: Row(
                      children: [
                        Icon(Icons.language_rounded,
                            color: cs.onSurfaceVariant, size: 22),
                        const SizedBox(width: 16),
                        Text('Language',
                            style: TextStyle(
                                color: cs.onSurface,
                                fontWeight: FontWeight.w600,
                                fontSize: 15)),
                        const Spacer(),
                        const LanguageSelector(),
                      ],
                    ),
                  ),
                  Divider(height: 16, color: cs.outlineVariant, indent: 18, endIndent: 18),
                  // Select another branch
                  ListTile(
                    onTap: _selectAnotherBranch,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 18, vertical: 2),
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(Icons.swap_horiz_rounded,
                          color: cs.primary, size: 22),
                    ),
                    title: LocaleText('Select another branch',
                        style: TextStyle(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 15)),
                    trailing: Icon(Icons.chevron_right,
                        color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            // Footer
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(18, 8, 18, 14),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 15, color: cs.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text('v${AppVersion.fullVersion}',
                        style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectAnotherBranch() async {
    _scaffoldKey.currentState?.closeDrawer();
    final cs = _kioskScheme(Theme.of(context).brightness == Brightness.dark);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Select another branch?',
            style: TextStyle(
                color: cs.onSurface,
                fontWeight: FontWeight.w800,
                fontSize: 18)),
        content: Text(
            'This signs out of the current branch and clears local data on this device.',
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: TextStyle(color: cs.onSurfaceVariant)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              elevation: 0,
            ),
            child: const Text('Switch branch'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await HiveService().updateSignedBranchId("");
      await HiveService().updateSignedStationId("");
      await HiveService().updateSignedCashTrayId("");
      await IsarDbService.clearAllCache();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
          context,
          CupertinoPageRoute(builder: (_) => SplashScreen()),
          (route) => false);
    } catch (e) {
      await LogService()
          .log('ERROR', 'selectAnotherBranch', stackTrace: e.toString());
      _showFailure("Couldn't switch branch. Please try again.");
    }
  }

  Widget _buildKioskHeader(ColorScheme cs, {bool compact = false}) {
    final gd = Provider.of<GlobalData>(context, listen: false);
    final company =
        (defaultCompany?["companyName"] ?? gd.branch["name"] ?? "POS").toString();
    final branchName = (gd.branch["name"] ?? "").toString();
    final stationName = (gd.station["name"] ?? "").toString();
    // Drop the station from the subtitle on phones to save width.
    final subtitleParts = [branchName, if (!compact) stationName]
        .where((e) => e.trim().isNotEmpty)
        .toList();
    final initial = company.trim().isNotEmpty ? company.trim()[0].toUpperCase() : "P";
    final double avatarSize = compact ? 40 : 48;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Hamburger — left edge, vertically centered with everything
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _scaffoldKey.currentState?.openDrawer(),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(Icons.menu_rounded,
                color: cs.onSurfaceVariant, size: compact ? 28 : 30),
          ),
        ),
        SizedBox(width: compact ? 8 : 12),
        // Company avatar
        Container(
          width: avatarSize,
          height: avatarSize,
          decoration: BoxDecoration(
            color: cs.primary,
            borderRadius: BorderRadius.circular(compact ? 12 : 14),
          ),
          alignment: Alignment.center,
          child: Text(initial,
              style: TextStyle(
                  color: cs.onPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: compact ? 18 : 22)),
        ),
        SizedBox(width: compact ? 10 : 14),
        // Company name + branch/station
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(company,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: cs.onSurface,
                      fontWeight: FontWeight.w800,
                      fontSize: compact ? 16 : 19)),
              if (subtitleParts.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(subtitleParts.join('  ·  '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontSize: compact ? 11.5 : 13)),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // Right: time and date
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            TimeWidget(color: cs.onSurface),
            const SizedBox(height: 2),
            Text(_formattedDate(),
                style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontSize: compact ? 11.5 : 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _buildKioskTitleRow(ColorScheme cs, {bool compact = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_timeClockTitle(context),
                  style: TextStyle(
                      color: cs.onSurface,
                      fontWeight: FontWeight.w800,
                      fontSize: compact ? 22 : 30)),
              if (!compact) ...[
                const SizedBox(height: 2),
                Text('Tap your photo, then enter your PIN',
                    style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14)),
              ],
            ],
          ),
        ),
        _buildOnShiftPill(cs),
      ],
    );
  }

  /// Real on-shift count (from live statuses), with a loading state.
  Widget _buildOnShiftPill(ColorScheme cs) {
    final bool resolved = _statusByEmployee.isNotEmpty;
    final bool stillLoading = _loadingStatuses && !resolved;
    final int onShift = _onShiftCount;

    final Color tone =
        stillLoading ? cs.onSurfaceVariant : kGreenColor;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: kPaddingSmall),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: tone.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (stillLoading)
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 2, color: tone),
            )
          else
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
            ),
          const SizedBox(width: 8),
          Text(
            stillLoading ? 'Checking status…' : '$onShift  on shift',
            style: TextStyle(
                color: stillLoading ? cs.onSurfaceVariant : kPayGreenColor,
                fontWeight: FontWeight.w700,
                fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildKioskSearchFilters(ColorScheme cs, {bool narrow = false}) {
    final chips = ['All', ..._roleChips()];

    final Widget searchBox = Container(
      height: 46,
      padding: EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: cs.onSurfaceVariant, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              style: TextStyle(color: cs.onSurface, fontSize: 14),
              cursorColor: cs.primary,
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                // Clear every border state — the outer container draws the box.
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: 'Search staff…',
                hintStyle: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );

    final Widget chipBar = SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => _kioskFilterChip(chips[i], cs),
      ),
    );

    if (narrow) {
      // Stack: search on top, chips scroll below.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          searchBox,
          const SizedBox(height: 10),
          chipBar,
        ],
      );
    }
    return Row(
      children: [
        Expanded(flex: 2, child: searchBox),
        const SizedBox(width: 12),
        Expanded(flex: 3, child: SizedBox(height: 46, child: chipBar)),
      ],
    );
  }

  Widget _kioskFilterChip(String label, ColorScheme cs) {
    final selected =
        (label == 'All' && _roleFilter == null) || _roleFilter == label;
    return GestureDetector(
      onTap: () =>
          setState(() => _roleFilter = label == 'All' ? null : label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? cs.primary : cs.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? cs.primary : cs.outlineVariant),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? cs.onPrimary : cs.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 13)),
      ),
    );
  }

  Widget _buildKioskGrid(ColorScheme cs, {bool narrow = false}) {
    final list = _filteredUsers();
    if (list.isEmpty) {
      // Distinguish "nothing loaded" from "filtered everything out".
      final noStaffAtAll = posUsers.isEmpty;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
                noStaffAtAll
                    ? Icons.groups_outlined
                    : Icons.person_search_outlined,
                size: 46,
                color: cs.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
                noStaffAtAll
                    ? 'No staff found for this branch'
                    : 'No staff match your search',
                style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(
                noStaffAtAll
                    ? 'Pull in employees from management, or refresh.'
                    : 'Try a different name or clear the filter.',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () {
                if (noStaffAtAll) {
                  manageEmployees();
                } else {
                  setState(() {
                    _searchQuery = '';
                    _roleFilter = null;
                  });
                }
              },
              icon: Icon(noStaffAtAll ? Icons.refresh : Icons.clear_all,
                  size: 18),
              label: Text(noStaffAtAll ? 'Refresh' : 'Clear filters'),
              style: OutlinedButton.styleFrom(
                foregroundColor: cs.primary,
                side: BorderSide(color: cs.primary.withValues(alpha: 0.5)),
              ),
            ),
          ],
        ),
      );
    }
    return GridView.builder(
      controller: scrollController,
      padding: EdgeInsets.only(bottom: 8),
      itemCount: list.length,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: narrow ? 130 : 160,
        childAspectRatio: narrow ? 0.78 : 0.84,
        crossAxisSpacing: narrow ? 6 : 10,
        mainAxisSpacing: narrow ? 6 : 10,
      ),
      itemBuilder: (ctx, i) {
        final origIndex = posUsers.indexOf(list[i]);
        return _kioskEmployeeCard(origIndex, cs);
      },
    );
  }

  Widget _kioskEmployeeCard(int index, ColorScheme cs) {
    final selected = selectedIndex == index;
    final u = posUsers[index] as Map;
    final emp = u['employee_obj'] as Map?;
    final photoB64 = emp?['photo'] as String?;
    final name = _employeeName(index);
    final role = _roleNameForUser(u) ?? '';
    final avColor = _avatarColor(name.isEmpty ? '$index' : name);

    final statusColor = _statusDotColor(u, cs);

    return GestureDetector(
      onTap: () => _onEmployeeTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? cs.primary.withValues(alpha: 0.30)
                  : kBlackColor.withValues(alpha: 0.10),
              blurRadius: selected ? 20 : 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Photo or initials background
              (photoB64 != null && photoB64.isNotEmpty)
                  ? Image.memory(base64Decode(photoB64), fit: BoxFit.cover, gaplessPlayback: true)
                  : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            avColor.withValues(alpha: 0.85),
                            avColor.withValues(alpha: 0.55),
                          ],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _initials(name),
                        style: const TextStyle(
                            color: kWhiteColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 34),
                      ),
                    ),

              // Bottom gradient + name overlay
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        kBlackColor.withValues(alpha: 0.72),
                        kBlackColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                  padding:
                      const EdgeInsets.fromLTRB(8, 20, 8, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? '—' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: kWhiteColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            shadows: [
                              Shadow(blurRadius: 4, color: Colors.black54)
                            ]),
                      ),
                      if (role.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: kWhiteColor.withValues(alpha: 0.75),
                              fontSize: 11,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Selected glow border
              if (selected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cs.primary, width: 3),
                    ),
                  ),
                ),

              // Status dot
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: kWhiteColor, width: 2),
                    boxShadow: [
                      BoxShadow(
                          color: kBlackColor.withValues(alpha: 0.25),
                          blurRadius: 4)
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKioskPanel(ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKioskModeToggle(cs),
          const SizedBox(height: 16),
          _buildKioskSelection(cs),
          const SizedBox(height: 16),
          NumberKeyboard(
            height: 340,
            maxLength: 4,
            textEditingController: txtPassword,
            isLogin: true,
            isLoading: isLoading,
            // The Enter key is the submit action — no separate button needed.
            actionLabel: 'Enter',
            onLoginTapped: _onKioskPrimary,
          ),
          const SizedBox(height: 12),
          Text(
            'Tap your name, enter your PIN, then press Enter',
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  Widget _buildKioskModeToggle(ColorScheme cs) {
    Widget seg(String label, bool active, VoidCallback onTap) => Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? cs.primary : kTransparentColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(label,
                  style: TextStyle(
                      color: active ? cs.onPrimary : cs.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      fontSize: 14)),
            ),
          ),
        );
    return Container(
      padding: EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          seg(Locales.string(context, "Login"), !_clockMode,
              () => setState(() => _clockMode = false)),
          seg('Clock in / out', _clockMode,
              () => setState(() => _clockMode = true)),
        ],
      ),
    );
  }

  Widget _buildKioskSelection(ColorScheme cs) {
    final hasSel = selectedIndex >= 0 && selectedIndex < posUsers.length;
    if (!hasSel) {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: kPaddingMedium, horizontal: 14),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text('Select your name to continue',
                style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 14),
          Text('WAITING FOR SELECTION',
              style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 10.5,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          _buildPinDots(cs),
        ],
      );
    }

    final name = _employeeName(selectedIndex);
    final emp = posUsers[selectedIndex]['employee_obj'] as Map?;
    final photoB64 = emp?['photo'] as String?;
    final role = _roleNameForUser(posUsers[selectedIndex] as Map) ?? '';
    final avColor = _avatarColor(name.isEmpty ? '$selectedIndex' : name);
    final empId = selectedUser?.employeeId;
    final bool statusKnown =
        empId != null && _statusByEmployee.containsKey(empId);
    final status = _shiftStatus(_statusByEmployee[empId]);
    final avatar = (photoB64 != null && photoB64.isNotEmpty)
        ? ClipOval(
            child: Image.memory(base64Decode(photoB64),
                width: 44, height: 44, fit: BoxFit.cover, gaplessPlayback: true))
        : Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: avColor.withValues(alpha: 0.16), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(_initials(name),
                style: TextStyle(
                    color: avColor, fontWeight: FontWeight.w800, fontSize: 16)),
          );

    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
          decoration: BoxDecoration(
            color: cs.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              avatar,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name.isEmpty ? '—' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w800,
                            fontSize: 15)),
                    if (role.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: cs.onSurfaceVariant, fontSize: 12)),
                    ],
                    if (statusKnown) ...[
                      const SizedBox(height: 5),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                                color: status.color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text(status.label,
                              style: TextStyle(
                                  color: cs.onSurfaceVariant,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.check_circle, color: cs.primary, size: 22),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildPinDots(cs),
      ],
    );
  }

  Widget _buildPinDots(ColorScheme cs) {
    final len = txtPassword.text.length;
    final total = len > 4 ? len : 4;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final filled = i < len;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: EdgeInsets.symmetric(horizontal: 5),
          width: filled ? 11 : 9,
          height: filled ? 11 : 9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? cs.primary : cs.outlineVariant,
          ),
        );
      }),
    );
  }

  /// Header above the keypad confirming which employee is signing in.
  Widget _buildSelectedUserHeader() {
    final cs = Theme.of(context).colorScheme;
    final hasSel = selectedIndex >= 0 && selectedIndex < posUsers.length;

    if (!hasSel) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: roundedRadiusBy10,
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Icon(Icons.person_outline, color: cs.onSurfaceVariant),
            const SizedBox(width: 10),
            Expanded(
              child: LocaleText(
                "please_select_employee",
                style: textNormalStyle.copyWith(
                    color: cs.onSurfaceVariant, fontSize: 14),
              ),
            ),
          ],
        ),
      );
    }

    final name = _employeeName(selectedIndex);
    final username = posUsers[selectedIndex]["username"]?.toString().trim();
    final emp = posUsers[selectedIndex]["employee_obj"] as Map?;
    final photoB64 = emp?["photo"] as String?;
    final avColor = _avatarColor(name.isEmpty ? '$selectedIndex' : name);

    final Widget avatar = (photoB64 != null && photoB64.isNotEmpty)
        ? ClipOval(
            child: Image.memory(base64Decode(photoB64),
                width: 46, height: 46, fit: BoxFit.cover, gaplessPlayback: true),
          )
        : Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: avColor.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              _initials(name),
              style: TextStyle(
                  color: avColor, fontWeight: FontWeight.w800, fontSize: 16),
            ),
          );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.08),
        borderRadius: roundedRadiusBy10,
        border: Border.all(color: cs.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          avatar,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name.isEmpty ? '—' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: cs.onSurface),
                ),
                if (username != null &&
                    username.isNotEmpty &&
                    username != name) ...[
                  const SizedBox(height: 2),
                  Text(
                    '@$username',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          Icon(Icons.check_circle, color: cs.primary, size: 22),
        ],
      ),
    );
  }

  /// Polished, theme-driven employee card used by all grids.
  Widget _employeeCardContent(int index) {
    final cs = Theme.of(context).colorScheme;
    final selected = selectedIndex == index;
    final emp = posUsers[index]["employee_obj"] as Map?;
    final photoB64 = emp?["photo"] as String?;
    final name = _employeeName(index);

    Widget avatar;
    if (photoB64 != null && photoB64.isNotEmpty) {
      avatar = Image.memory(base64Decode(photoB64), fit: BoxFit.cover, gaplessPlayback: true);
    } else {
      final color = _avatarColor(name.isEmpty ? '$index' : name);
      avatar = Container(
        color: color.withValues(alpha: 0.16),
        alignment: Alignment.center,
        child: Text(
          _initials(name),
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 26,
            color: color,
            letterSpacing: 1,
          ),
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      margin: EdgeInsets.all(4),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: roundedRadiusBy10,
        border: Border.all(
          color: selected ? cs.primary : cs.outlineVariant.withValues(alpha: 0.5),
          width: selected ? 2.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: selected
                ? cs.primary.withValues(alpha: 0.25)
                : kBlackColor.withValues(alpha: 0.06),
            blurRadius: selected ? 14 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                avatar,
                if (selected)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: cs.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: cs.onPrimary, width: 1.5),
                      ),
                      child: Icon(Icons.check, size: 13, color: cs.onPrimary),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            color: selected ? cs.primary.withValues(alpha: 0.10) : cs.surface,
            padding: EdgeInsets.symmetric(vertical: kPaddingSmall, horizontal: 6),
            child: Text(
              name.isEmpty ? '—' : name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                height: 1.15,
                color: selected ? cs.primary : cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> isValidate() async {
    if (selectedUser == null) {
      _showFailure(Locales.string(context, "please_select_employee"));
      return false;
    }
    if (hasUnsetEmployeeId(selectedUser)) {
      await showAdminEmployeeNotSetDialog(context);
      return false;
    }
    if (txtPassword.text.isEmpty) {
      _showFailure(Locales.string(context, "please_enter_password"));
      return false;
    }
    // if (selectedUser?.password != null) {
    if (await login() == false) {
      _showFailure(Locales.string(context, "Incorrect password"));
      return false;
    }
    // } else {
    // if (selectedEmployee != null && await loginEmployee() == false) {
    // showError( "Something went wrong" ,context,);
    //   print("employee password is incorrect");
    // return false;
    // }
    // }

    return true;
  }

  Future<void> _submitLogin() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    if (await isValidate()) {
      if (!mounted) return;
      setState(() => isLoading = false);
      await handleLoginAndSetup();
    } else {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future login() async {
    bool canLogin =
        await loginUser(selectedUser!.username!, txtPassword.text.trim())
            .catchError((error) {
      _showFailure("Check your internet connection and try again.");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
      return false; // Return false on error
    });
    return canLogin;
  }

  Future loginEmployee() async {
    Employee? emp = await loginBackendEmployee(
        selectedEmployee!.email!, txtPassword.text.trim());
    if (emp != null) {
      return true;
    }
    return false;
  }

  Future<void> handleLoginAndSetup() async {
    final cs = _kioskScheme(Theme.of(context).brightness == Brightness.dark);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: cs.surface,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Branded spinner badge
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(cs.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  LocaleText(
                    "Setting up your workspace",
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  LocaleText(
                    "Please wait",
                    style: TextStyle(
                      color: cs.onSurfaceVariant,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    try {
      // Set the user first (required for administrations)
      // Setup administrations with the selected user
      await setUpAdministrations();

      // Close loading dialog
      if (mounted) Navigator.pop(context);

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          CupertinoPageRoute(builder: (_) => const HomePage()),
          (route) => false,
        );
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.pop(context);

      // Show error
      if (mounted) {
        _showFailure("Failed to set up workspace: ${e.toString()}");
      }

      print("Error during login and setup: $e");
    }
  }

  Widget _dialog() {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = _kioskScheme(isDark);
    return Theme(
      data: Theme.of(context).copyWith(colorScheme: cs),
      child: Dialog(
        backgroundColor: cs.surface,
        insetPadding:
            EdgeInsets.symmetric(horizontal: 40, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: EdgeInsets.fromLTRB(22, 18, 22, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    Text(
                      _timeClockTitle(context),
                      style: TextStyle(
                          color: cs.onSurface,
                          fontWeight: FontWeight.w800,
                          fontSize: 20),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      splashRadius: 22,
                      icon: Icon(Icons.close_rounded,
                          color: cs.onSurfaceVariant, size: 26),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildDialogEmployee(cs),
                const SizedBox(height: 16),
                // Comment field
                Text('Comment (optional)',
                    style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: txtComment,
                  maxLines: 3,
                  style: TextStyle(color: cs.onSurface, fontSize: 14),
                  cursorColor: cs.primary,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.6),
                    hintText: 'Add a note for this entry…',
                    hintStyle:
                        TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
                    contentPadding: EdgeInsets.all(14),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: cs.outlineVariant),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: cs.primary, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Meaning-coloured actions
                ..._dialogActions(cs),
                const SizedBox(height: 6),
                // De-emphasised close
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: cs.onSurfaceVariant,
                      side: BorderSide(color: cs.outlineVariant),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: LocaleText('Close',
                        style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                            fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Selected employee + current shift status, shown at the top of the dialog.
  Widget _buildDialogEmployee(ColorScheme cs) {
    final hasSel = selectedIndex >= 0 && selectedIndex < posUsers.length;
    final name = hasSel
        ? _employeeName(selectedIndex)
        : (selectedUser?.username ?? '');
    final String? photoB64 = hasSel
        ? ((posUsers[selectedIndex]['employee_obj'] as Map?)?['photo']
            as String?)
        : null;
    final avColor = _avatarColor(name.isEmpty ? 'x' : name);
    final curType = _statusByEmployee[selectedUser?.employeeId];
    final status = _shiftStatus(curType);
    final Color statusColor = status.color;
    final String statusText = status.label;

    final Widget avatar = (photoB64 != null && photoB64.isNotEmpty)
        ? ClipOval(
            child: Image.memory(base64Decode(photoB64),
                width: 48, height: 48, fit: BoxFit.cover, gaplessPlayback: true))
        : Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
                color: avColor.withValues(alpha: 0.16), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(_initials(name),
                style: TextStyle(
                    color: avColor, fontWeight: FontWeight.w800, fontSize: 17)),
          );

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          avatar,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name.isEmpty ? '—' : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: cs.onSurface,
                        fontWeight: FontWeight.w800,
                        fontSize: 15)),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                          color: statusColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(statusText,
                        style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Action buttons available for the employee's current state, each coloured
  /// by meaning. Submitting closes the dialog and routes through
  /// [_submitTimeClock] for loading + success/error feedback.
  List<Widget> _dialogActions(ColorScheme cs) {
    final defs = <List<dynamic>>[]; // [labelKey, icon, color, entryType]
    switch (selectedTimeClock) {
      case TimeClockValue.checkIn:
        defs.add(['Check In', Icons.login_rounded, kPayGreenColor, 0]);
        break;
      case TimeClockValue.checkOut:
        defs.add(['Check Out', Icons.logout_rounded, kRedColor, 1]);
        defs.add(['Break', Icons.coffee_rounded, kOrangeColor, 2]);
        break;
      case TimeClockValue.breaking:
        defs.add(['Work', Icons.work_outline_rounded, cs.primary, 3]);
        defs.add(['Check Out', Icons.logout_rounded, kRedColor, 1]);
        break;
      default:
        defs.add(['Check Out', Icons.logout_rounded, kRedColor, 1]);
        defs.add(['Break', Icons.coffee_rounded, kOrangeColor, 2]);
    }

    return defs.map((d) {
      final String labelKey = d[0] as String;
      final IconData icon = d[1] as IconData;
      final Color color = d[2] as Color;
      final int type = d[3] as int;
      return Padding(
        padding: EdgeInsets.only(bottom: 10),
        child: SizedBox(
          height: 54,
          child: Material(
            color: color,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () async {
                FocusScope.of(context).unfocus();
                Navigator.pop(context);
                await _submitTimeClock(type);
              },
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: kWhiteColor, size: 20),
                    const SizedBox(width: 10),
                    LocaleText(labelKey,
                        style: const TextStyle(
                            color: kWhiteColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 16)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  Future<void> setUpAdministrations() async {
    final logService = LogService();
    await logService.init();

    await logService.log('INFO',
        "Setting up administrations... Current count: ${administrations.length}");
    print(
        "Setting up administrations... Current count: ${administrations.length}");

    if (signedUser == null || signedUser!.employeeId == null) {
      await logService.log(
          'ERROR', "Cannot setup administrations - no signed user!");
      print("ERROR: Cannot setup administrations - no signed user!");
      throw Exception("User must be signed in to setup administrations");
    }

    await logService.log('INFO',
        "Setting up administrations for user: ${signedUser!.username} (${signedUser!.employeeId})");
    print(
        "Setting up administrations for user: ${signedUser!.username} (${signedUser!.employeeId})");

    // CRITICAL FIX: If administrations are already loaded from splash screen,
    // we should NOT create them again. Only create missing ones if the list is empty
    // or if we're in a fresh install scenario.
    if (administrations.isEmpty) {
      await logService.log('WARNING',
          "Administrations list is empty. This should not happen if loaded from splash screen.");
      print(
          "WARNING: Administrations list is empty. This should not happen if loaded from splash screen.");
      await logService.log(
          'INFO', "Attempting to reload administrations from cache/API...");
      print("Attempting to reload administrations from cache/API...");

      try {
        // Try to reload administrations
        administrations = await CachedAdministrationsRepository()
            .getAdministrationsByBranch(branchId, context);

        if (administrations.isEmpty) {
          // Do NOT create administrations during login. A missing record is
          // resolved to its documented default at read time
          // (getLocalAdministrationByName), which avoids the create/drop loop
          // caused when the backend bulk fetch omits records. Seeding rows is
          // an explicit setup / admin-UI concern, not a login concern.
          await logService.log('INFO',
              "Still empty after reload. Relying on in-memory defaults; "
                  "not creating administrations during login.");
          print("Still empty after reload. Relying on in-memory defaults; "
              "not creating administrations during login.");
        } else {
          await logService.log('INFO',
              "Successfully reloaded ${administrations.length} administrations from cache/API.");
          print(
              "Successfully reloaded ${administrations.length} administrations from cache/API.");
          normalizeAdministrationList(administrations);
        }
      } catch (e) {
        await logService.log('ERROR', "ERROR reloading administrations: $e");
        print("ERROR reloading administrations: $e");
        // Reload failed: do not create rows during login. Reads fall back to
        // documented in-memory defaults until the records load successfully.
        await logService.log('INFO',
            "Reload failed; relying on in-memory defaults without creating "
                "administrations during login.");
        print("Reload failed; relying on in-memory defaults without creating "
            "administrations during login.");
      }
    } else {
      // Administrations are already loaded from splash screen
      await logService.log('INFO',
          "Administrations already loaded (${administrations.length} items). Skipping creation.");
      print(
          "Administrations already loaded (${administrations.length} items). Skipping creation.");
      // Any parameter missing from the loaded set is resolved to its
      // documented default at read time, so we no longer create rows here.
      // This removes the create-on-login behavior that caused the create/drop
      // loop when the backend bulk fetch returned an incomplete set.
      await logService.log('INFO',
          "Missing administrations (if any) will use in-memory defaults; "
              "no creation during login.");
      print("Missing administrations (if any) will use in-memory defaults; "
          "no creation during login.");
    }

    categorizeAdministrations();
  }
}
