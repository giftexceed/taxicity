import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/controller/otp_controller.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/button_them.dart';
import 'package:taxicity/ui/auth_screen/information_screen.dart';
import 'package:taxicity/ui/bottom_nav/bottom_nav.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var color = Globals.getColor();
    return GetX<OtpController>(
      init: OtpController(),
      builder: (controller) {
        return Scaffold(
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset("assets/images/login_image.png"),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          "Verify Phone Number".tr,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          "We just send a verification code to \n${controller.countryCode.value + controller.phoneNumber.value}"
                              .tr,
                          style: GoogleFonts.poppins(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 50),
                        child: PinCodeTextField(
                          length: 6,
                          appContext: context,
                          keyboardType: TextInputType.phone,
                          pinTheme: PinTheme(
                            fieldHeight: 50,
                            fieldWidth: 50,
                            activeColor: color == AppColors.white
                                ? AppColors.darkTextFieldBorder
                                : AppColors.textFieldBorder,
                            selectedColor: color == AppColors.white
                                ? AppColors.darkTextFieldBorder
                                : AppColors.textFieldBorder,
                            inactiveColor: color == AppColors.white
                                ? AppColors.darkTextFieldBorder
                                : AppColors.textFieldBorder,
                            activeFillColor: color == AppColors.white
                                ? AppColors.darkTextField
                                : AppColors.textField,
                            inactiveFillColor: color == AppColors.white
                                ? AppColors.darkTextField
                                : AppColors.textField,
                            selectedFillColor: color == AppColors.white
                                ? AppColors.darkTextField
                                : AppColors.textField,
                            shape: PinCodeFieldShape.box,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          enableActiveFill: true,
                          cursorColor: AppColors.primary,
                          controller: controller.otpController.value,
                          onCompleted: (v) async {},
                          onChanged: (value) {},
                        ),
                      ),
                      const SizedBox(height: 30),
                      ButtonThem.buildButton(
                        context,
                        title: "Verify".tr,
                        onPress: () async {
                          if (controller.otpController.value.text.length == 6) {
                            ShowToastDialog.showLoader("Verify OTP".tr);

                            PhoneAuthCredential credential =
                                PhoneAuthProvider.credential(
                                  verificationId:
                                      controller.verificationId.value,
                                  smsCode: controller.otpController.value.text,
                                );
                            await FirebaseAuth.instance
                                .signInWithCredential(credential)
                                .then((value) async {
                                  if (value.additionalUserInfo!.isNewUser) {
                                    print("----->new user");
                                    UserModel userModel = UserModel();
                                    userModel.id = value.user!.uid;
                                    userModel.countryCode =
                                        controller.countryCode.value;
                                    userModel.phoneNumber =
                                        controller.phoneNumber.value;
                                    userModel.loginType =
                                        Constant.phoneLoginType;

                                    ShowToastDialog.closeLoader();
                                    Get.to(
                                      const InformationScreen(),
                                      arguments: {"userModel": userModel},
                                    );
                                  } else {
                                    print("----->old user");
                                    FireStoreUtils.userExitOrNot(
                                      value.user!.uid,
                                    ).then((userExit) async {
                                      ShowToastDialog.closeLoader();
                                      if (userExit == true) {
                                        UserModel? userModel =
                                            await FireStoreUtils.getUserProfile(
                                              value.user!.uid,
                                            );
                                        if (userModel != null) {
                                          if (userModel.isActive == true) {
                                            Get.offAll(() => const BottomNav());
                                          } else {
                                            await FirebaseAuth.instance
                                                .signOut();
                                            ShowToastDialog.showToast(
                                              "This user is disable please contact administrator"
                                                  .tr,
                                            );
                                          }
                                        }
                                      } else {
                                        UserModel userModel = UserModel();
                                        userModel.id = value.user!.uid;
                                        userModel.countryCode =
                                            controller.countryCode.value;
                                        userModel.phoneNumber =
                                            controller.phoneNumber.value;
                                        userModel.loginType =
                                            Constant.phoneLoginType;

                                        Get.to(
                                          const InformationScreen(),
                                          arguments: {"userModel": userModel},
                                        );
                                      }
                                    });
                                  }
                                })
                                .catchError((error) {
                                  ShowToastDialog.closeLoader();
                                  ShowToastDialog.showToast(
                                    "Code is Invalid".tr,
                                  );
                                });
                          } else {
                            ShowToastDialog.showToast(
                              "Please Enter Valid OTP".tr,
                            );
                          }

                          // print(controller.countryCode.value);
                          // print(controller.phoneNumberController.value.text);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
