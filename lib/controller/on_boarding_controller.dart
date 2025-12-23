import 'package:taxicity/model/on_boarding_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:liquid_swipe/liquid_swipe.dart';

class OnBoardingController extends GetxController {
  var selectedPageIndex = 0.obs;

  bool get isLastPage => selectedPageIndex.value == onBoardingList.length - 1;
  var pageController = PageController();
  var liquidController = LiquidController();

  RxBool isLoading = true.obs;
  RxList<OnBoardingModel> onBoardingList = <OnBoardingModel>[].obs;

  @override
  void onInit() {
    loadHardcodedOnBoardingData();
    super.onInit();
  }

  void loadHardcodedOnBoardingData() {
    onBoardingList.value = [
      OnBoardingModel(
        id: 'IQYL93uynd1p0YJWKHlF',
        image:
            'https://firebasestorage.googleapis.com/v0/b/goride-1a752.appspot.com/o/image2.png?alt=media&token=ec264fe0-30b5-4c97-b0da-5743e82bf43e',
        title: 'Pick Your Ride',
        description:
            'Introducing Sand Truck Car – heavy-duty delivery, made simple.',
        // type: 'taxicityApp',
      ),
      OnBoardingModel(
        id: '3UCNMT0kM5FbjsY3lN2K',
        image:
            'https://firebasestorage.googleapis.com/v0/b/goride-1a752.appspot.com/o/images%2Fimage1_1688036366654.png?alt=media&token=d29d82bd-d972-4600-b48b-d3c1df744b9f',
        title: 'Passengers Offers Price N1000, N1100, N1200',
        description: 'Driver Accepts or negotiate Price N1300, N1400',
        // type: 'taxicityApp',
      ),
      OnBoardingModel(
        id: 'iuAxOEUekDVxlazILobd',
        image:
            'https://firebasestorage.googleapis.com/v0/b/goride-1a752.appspot.com/o/images%2Fimage1_1688103808019.png?alt=media&token=482a9c3f-16ea-4455-8818-86a7e1738abe',
        title: 'Driver Preference',
        description: 'Going Your way',
        // type: 'taxicityApp',
      ),
    ];
    isLoading.value = false;
    update();
  }
}
