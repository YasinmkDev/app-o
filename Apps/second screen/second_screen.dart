
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'event_widget.dart';

class SecondScreen extends StatefulWidget {
  const SecondScreen({
    Key? key,
    required this.windowController,
    required this.args,
  }) : super(key: key);

  final WindowController windowController;
  final Map? args;

  @override
  State<SecondScreen> createState() => _SecondScreenState();
}

class _SecondScreenState extends State<SecondScreen> {

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
        designSize: const Size(360, 690),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return LocaleBuilder(builder: (locale) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              localizationsDelegates: Locales.delegates,
              supportedLocales: Locales.supportedLocales,
              locale: locale,
              home: Scaffold(
                body: Column(
                  children: [
                    // if (args != null)
                    // Text(
                    //   'Arguments: ${args.toString()}',
                    //   style: const TextStyle(fontSize: 20),
                    // ),
                    // ValueListenableBuilder<bool>(
                    //   valueListenable: DesktopLifecycle.instance.isActive,
                    //   builder: (context, active, child) {
                    //     if (active) {
                    //       return const Text('Window Active');
                    //     } else {
                    //       return const Text('Window Inactive');
                    //     }
                    //   },
                    // ),
                    Expanded(
                        child: EventWidget(
                      controller: widget.windowController,
                    )),
                  ],
                ),
              ),
            );
          });
        });
  }
}
