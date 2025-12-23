import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/controller/on_boarding_controller.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/button_them.dart';
import 'package:taxicity/ui/auth_screen/login_screen.dart';
import 'package:taxicity/utils/Preferences.dart';
import 'package:delayed_display/delayed_display.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<OnBoardingController>(
      init: OnBoardingController(),
      builder: (controller) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            systemOverlayStyle: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
            ),
            elevation: 0,
            toolbarHeight: 0,
            backgroundColor: Colors.transparent,
            automaticallyImplyLeading: true,
          ),
          backgroundColor: Theme.of(context).colorScheme.background,
          body: controller.isLoading.value
              ? Constant.loader()
              : Stack(
                  children: [
                    GestureDetector(
                      onTap: () {
                        print('aa');
                        controller.pageController.jumpToPage(2);
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: 18.0,
                          top: kToolbarHeight,
                        ),
                        child: Text(
                          'skip'.tr,
                          style: const TextStyle(
                            fontSize: 14,
                            // letterSpacing: 1.5,
                            color: AppColors.darkTextFieldBorder,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: -80,
                      right: -50,
                      child: Container(
                        width: 177,
                        height: 177,
                        decoration: BoxDecoration(
                          color: AppColors.splash.withOpacity(0.35),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    controller.selectedPageIndex.value == 0
                        ? DelayedDisplay(
                            // slidingCurve: Curves.linear,
                            delay: Duration(milliseconds: 200),
                            child: Image.asset(
                              "assets/images/o1.png",
                              height: 580,
                            ),
                          )
                        : controller.selectedPageIndex.value == 1
                        ? Image.asset("assets/images/o2.png", height: 580)
                        : Image.asset("assets/images/o3.png", height: 580),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 3,
                          child: PageView.builder(
                            controller: controller.pageController,
                            onPageChanged: controller.selectedPageIndex,
                            itemCount: controller.onBoardingList.length,
                            itemBuilder: (context, index) {
                              return DelayedDisplay(
                                // slidingCurve: Curves.ease,
                                slidingBeginOffset: Offset(0.0, 1.0),
                                // delay: Duration(milliseconds: 500),
                                // fadingDuration: Duration(milliseconds: 500),
                                delay: Duration(milliseconds: 200),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 480),
                                    // Expanded(
                                    //   flex: 2,
                                    //   child: Padding(
                                    //     padding: const EdgeInsets.all(60),
                                    //     child:
                                    //     CachedNetworkImage(
                                    //       imageUrl: controller.onBoardingList[index].image.toString(),
                                    //       fit: BoxFit.cover,
                                    //       placeholder: (context, url) => Constant.loader(),
                                    //       errorWidget: (context, url, error) => Image.network(Constant.userPlaceHolder),
                                    //     ),
                                    //   ),
                                    // ),
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 30.0,
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              controller
                                                  .onBoardingList[index]
                                                  .title
                                                  .toString(),
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.poppins(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              controller
                                                  .onBoardingList[index]
                                                  .description
                                                  .toString(),
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.poppins(
                                                fontSize: 14,
                                                color: AppColors
                                                    .darkTextFieldBorder,
                                                fontWeight: FontWeight.w400,
                                                letterSpacing: 0.1,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              // InkWell(
                              //     onTap: () {
                              //       controller.pageController.jumpToPage(2);
                              //     },
                              //     child: Text(
                              //       'skip'.tr,
                              //       style: const TextStyle(
                              //           fontSize: 18,
                              //           letterSpacing: 1.5,
                              //           fontWeight: FontWeight.w500),
                              //     )),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 30,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    controller.onBoardingList.length,
                                    (index) => Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                      ),
                                      width:
                                          controller.selectedPageIndex.value ==
                                              index
                                          ? 50
                                          : 30,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color:
                                            controller
                                                    .selectedPageIndex
                                                    .value ==
                                                index
                                            ? AppColors.splash.withOpacity(0.35)
                                            : const Color(0xffD4D5E0),
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(20.0),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              ButtonThem.buildButton(
                                context,
                                title: controller.selectedPageIndex.value == 2
                                    ? 'Lets Go'.tr
                                    : 'Next'.tr,
                                btnRadius: 30,
                                onPress: () {
                                  // print('aaa');
                                  if (controller.selectedPageIndex.value == 2) {
                                    Preferences.setBoolean(
                                      Preferences.isFinishOnBoardingKey,
                                      true,
                                    );
                                    Get.offAll(() => const LoginScreen());
                                  } else {
                                    controller.pageController.jumpToPage(
                                      controller.selectedPageIndex.value + 1,
                                    );
                                  }
                                },
                                textColor: AppColors.white,
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        );
      },
    );
  }

  // BorderRadiusGeometry borderRadius(int index, int currentIndex) {
  //   if (index == 0 && currentIndex == 0) {
  //     return const BorderRadius.all(Radius.circular(10.0));
  //   }
  //   if (index == 0 && currentIndex == 1) {
  //     return const BorderRadius.only(topLeft: Radius.circular(40.0), bottomLeft: Radius.circular(40.0));
  //   }
  //   if (index == 0 && currentIndex == 2) {
  //     return const BorderRadius.only(topRight: Radius.circular(40.0), bottomRight: Radius.circular(40.0));
  //   }
  //   if (index == 1 && currentIndex == 1) {
  //     return const BorderRadius.all(Radius.circular(10.0));
  //   }
  //   if (index == 1 && currentIndex == 1) {
  //     return const BorderRadius.all(Radius.circular(10.0));
  //   }
  //   if (index == 1 && currentIndex == 2) {
  //     return const BorderRadius.all(Radius.circular(10.0));
  //   }
  //   if (index == 2 && currentIndex == 2) {
  //     return const BorderRadius.all(Radius.circular(10.0));
  //   }
  //   if (index == 2 && currentIndex == 0) {
  //     return const BorderRadius.only(topLeft: Radius.circular(40.0), bottomLeft: Radius.circular(40.0));
  //   }
  //   if (index == 2 && currentIndex == 1) {
  //     return const BorderRadius.only(topRight: Radius.circular(40.0), bottomRight: Radius.circular(40.0));
  //   }
  //   return const BorderRadius.all(Radius.circular(10.0));
  // }
}
