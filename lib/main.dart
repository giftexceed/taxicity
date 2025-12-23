import 'package:country_code_picker/country_code_picker.dart';
import 'package:taxicity/controller/global_setting_conroller.dart';
import 'package:taxicity/controller/profile_controller.dart';
import 'package:taxicity/providers/auth_provider.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/services/localization_service.dart';
import 'package:taxicity/ui/splash_screen.dart';
import 'package:taxicity/providers/theme_notifier.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as river;
import 'package:get/get.dart';
import 'package:provider/provider.dart';

// import 'ui/on_boarding_screen.dart';
import 'utils/Preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Preferences.initPref();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeNotifier>(create: (_) => ThemeNotifier()),
        ChangeNotifierProvider<AuthenticationProvider>(
          create: (_) => AuthenticationProvider(),
        ),
      ],
      child: river.ProviderScope(child: const MyApp()),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    Globals.initializeThemeMode(context);
    Get.put(ProfileController(), permanent: true);
    return GetMaterialApp(
      title: 'Cruooze',
      debugShowCheckedModeBanner: false,
      theme: Provider.of<ThemeNotifier>(context).themeData,
      localizationsDelegates: const [CountryLocalizations.delegate],
      locale: LocalizationService.locale,
      fallbackLocale: LocalizationService.locale,
      translations: LocalizationService(),
      builder: EasyLoading.init(),
      home: GetBuilder<GlobalSettingController>(
        init: GlobalSettingController(),
        builder: (context) {
          return const SplashScreen();
        },
      ),
    );
  }
}
