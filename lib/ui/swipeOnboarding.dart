// ignore_for_file: unused_field

import 'package:delayed_display/delayed_display.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:liquid_swipe/liquid_swipe.dart';

import '../controller/on_boarding_controller.dart';
import '../themes/app_colors.dart';
import '../themes/button_them.dart';
import '../themes/responsive.dart';
import '../utils/Preferences.dart';
import 'auth_screen/login_screen.dart';

class OnBoardingSwipe extends StatefulWidget {
  const OnBoardingSwipe({Key? key}) : super(key: key);

  @override
  State<OnBoardingSwipe> createState() => _OnBoardingSwipeState();
}

class _OnBoardingSwipeState extends State<OnBoardingSwipe> {
  static const TextStyle goldcoinGreyStyle = TextStyle(
    color: Colors.grey,
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  );
  static const TextStyle goldcoinSwitchGreyStyle = TextStyle(
    color: Colors.white,
    fontSize: 14.0,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle goldCoinWhiteStyle = TextStyle(
    color: Colors.white,
    fontSize: 20.0,
    fontWeight: FontWeight.bold,
  );

  static TextStyle greyStyle = GoogleFonts.poppins(
      fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 0.5);
  static TextStyle greySwitchStyle = GoogleFonts.poppins(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.5,
      color: Colors.white);
  static const TextStyle whiteStyle = TextStyle(
    fontSize: 40.0,
    color: Colors.white,
  );

  static const TextStyle boldStyle = TextStyle(
    fontSize: 50.0,
    color: Colors.black,
    fontWeight: FontWeight.bold,
  );

  static TextStyle descriptionGreyStyle = GoogleFonts.poppins(
      fontSize: 16,
      color: AppColors.darkTextFieldBorder,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.1);
  static TextStyle descriptionSwitchGreyStyle = GoogleFonts.poppins(
      fontSize: 16,
      color: AppColors.white,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.1);

  static const TextStyle descriptionWhiteStyle = TextStyle(
    color: Colors.white,
    fontSize: 20.0,
  );
  List<Widget> newPages = [];
  final page = [];

  Widget buildDots(int index) {
    // double selected = Curves.easeOut.transform(
    //   max(
    //     0.0,
    //     1.0 - (page ?? 0 - index).abs(),
    //   ),
    // );
    // double zoom = 1.0 + (2.0 - 1.0) * selected;
    return Container(
      width: 20,
      child: Center(
        child: Material(
          color: Colors.black,
          type: MaterialType.card,
          child: Container(
            width: 8.0,
            height: 8.0,
          ),
        ),
      ),
    );
  }

  int pages = 0;

  pageChangeCallback(int lpage) {
    print('pagecallback');
    print(lpage);
    setState(() {
      pages = lpage;
      print(pages);
    });
  }

  int currentPage = 0;

  void nextPage() {
    setState(() {
      // currentPage = currentPage + 1;
      currentPage = pages + 1;
    });
  }

  late LiquidController liquidController;

  @override
  void initState() {
    liquidController = LiquidController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: pages % 2 != 0 ? AppColors.splash : Colors.white,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          systemOverlayStyle: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark),
          elevation: 0,
          toolbarHeight: 0,
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: true,
        ),
        body: GetX<OnBoardingController>(
            init: OnBoardingController(),
            builder: (controller) {
              return SafeArea(
                child: Stack(
                  children: [
                    controller.onBoardingList.isNotEmpty
                        ? DelayedDisplay(
                            delay: Duration(milliseconds: 500),
                            child: LiquidSwipe(
                              liquidController: controller.liquidController,
                              // pages: page,
                              pages: List.generate(
                                controller.onBoardingList.length,
                                (index) => Container(
                                  color: index % 2 == 0
                                      ? Colors.white
                                      : AppColors.splash,
                                  child: Column(
                                    // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 20.0),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            Text(
                                              "",
                                            ),
                                            Text(
                                              "Skip",
                                              style: index % 2 == 0
                                                  ? goldcoinGreyStyle
                                                  : goldcoinSwitchGreyStyle,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Image.asset(
                                          "assets/images/o${index + 1}.png"),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 30.0),
                                        child: Column(
                                          // mainAxisAlignment: MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              controller
                                                  .onBoardingList[index].title
                                                  .toString(),
                                              style: index % 2 == 0
                                                  ? greyStyle
                                                  : greySwitchStyle,
                                            ),
                                            const SizedBox(
                                              height: 5.0,
                                            ),
                                            Text(
                                              controller.onBoardingList[index]
                                                  .description
                                                  .toString(),
                                              style: index % 2 == 0
                                                  ? descriptionGreyStyle
                                                  : descriptionSwitchGreyStyle,
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              enableLoop: false,
                              fullTransitionValue: 300,
                              // enableSlideIcon: true,
                              waveType: WaveType.circularReveal,
                              positionSlideIcon: 0.5,
                              enableSideReveal: true,
                              slideIconWidget: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: pages % 2 == 0
                                    ? Colors.white
                                    : AppColors.splash,
                              ),
                              onPageChangeCallback: pageChangeCallback,
                              // initialPage: ,
                            ),
                          )
                        : Text(''),
                    Positioned(
                        bottom: 10,
                        left: 0,
                        child: Center(
                          // width: double.infinity,
                          child: Align(
                            alignment: Alignment.center,
                            child: Container(
                              width: Responsive.width(100, context),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(
                                      controller.onBoardingList.length,
                                      (index) => Container(
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 3),
                                          width: pages == index ? 50 : 30,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: pages == index
                                                ? AppColors.black
                                                    .withOpacity(0.35)
                                                : const Color(0xffD4D5E0),
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(20.0)),
                                          )),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 20,
                                  ),
                                  Center(
                                      child: ButtonThem.buildButton(
                                    context,
                                    title:
                                        pages == 2 ? 'Lets Go'.tr : 'Next'.tr,
                                    btnRadius: 30,
                                    btnWidthRatio: 0.8,
                                    onPress: () {
                                      // print('aaa');
                                      if (pages == 2) {
                                        Preferences.setBoolean(
                                            Preferences.isFinishOnBoardingKey,
                                            true);
                                        Get.offAll(() => const LoginScreen());
                                      } else {
                                        // nextPage();
                                        controller.liquidController
                                            .animateToPage(page: pages + 1);
                                      }
                                    },
                                    textColor: pages % 2 == 0
                                        ? AppColors.white
                                        : AppColors.splash,
                                    buttonColor: pages % 2 == 0
                                        ? AppColors.splash
                                        : AppColors.white,
                                  )),
                                ],
                              ),
                            ),
                          ),
                        )),

                    // Column(
                    //   children: [
                    //     Expanded(child: SizedBox()),
                    //     Center(
                    //         child: ButtonThem.buildButton(context,
                    //             title: pages == 2 ? 'Lets Go'.tr : 'Next'.tr,
                    //             btnRadius: 30, onPress: () {
                    //       // print('aaa');
                    //       if (pages == 2) {
                    //         Preferences.setBoolean(
                    //             Preferences.isFinishOnBoardingKey, true);
                    //         Get.offAll(() =>const LoginScreen());
                    //       } else {
                    //         nextPage();
                    //         liquidController.animateToPage(page: currentPage);
                    //       }
                    //     }, textColor: AppColors.white)),
                    //   ],
                    // ),
                  ],
                ),
              );
            }));
  }
}
