import 'package:currency_symbols/currency_symbols.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/controller/dash_board_controller.dart';
import 'package:taxicity/model/banner_model.dart';
import 'package:taxicity/model/order/location_lat_lng.dart';
import 'package:taxicity/model/payment_model.dart';
import 'package:taxicity/model/service_model.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:taxicity/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MainScreenController extends GetxController {
  DashBoardController dashboardController = Get.put(DashBoardController());

  Rx<TextEditingController> sourceLocationController =
      TextEditingController().obs;
  Rx<TextEditingController> destinationLocationController =
      TextEditingController().obs;

  Rx<TextEditingController> offerYourRateController =
      TextEditingController().obs;

  Rx<LocationLatLng> sourceLocationLAtLng = LocationLatLng().obs;
  Rx<LocationLatLng> destinationLocationLAtLng = LocationLatLng().obs;

  RxString currentLocation = "".obs;

  RxString orderId = "".obs;

  RxBool isLoading = true.obs;
  RxBool isPriceChanged = false.obs;

  RxDouble price = 2500.0.obs;
  RxString selectedCarImagePath = 'assets/icons/car.png'.obs;
  RxString selectedCarLabel = 'Ride'.obs;

  RxList serviceList = <ServiceModel>[].obs;
  RxList<ServiceModel> selectedServices = <ServiceModel>[].obs;
  Rx<ServiceModel> selectedServicesType = ServiceModel().obs;
  Rx<ServiceModel> selectedType = ServiceModel().obs;

  RxList bannerList = <BannerModel>[].obs;
  final PageController pageController = PageController(
    viewportFraction: 1,
    keepPage: true,
  );

  var colors = [
    AppColors.serviceColor1,
    AppColors.serviceColor2,
    AppColors.serviceColor3,
  ];

  @override
  void onInit() {
    // TODO: implement onInit
    getServiceType();
    getPaymentData();
    super.onInit();
  }

  Future<void> setDestinationFromLatLng(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        String address =
            '${place.name}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea}, ${place.country}';

        destinationLocationController.value.text = address;
      }
    } catch (e) {
      debugPrint("Reverse geocoding failed: $e");
    }
  }

  void showCarSelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select a Car'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _buildCarOption('assets/icons/car.png', context),
                _buildCarOption('assets/icons/bike.png', context),
                _buildCarOption('assets/icons/truck.png', context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCarOption(String imagePath, BuildContext context) {
    return GestureDetector(
      onTap: () {
        selectedCarImagePath.value = imagePath;
        Navigator.of(context).pop();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Image.asset(imagePath, height: 40, fit: BoxFit.cover),
            const SizedBox(width: 10),
            const Text('Select'),
          ],
        ),
      ),
    );
  }

  void adjustPrice(bool increase) {
    if (increase) {
      price.value += 100;
    } else {
      price.value = (price.value - 100).clamp(0, double.infinity);
    }
  }

  Future<LatLng?> getCurrentLatLng() async {
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    await setDestinationFromLatLng(position.latitude, position.longitude);

    return LatLng(position.latitude, position.longitude);
  }

  Future<LatLng?> getLatLngFromAddress(String address) async {
    // You need to implement actual geocoding here
    return null;
  }

  void onCarTypeSelected(String type) async {
    final services = await FireStoreUtils.getServiceByType(type);
    selectedServices.value = services;

    selectedServices.value = services;

    if (services.isNotEmpty) {
      selectedServicesType.value = services.first;
    }
  }

  getServiceType() async {
    await FireStoreUtils.getService().then((value) {
      serviceList.value = value;
      if (serviceList.isNotEmpty) {
        selectedType.value = serviceList.first;
      }
    });

    await FireStoreUtils.getBanner().then((value) {
      bannerList.value = value;
    });

    isLoading.value = false;

    await Utils.getCurrentLocation().then((value) {
      Constant.currentLocation = value;
    });
    await placemarkFromCoordinates(
          Constant.currentLocation!.latitude,
          Constant.currentLocation!.longitude,
        )
        .then((value) {
          Placemark placeMark = value[0];

          currentLocation.value =
              "${placeMark.name}, ${placeMark.subLocality}, ${placeMark.locality}, ${placeMark.administrativeArea}, ${placeMark.postalCode}, ${placeMark.country}";
        })
        .catchError((error) {
          debugPrint("------>${error.toString()}");
        });
  }

  RxString duration = "".obs;
  RxString distance = "".obs;
  RxString amount = "".obs;
  String myCurrencySymbol = cSymbol("NGN");

  calculateAmount() async {
    if (sourceLocationLAtLng.value.latitude != null &&
        destinationLocationLAtLng.value.latitude != null) {
      await Constant.getDurationDistance(
        destination: LatLng(
          sourceLocationLAtLng.value.latitude!,
          sourceLocationLAtLng.value.longitude!,
        ),
        origin: LatLng(
          sourceLocationLAtLng.value.latitude!,
          sourceLocationLAtLng.value.longitude!,
        ),
      ).then((value) {
        if (value != null) {
          duration.value = value.rows!.first.elements!.first.duration!.text
              .toString();
          if (Constant.distanceType == "Km") {
            distance.value =
                (value.rows!.first.elements!.first.distance!.value!.toInt() /
                        1000)
                    .toString();
            double calculatedAmount = Constant.amountCalculate(
              selectedType.value.kmCharge.toString(),
              distance.value,
            );
            double roundedAmount =
                (calculatedAmount / 100).round() *
                100; // Round up to the nearest 10
            amount.value = roundedAmount.toStringAsFixed(
              Constant.currencyModel!.decimalDigits!,
            );
          } else {
            distance.value =
                (value.rows!.first.elements!.first.distance!.value!.toInt() /
                        1609.34)
                    .toString();
            double calculatedAmount = Constant.amountCalculate(
              selectedType.value.kmCharge.toString(),
              distance.value,
            );
            double roundedAmount =
                (calculatedAmount / 100).round() *
                100; // Round up to the nearest 10
            amount.value = roundedAmount.toStringAsFixed(
              Constant.currencyModel!.decimalDigits!,
            );
          }
        }
      });
    }
  }

  adjustAmount(bool increase) {
    if (increase) {
      var amt = double.parse(amount.value) + 100.0;
      amount.value = amt.toString();
      offerYourRateController.value.text = amt.toString();
    } else {
      var amt = double.parse(amount.value) - 100.0;
      amount.value = amt.toString();
      offerYourRateController.value.text = amt.toString();
    }
  }

  Rx<PaymentModel> paymentModel = PaymentModel().obs;

  RxString selectedPaymentMethod = "Cash".obs;
  RxString selectedPaymentMethodIcon = "assets/icons/money.png".obs;

  var selectedSafetyOptions = <String>[].obs;

  getPaymentData() async {
    await FireStoreUtils().getPayment().then((value) {
      if (value != null) {
        paymentModel.value = value;
      }
    });
  }
}
