import 'package:clipboard/clipboard.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/controller/referral_controller.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/button_them.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

class ReferralScreenOld extends StatelessWidget {
  const ReferralScreenOld({super.key});

  @override
  Widget build(BuildContext context) {
    var color = Globals.getColor();
    return GetX<ReferralController>(
      init: ReferralController(),
      builder: (controller) {
        return Scaffold(
          body: controller.isLoading.value
              ? Constant.loader()
              : SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: Responsive.width(100, context),
                          decoration: const BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(
                                'assets/images/ic_referral_bg.png',
                              ),
                              fit: BoxFit.fill,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(40.0),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Image.asset(
                                'assets/images/referral_image.png',
                                width: 100,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -30),
                        child: Container(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(10),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 10,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  "Invite Friend & Businesses".tr,
                                  style: GoogleFonts.poppins(color: color),
                                ),
                                Text(
                                  "Earn ${Constant.amountShow(amount: Constant.referralAmount.toString())} each"
                                      .tr,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    color: color,
                                    fontSize: 22,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Invite Friend & Businesses".tr,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 20,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      "Invite Cruooze to sign up using your link and you’ll get ${Constant.amountShow(amount: Constant.referralAmount.toString())}  "
                                          .tr,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w200,
                                      ),
                                    ),
                                    const SizedBox(height: 30),
                                    InkWell(
                                      onTap: () {
                                        FlutterClipboard.copy(
                                          controller
                                              .referralModel
                                              .value
                                              .referralCode
                                              .toString(),
                                        ).then((value) {
                                          ShowToastDialog.showToast(
                                            "Coupon code copied".tr,
                                          );
                                        });
                                      },
                                      child: DottedBorder(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  controller
                                                      .referralModel
                                                      .value
                                                      .referralCode
                                                      .toString(),
                                                  style: GoogleFonts.poppins(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                "Tap to Copy".tr,
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w200,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 30),
                                    Row(
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: color,
                                            borderRadius: BorderRadius.circular(
                                              40,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  0.10,
                                                ),
                                                blurRadius: 5,
                                                offset: const Offset(
                                                  0,
                                                  4,
                                                ), // changes position of shadow
                                              ),
                                            ],
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(10.0),
                                            child: SvgPicture.asset(
                                              'assets/icons/ic_invite.svg',
                                              width: 22,
                                              color: color,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text("Invite a Friend".tr),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: color,
                                            borderRadius: BorderRadius.circular(
                                              40,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  0.10,
                                                ),
                                                blurRadius: 5,
                                                offset: const Offset(
                                                  0,
                                                  4,
                                                ), // changes position of shadow
                                              ),
                                            ],
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(10.0),
                                            child: SvgPicture.asset(
                                              'assets/icons/ic_register.svg',
                                              width: 22,
                                              color: color,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text("They register".tr),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: color,
                                            borderRadius: BorderRadius.circular(
                                              40,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  0.10,
                                                ),
                                                blurRadius: 5,
                                                offset: const Offset(
                                                  0,
                                                  4,
                                                ), // changes position of shadow
                                              ),
                                            ],
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(10.0),
                                            child: SvgPicture.asset(
                                              'assets/icons/ic_invite.svg',
                                              width: 22,
                                              color: color,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          "Get Reward to complete first order"
                                              .tr,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              ButtonThem.buildButton(
                                context,
                                title: "REFER FRIEND".tr,
                                btnWidthRatio: Responsive.width(100, context),
                                onPress: () async {
                                  ShowToastDialog.showLoader("Please wait".tr);
                                  share(controller, context);
                                },
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Future<void> share(
    ReferralController controller,
    BuildContext context,
  ) async {
    ShowToastDialog.closeLoader();

    final code = controller.referralModel.value.referralCode.toString();
    final reward = Constant.amountShow(amount: Constant.referralAmount);
    final text =
        'Hey there, thanks for choosing ${'com.goride.taxicityVoyages'.tr}. '
                'Hope you love our product. If you do, share it with your friends using code $code '
                'and get $reward.'
            .tr;

    final box = context.findRenderObject() as RenderBox?;

    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: 'com.goride.taxicityVoyages'.tr,
        title: 'com.goride.taxicityVoyages'.tr,
        sharePositionOrigin: box != null
            ? box.localToGlobal(Offset.zero) & box.size
            : null,
      ),
    );
  }
}
