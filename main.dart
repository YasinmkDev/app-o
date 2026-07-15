import 'dart:convert';
import 'dart:io';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart' as myProvider;
import 'package:resturantpos/blocs/order_blocs/pos_order_line_counter_cubit.dart';
import 'package:resturantpos/pages/splash_screen.dart';
import 'package:resturantpos/services/hive_services.dart';
import 'package:resturantpos/services/isar_services/isar_services.dart';
import 'package:resturantpos/services/log_service.dart';
import 'Apps/second screen/android_second_screen.dart';
import 'Apps/second screen/second_screen.dart';
import 'constants.dart';
import 'global/global_data.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

void main(List<String> args) async {
  Dio dio = Dio();
  HttpOverrides.global = MyHttpOverrides();
  (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () =>
      HttpClient()
        ..badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService().init();
  await Locales.init(['en', 'es', 'he', 'ar', 'pt', 'de']); //
  await LogService().init();
  await IsarDbService.init(); // new

  if (args.firstOrNull == 'multi_window') {
    final windowId = int.parse(args[1]);
    final argument = args[2].isEmpty
        ? const {}
        : jsonDecode(args[2]) as Map<String, dynamic>;
    runApp(ProviderScope(
      child: SecondScreen(
        windowController: WindowController.fromWindowId(windowId),
        args: argument,
      ),
    ));
  } else {
    runApp(ProviderScope(child: MyApp()));
  }
}

class MyApp extends StatelessWidget {
  MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: kTransparentColor,
        statusBarIconBrightness: Brightness.dark));
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => CounterCubit(),
            ),
            // BlocProvider(
            //   create: (context) => InternetCubit(),
            // ),
          ],
          child: myProvider.MultiProvider(
            builder: (context, _) {
              final themeProvider = myProvider.Provider.of<GlobalData>(context);
              kTextColor =
                  themeProvider.getTheme().brightness == Brightness.light
                      ? kTextBlackColor
                      : kTextWhiteColor;
              return LocaleBuilder(
                builder: (locale) {
                  return MaterialApp(
                    onGenerateRoute: (settings) {
                      if (settings.name?.startsWith('/client_screen') ??
                          false) {
                        final uri = Uri.parse(settings.name!);
                        final dataJson = uri.queryParameters['data'];
                        final Map<String, dynamic> parsed = dataJson != null
                            ? jsonDecode(dataJson)
                            : {"Guest-1": []};
                        // return MaterialPageRoute(
                        //   builder: (_) => AndroidSecondScreen(data: parsed),
                        // );
                      }

                      // Default route
                      return MaterialPageRoute(builder: (_) => SplashScreen());
                    },
                    restorationScopeId: "Test", // <-- Add this line
                    initialRoute: '/',
                    debugShowCheckedModeBanner: false,
                    localizationsDelegates: Locales.delegates,
                    supportedLocales: Locales.supportedLocales,
                    locale: locale,
                    theme: themeProvider.getTheme(),
                    builder: (context, child) {
                      final theme = Theme.of(context);
                      final baseStyle = theme.textTheme.bodyMedium ?? const TextStyle();
                      final mq = MediaQuery.of(context);
                      return MediaQuery(
                        // App-wide accessibility text scaling (Settings → Text
                        // size). Rebuilds whenever GlobalData.setTextScale runs.
                        data: mq.copyWith(
                          textScaler: TextScaler.linear(themeProvider.textScale),
                        ),
                        child: DefaultTextStyle(
                          style: baseStyle.copyWith(fontFamily: appFontFamily),
                          child: child ?? const SizedBox.shrink(),
                        ),
                      );
                    },
                  );
                },
              );
            },
            providers: [
              myProvider.ChangeNotifierProvider(create: (_) => GlobalData()),
              // PosOrderState provider removed - using Riverpod state notifier instead
              // myProvider.ChangeNotifierProvider(create: (_) => PosOrderState()),
            ],
          ),
        );
      },
    );
  }
}

class ExpiredApp extends StatelessWidget {
  const ExpiredApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: kTransparentColor,
        statusBarIconBrightness: Brightness.dark));
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => CounterCubit(),
            ),
            // BlocProvider(
            //   create: (context) => InternetCubit(),
            // ),
          ],
          child: myProvider.ChangeNotifierProvider(
            create: (context) {
              return GlobalData();
            },
            builder: (context, _) {
              final themeProvider = myProvider.Provider.of<GlobalData>(context);
              kTextColor =
                  themeProvider.getTheme().brightness == Brightness.light
                      ? kTextBlackColor
                      : kTextWhiteColor;
              return LocaleBuilder(
                builder: (locale) {
                  return MaterialApp(
                    debugShowCheckedModeBanner: false,
                    localizationsDelegates: Locales.delegates,
                    supportedLocales: Locales.supportedLocales,
                    locale: locale,
                    theme: themeProvider.getTheme(),
                    home: SplashScreen(),
                    builder: (context, child) {
                      final theme = Theme.of(context);
                      final baseStyle = theme.textTheme.bodyMedium ?? const TextStyle();
                      final mq = MediaQuery.of(context);
                      return MediaQuery(
                        // App-wide accessibility text scaling (Settings → Text
                        // size). Rebuilds whenever GlobalData.setTextScale runs.
                        data: mq.copyWith(
                          textScaler: TextScaler.linear(themeProvider.textScale),
                        ),
                        child: DefaultTextStyle(
                          style: baseStyle.copyWith(fontFamily: appFontFamily),
                          child: child ?? const SizedBox.shrink(),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
            "Your Trail Version is finished! please contact administrator"),
      ),
    );
  }
}
