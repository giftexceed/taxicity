import 'dart:developer';

import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/model/currency_model.dart';
import 'package:taxicity/model/language_model.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/services/localization_service.dart';
import 'package:taxicity/utils/Preferences.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:taxicity/utils/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class GlobalSettingController extends GetxController {
  @override
  void onInit() {
    // TODO: implement onInit
    notificationInit();
    getCurrentCurrency();

    super.onInit();
  }

  getCurrentCurrency() async {
    if (Preferences.getString(
      Preferences.languageCodeKey,
    ).toString().isNotEmpty) {
      LanguageModel languageModel = Constant.getLanguage();
      LocalizationService().changeLocale(languageModel.code.toString());
    }
    await FireStoreUtils().getCurrency().then((value) {
      if (value != null) {
        Constant.currencyModel = value;
      } else {
        Constant.currencyModel = CurrencyModel(
          id: "",
          code: "USD",
          decimalDigits: 2,
          enable: true,
          name: "US Dollar",
          symbol: "\$",
          symbolAtRight: false,
        );
      }
    });
    await FireStoreUtils().getSettings();
  }

  NotificationService notificationService = NotificationService();

  notificationInit() {
    notificationService.initInfo().then((value) async {
      String token = await NotificationService.getToken();
      log(":::::::TOKEN:::::: $token");
      if (FirebaseAuth.instance.currentUser != null) {
        await FireStoreUtils.getUserProfile(
          FireStoreUtils.getCurrentUid(),
        ).then((value) {
          if (value != null) {
            UserModel driverUserModel = value;
            driverUserModel.fcmToken = token;
            FireStoreUtils.updateUser(driverUserModel);
          }
        });
      }
    });
  }
}
