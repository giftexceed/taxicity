import 'dart:convert';

import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/providers/theme_notifier.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/services/localization_service.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:taxicity/ui/auth_screen/login_screen.dart';
import 'package:taxicity/ui/main_screen/screens/main_screen.dart';
import 'package:taxicity/utils/Preferences.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controller/setting_controller.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Globals.getInvertedColor();
    void toggleTheme(BuildContext context) {
      ThemeNotifier themeNotifier = context.read<ThemeNotifier>();
      themeNotifier.toggleTheme();
    }

    return GetBuilder<SettingController>(
      init: SettingController(),
      builder: (controller) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            Get.offAll(() => const MainScreen());
          },
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: AppColors.primary,
              leading: IconButton(
                onPressed: () {
                  Get.offAll(() => const MainScreen());
                },
                icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
              ),
            ),
            backgroundColor: AppColors.primary,
            body: SafeArea(
              child: Column(
                children: [
                  Container(
                    height: Responsive.width(10, context),
                    width: Responsive.width(100, context),
                    color: AppColors.primary,
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(25),
                          topRight: Radius.circular(25),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  const SizedBox(height: 20),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(
                                          'assets/icons/ic_language.svg',
                                          width: 24,
                                        ),
                                        const SizedBox(width: 20),
                                        Expanded(
                                          child: Text(
                                            "Language".tr,
                                            style: bodyMedium(context),
                                          ),
                                        ),
                                        SizedBox(
                                          width: Responsive.width(26, context),
                                          child: DropdownButtonFormField(
                                            isExpanded: true,
                                            decoration: const InputDecoration(
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                    vertical: 1,
                                                  ),
                                              disabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              errorBorder: InputBorder.none,
                                              border: InputBorder.none,
                                              isDense: true,
                                            ),
                                            value:
                                                controller
                                                        .selectedLanguage
                                                        .value
                                                        .id ==
                                                    null
                                                ? null
                                                : controller
                                                      .selectedLanguage
                                                      .value,
                                            onChanged: (value) {
                                              controller
                                                      .selectedLanguage
                                                      .value =
                                                  value!;

                                              LocalizationService()
                                                  .changeLocale(
                                                    value.code.toString(),
                                                  );
                                              Preferences.setString(
                                                Preferences.languageCodeKey,
                                                jsonEncode(
                                                  controller
                                                      .selectedLanguage
                                                      .value,
                                                ),
                                              );
                                            },
                                            hint: Text(
                                              "select".tr,
                                              style: labelSmall(context),
                                            ),
                                            items: controller.languageList.map((
                                              item,
                                            ) {
                                              debugPrint('${item.toJson()}');
                                              return DropdownMenuItem(
                                                value: item,
                                                child: Text(
                                                  item.name.toString(),
                                                  style: bodyMedium(context)
                                                      .copyWith(
                                                        color: AppColors.grey,
                                                      ),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Divider(),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(
                                          'assets/icons/ic_light_drak.svg',
                                          width: 24,
                                        ),
                                        const SizedBox(width: 20),
                                        Expanded(
                                          child: Text(
                                            "Light/dark mode",
                                            style: bodyMedium(context),
                                          ),
                                        ),
                                        Center(
                                          child: Switch.adaptive(
                                            value:
                                                Provider.of<ThemeNotifier>(
                                                  context,
                                                ).mode ==
                                                ThemeMode.dark,
                                            onChanged: (val) =>
                                                toggleTheme(context),
                                            activeColor: AppColors.primary,
                                            inactiveTrackColor: AppColors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Divider(),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: InkWell(
                                      onTap: () async {
                                        final Uri url = Uri.parse(
                                          Constant.supportURL.toString(),
                                        );
                                        if (!await launchUrl(url)) {
                                          throw Exception(
                                            'Could not launch ${Constant.supportURL.toString()}'
                                                .tr,
                                          );
                                        }
                                      },
                                      child: Row(
                                        children: [
                                          SvgPicture.asset(
                                            'assets/icons/ic_support.svg',
                                            width: 24,
                                          ),
                                          const SizedBox(width: 20),
                                          Text(
                                            "Support".tr,
                                            style: bodyMedium(context),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Divider(),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: InkWell(
                                      onTap: () {
                                        showAlertDialog(context);
                                      },
                                      child: Row(
                                        children: [
                                          SvgPicture.asset(
                                            'assets/icons/ic_delete.svg',
                                            width: 24,
                                          ),
                                          const SizedBox(width: 20),
                                          Text(
                                            "Delete Account".tr,
                                            style: bodyMedium(context),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text("V ${Constant.appVersion}".tr),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  showAlertDialog(BuildContext context) {
    // set up the button
    Widget okButton = TextButton(
      child: Text("OK".tr),
      onPressed: () async {
        ShowToastDialog.showLoader("Please wait".tr);
        await FireStoreUtils.deleteUser().then((value) {
          ShowToastDialog.closeLoader();
          if (value == true) {
            ShowToastDialog.showToast("Account delete".tr);
            Get.offAll(() => const LoginScreen());
          } else {
            ShowToastDialog.showToast("Please contact to administrator".tr);
          }
        });
      },
    );
    Widget cancel = TextButton(
      child: Text("Cancel".tr),
      onPressed: () {
        Get.back();
      },
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      title: Text("Account delete".tr),
      content: Text("Are you sure want to delete Account.".tr),
      actions: [okButton, cancel],
    );

    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }
}
