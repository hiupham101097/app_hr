import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get_it/get_it.dart';
import 'package:trenet/controllers/config.dart';
import 'package:trenet/firebase/firebase_setup.dart';
import 'package:trenet/home_page.dart';
import 'package:trenet/models/config_model.dart';
import 'package:trenet/notification/notification_setup.dart';

GetIt getIt = GetIt.instance;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (defaultTargetPlatform == TargetPlatform.android) {
    await InAppWebViewController.setWebContentsDebuggingEnabled(true);
  }

  var config = ConfigModel();

  getIt.registerSingleton<ConfigModel>(config);

  await FirebaseSetup.configFirebase();

  await Config.setDeviceId();

  await NotificationSetup.setupFlutterNotifications();

  await NotificationSetup.initCurrentNotificationPayload();

  await FirebaseSetup.setupInteractedMessage();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TRENET',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            primary: const Color(0xFF0C2B4A),
            inversePrimary: const Color(0xFF0C2B4A),
            seedColor: const Color(0xFFFFFFFF)),
        scaffoldBackgroundColor: const Color(0xFF0C2B4A),
        appBarTheme: const AppBarTheme(
          titleTextStyle: TextStyle(
            color: Color(0xFFFFFFFF),
            fontSize: 16,
          ),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(
        title: 'TRENET',
      ),
    );
  }
}
