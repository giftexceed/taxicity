import 'dart:io';

import 'package:taxicity/themes/app_colors.dart';
import 'package:delayed_display/delayed_display.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';

import '../controller/on_boarding_controller.dart';
import '../utils/Preferences.dart';
import 'auth_screen/login_screen.dart';

class LatestOnboarding extends StatefulWidget {
  const LatestOnboarding({super.key});

  @override
  State<LatestOnboarding> createState() => _LatestOnboardingState();
}

class _LatestOnboardingState extends State<LatestOnboarding> {
  late VideoPlayerController _controller;
  late File file;
  String filePlay = 'assets/images/1.mp4';

  @override
  void initState() {
    super.initState();

    // file = File('assets/images/vidb.mp4');

    _controller = VideoPlayerController.asset(filePlay);
    // _controller = VideoPlayerController.file(file);
    _controller.addListener(() {
      if (_controller.value.hasError) {
        print(_controller.value.errorDescription);
        print('_controller.value.errorDescription');
      }
      setState(() {});
    });
    _controller.setLooping(true);
    _controller.initialize().then((_) => setState(() {}));
    _controller.play();
    // _controller.
  }

  void playNext(int videoNum) {
    // return;
    _controller.dispose();
    // return;

    filePlay = 'assets/images/$videoNum.mp4';
    _controller = VideoPlayerController.asset(filePlay);
    _controller.setLooping(true);
    _controller.initialize().then((_) => setState(() {}));
    _controller.play();
    // });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetX<OnBoardingController>(
      init: OnBoardingController(),
      builder: (controller) {
        return Scaffold(
          // extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
          body: Container(
            color: Colors.redAccent,
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Stack(
              children: [
                SizedBox.expand(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      height: _controller.value.size.height,
                      width: _controller.value.size.width,
                      child: VideoPlayer(_controller),
                    ),
                  ),
                ),
                Positioned.fill(
                  child:
                      // Image.asset('assets/images/test.jpg')
                      Container(color: Colors.black.withOpacity(0.2)),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: FractionalOffset.topCenter,
                        end: FractionalOffset.bottomCenter,
                        stops: const [0.1, 0.9],
                        colors: [
                          AppColors.splash.withOpacity(0.8),
                          Colors.white.withOpacity(0.0),
                        ],
                      ),
                    ),
                    height: MediaQuery.of(context).size.height / 4,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: FractionalOffset.topCenter,
                        end: FractionalOffset.bottomCenter,
                        stops: const [0.0, 0.9],
                        colors: [Colors.black.withOpacity(0.0), Colors.black],
                      ),
                    ),
                    height: MediaQuery.of(context).size.height / 3,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              controller.onBoardingList.length,
                              (index) => Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                width:
                                    controller.selectedPageIndex.value == index
                                    ? 20
                                    : 10,
                                height: 6,
                                decoration: BoxDecoration(
                                  color:
                                      controller.selectedPageIndex.value ==
                                          index
                                      ? AppColors.splash
                                      : const Color(0xffD4D5E0),
                                  shape:
                                      controller.selectedPageIndex.value !=
                                          index
                                      ? BoxShape.circle
                                      : BoxShape.rectangle,
                                  borderRadius:
                                      controller.selectedPageIndex.value ==
                                          index
                                      ? const BorderRadius.all(
                                          Radius.circular(10.0),
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: PageView.builder(
                            controller: controller.pageController,
                            // onPageChanged: controller.selectedPageIndex,
                            onPageChanged: (int index) {
                              controller.selectedPageIndex.value = index;
                              // ShowToastDialog.showToast('$index');
                              playNext(index + 1);
                            },
                            itemCount: controller.onBoardingList.length,
                            itemBuilder: (context, index) {
                              return Column(
                                children: [
                                  Expanded(
                                    child: DelayedDisplay(
                                      // slidingCurve: Curves.linear,
                                      // slidingBeginOffset: Offset(0.0, 40.0),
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
                                                color: Colors.white,
                                                height: 1.2,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            const SizedBox(height: 15),
                                            Text(
                                              controller
                                                  .onBoardingList[index]
                                                  .description
                                                  .toString(),
                                              textAlign: TextAlign.center,
                                              style: GoogleFonts.poppins(
                                                fontSize: 14,
                                                color: AppColors.white,
                                                fontWeight: FontWeight.w400,
                                                letterSpacing: 0.1,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18.0),
                          child: GestureDetector(
                            onTap: () {
                              if (controller.selectedPageIndex.value == 2) {
                                Preferences.setBoolean(
                                  Preferences.isFinishOnBoardingKey,
                                  true,
                                );
                                // setState(() {
                                //   _controller.dispose();
                                // });
                                // _controller.dispose().then((value) => null);
                                Get.offAll(() => const LoginScreen());
                                // _controller.dispose();
                              } else {
                                controller.pageController.jumpToPage(
                                  controller.selectedPageIndex.value + 1,
                                );
                                playNext(
                                  controller.selectedPageIndex.value + 1,
                                );
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.splash,
                                shape: controller.selectedPageIndex.value == 2
                                    ? BoxShape.rectangle
                                    : BoxShape.circle,
                                borderRadius:
                                    controller.selectedPageIndex.value == 2
                                    ? BorderRadius.all(Radius.circular(20.0))
                                    : null,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Center(
                                  child: controller.selectedPageIndex.value == 2
                                      ? Text(
                                          'Lets Go'.tr.toUpperCase(),
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          color: Colors.white,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(child: Text('')),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: kToolbarHeight,
                  right: 20,
                  child: InkWell(
                    onTap: () {
                      // setState(() {
                      //   _controller.dispose();
                      // });
                      controller.pageController.jumpToPage(2);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(1),
                      child: Text(
                        'Skip',
                        style: const TextStyle(
                          fontSize: 18,
                          // letterSpacing: 1.5,
                          color: AppColors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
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
}
