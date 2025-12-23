import 'dart:developer';

import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/ui/auth_screen/login_screen.dart';
import 'package:taxicity/ui/chat_screen/inbox_screen.dart';
import 'package:taxicity/ui/contact_us/contact_us_screen.dart';
import 'package:taxicity/ui/faq/faq_screen.dart';
import 'package:taxicity/ui/interCity/intercity_screen.dart';
import 'package:taxicity/ui/intercityOrders/intercity_order_screen.dart';
import 'package:taxicity/ui/main_screen/screens/main_screen.dart';
import 'package:taxicity/ui/orders/order_screen.dart';
import 'package:taxicity/ui/profile_screen/profile_screen.dart';
import 'package:taxicity/ui/referral_screen/presentation/referral_screen.dart';
import 'package:taxicity/ui/settings_screen/setting_screen.dart';
import 'package:taxicity/ui/wallet/wallet_screen.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:taxicity/utils/notification_service.dart';
import 'package:taxicity/utils/utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashBoardController extends GetxController {
  final drawerItems = [
    DrawerItem('Home'.tr, "assets/icons/ic_city.svg"),
    DrawerItem('Rides'.tr, "assets/icons/ic_order.svg"),
    DrawerItem('My Wallet'.tr, "assets/icons/ic_wallet.svg"),
    DrawerItem('Settings'.tr, "assets/icons/ic_settings.svg"),
    DrawerItem('Refer a friend'.tr, "assets/icons/ic_referral.svg"),
    DrawerItem('Inbox'.tr, "assets/icons/ic_inbox.svg"),
    DrawerItem('Profile'.tr, "assets/icons/ic_profile.svg"),
    DrawerItem('Contact us'.tr, "assets/icons/ic_contact_us.svg"),
    DrawerItem('FAQs'.tr, "assets/icons/ic_faq.svg"),
    DrawerItem('Log out'.tr, "assets/icons/ic_logout.svg"),
  ];

  void getDrawerItemWidget(int pos) {
    selectedDrawerIndex.value = pos;

    switch (pos) {
      case 0:
        Get.to(() => const MainScreen());
        break;
      case 1:
        Get.to(() => const OrderScreen());
        break;
      case 2:
        Get.to(() => const WalletScreen());
        break;
      case 3:
        Get.to(() => const SettingScreen());
        break;
      case 4:
        Get.to(() => const ReferralScreen());
        break;
      case 5:
        Get.to(() => const InboxScreen());
        break;
      case 6:
        Get.to(() => const ProfileScreen());
        break;
      case 7:
        Get.to(() => const ContactUsScreen());
        break;
      case 8:
        Get.to(() => const FaqScreen());
        break;
      case 9:
        Get.defaultDialog(
          title: "Logout",
          middleText: "Are you sure you want to logout?",
          textCancel: "Cancel",
          textConfirm: "Logout",
          confirmTextColor: AppColors.primary,
          cancelTextColor: AppColors.primary,
          onConfirm: () async {
            await FirebaseAuth.instance.signOut();
            Get.offAll(() => const LoginScreen());
          },
        );
        break;
      default:
        Get.snackbar("Error", "Invalid menu item");
    }
  }

  Future<void> storeHasShownAlertFlag(bool hasShownAlert) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('hasShownAlert', hasShownAlert);
  }

  Future<bool> getHasShownAlertFlag() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool hasShownAlert = prefs.getBool('hasShownAlert') ?? false;
    return hasShownAlert;
  }

  @override
  Future<void> onInit() async {
    // Get the hasShownAlert flag.
    bool hasShownAlert = await getHasShownAlertFlag();
    if (!hasShownAlert) {
      Future.delayed(const Duration(seconds: 1), () async {
        showDialog(
          context: Get.context!,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              backgroundColor: Colors.white,
              title: Icon(Icons.info, color: Colors.yellow, size: 24.0),
              content: Text(
                'This app requires access to your location to function properly, please enable location services in your device settings.',
                style: TextStyle(fontSize: 18.0, color: Colors.black),
              ),
              actions: [
                TextButton(
                  child: Text(
                    'Next',
                    style: TextStyle(fontSize: 18.0, color: Colors.black),
                  ),
                  onPressed: () async {
                    Navigator.of(context).pop();
                    // Store the hasShownAlert flag.
                    await storeHasShownAlertFlag(true);
                    getLocation();
                  },
                ),
              ],
            );
          },
        );
      });
    } else {
      getLocation();
    }

    super.onInit();
  }

  RxBool isLoading = true.obs;

  getLocation() async {
    Constant.currentLocation = await Utils.getCurrentLocation();
    List<Placemark> placeMarks = await placemarkFromCoordinates(
      Constant.currentLocation!.latitude,
      Constant.currentLocation!.longitude,
    );
    Constant.country = placeMarks.first.country;

    await FireStoreUtils().getTaxList().then((value) {
      if (value != null) {
        Constant.taxList = value;
      }
    });

    isLoading.value = false;

    String token = await NotificationService.getToken();
    await FireStoreUtils.getUserProfile(FireStoreUtils.getCurrentUid()).then((
      value,
    ) {
      UserModel userModel = value!;
      userModel.fcmToken = token;
      FireStoreUtils.updateUser(userModel);
    });
    log("------>${placeMarks.first.country}");
  }

  RxInt selectedDrawerIndex = 0.obs;

  void onSelectItem(int index) async {
    // Close the drawer first
    Get.back();

    // Handle logout
    if (index == 11) {
      await FirebaseAuth.instance.signOut();
      Get.offAll(() => const LoginScreen());
      return;
    }

    selectedDrawerIndex.value = index;

    // Navigate to the corresponding screen
    switch (index) {
      case 0:
        Get.to(() => const MainScreen());
        break;
      case 1:
        Get.to(() => const InterCityScreen());
        break;
      case 2:
        Get.to(() => const OrderScreen());
        break;
      case 3:
        Get.to(() => const InterCityOrderScreen());
        break;
      case 4:
        Get.to(() => const WalletScreen());
        break;
      case 5:
        Get.to(() => const SettingScreen());
        break;
      case 6:
        Get.to(() => const ReferralScreen());
        break;
      case 7:
        Get.to(() => const InboxScreen());
        break;
      case 8:
        Get.to(() => const ProfileScreen());
        break;
      case 9:
        Get.to(() => const ContactUsScreen());
        break;
      case 10:
        Get.to(() => const FaqScreen());
        break;
      default:
        Get.snackbar("Navigation Error", "Unknown drawer index: $index");
        break;
    }
  }

  Rx<DateTime> currentBackPressTime = DateTime.now().obs;

  Future<bool> onWillPop() {
    DateTime now = DateTime.now();
    if (now.difference(currentBackPressTime.value) >
        const Duration(seconds: 2)) {
      currentBackPressTime.value = now;
      ShowToastDialog.showToast(
        "Double press to exit",
        position: EasyLoadingToastPosition.center,
      );
      return Future.value(false);
    }
    return Future.value(true);
  }
}

class DrawerItem {
  String title;
  String icon;

  DrawerItem(this.title, this.icon);
}
