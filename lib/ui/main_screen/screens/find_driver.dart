import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/controller/main_screen_controller.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/ui/main_screen/screens/offer_screen.dart';
import 'package:taxicity/widget/app_button.dart';
import 'package:taxicity/widget/core_utils.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/model/order/location_lat_lng.dart';
import 'package:taxicity/model/order_model.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:get/get.dart';

class FindDriver extends StatefulWidget {
  final PageController pageController;

  const FindDriver({super.key, required this.pageController});

  @override
  State<FindDriver> createState() => _FindDriverState();
}

class _FindDriverState extends State<FindDriver> {
  final paymentOptions = [
    {'label': 'Cash', 'icon': 'assets/icons/money.png'},
    {'label': 'Bank Transfer', 'icon': 'assets/icons/phone.png'},
    {'label': 'Wallet', 'icon': 'assets/icons/wallet-filled.png'},
  ];
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MainScreenController());
    var size = Globals.size(context);
    final color = Globals.getColor();
    final invertedColor = Globals.getInvertedColor();

    return SizedBox(
      child: DraggableScrollableSheet(
        initialChildSize: 0.45,
        minChildSize: 0.4,
        maxChildSize: 0.45,
        builder: (context, scrollController) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: invertedColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: ListView(
              padding: EdgeInsets.zero,
              controller: scrollController,
              children: [
                Center(
                  child: Container(
                    height: 5,
                    width: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  height: size.height * 0.2,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Obx(
                        () => Container(
                          padding: const EdgeInsets.all(8),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: .1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      controller.selectedCarImagePath.value,
                                      height: 40,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        controller.selectedCarLabel.value,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, size: 20),
                                onPressed: () {
                                  showBottomSheet(
                                    context: context,
                                    builder: (context) => OfferFareScreen(
                                      pageController: widget.pageController,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Obx(
                        () => Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.white,
                              radius: 25,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(
                                  Icons.remove,
                                  size: 30,
                                  color: Colors.black,
                                ),
                                onPressed: () => controller.adjustPrice(false),
                              ),
                            ),
                            Text(
                              'NGN${controller.price.value.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 25,
                                color: AppColors.black,
                              ),
                            ),
                            CircleAvatar(
                              backgroundColor: AppColors.gray,
                              radius: 25,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(
                                  Icons.add,
                                  size: 30,
                                  color: Colors.black,
                                ),
                                onPressed: () => controller.adjustPrice(true),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 50),
                Row(
                  children: [
                    Obx(() {
                      return GestureDetector(
                        onTap: () => showPaymentMethodSheet(context),
                        child: Image.asset(
                          controller.selectedPaymentMethodIcon.value,
                          height: 30,
                          fit: BoxFit.cover,
                        ),
                      );
                    }),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: AppButton(
                          isLoading: isLoading,
                          onPressed: () async {
                            _findDriver(controller: controller);
                          },
                          text: 'Find Driver',
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => showSafetyOptionsSheet(context),
                      child: Image.asset(
                        'assets/icons/filter.png',
                        height: 30,
                        fit: BoxFit.cover,
                        color: color,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      height: size.height * 0.09,
                      child: CircleAvatar(
                        backgroundColor: AppColors.gray,
                        radius: 30,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            size: 30,
                            color: Colors.black,
                          ),
                          onPressed: () {
                            widget.pageController.animateToPage(
                              0,
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _findDriver({required MainScreenController controller}) async {
    setState(() {
      isLoading = true;
    });
    CoreUtils.showToast('Please wait...');

    if (controller.destinationLocationController.value.text.isEmpty) {
      ShowToastDialog.showToast("Please enter destination");
      return;
    }

    if (controller.selectedCarImagePath.value.isEmpty) {
      ShowToastDialog.showToast("Please select a ride");
      return;
    }

    LatLng? sourceLatLng = await controller.getCurrentLatLng();
    if (sourceLatLng == null) {
      ShowToastDialog.showToast("Unable to get location");
      return;
    }

    final destinationLatLng = await controller.getLatLngFromAddress(
      controller.destinationLocationController.value.text,
    );
    String orderId = Constant.getUuid();
    OrderModel order = OrderModel();
    order.id = orderId;
    controller.orderId.value = orderId;
    debugPrint('orderId is $orderId');
    order.userId = FireStoreUtils.getCurrentUid();
    order.sourceLocationName = controller.sourceLocationController.value.text;
    order.destinationLocationName =
        controller.destinationLocationController.value.text;
    order.sourceLocationLAtLng = LocationLatLng(
      latitude: sourceLatLng.latitude,
      longitude: sourceLatLng.longitude,
    );
    order.destinationLocationLAtLng = destinationLatLng != null
        ? LocationLatLng(
            latitude: destinationLatLng.latitude,
            longitude: destinationLatLng.longitude,
          )
        : null;
    order.distance = "10";
    order.distanceType = Constant.distanceType;
    order.offerRate = controller.price.value.toStringAsFixed(0);
    order.serviceId = controller.selectedServicesType.value.id;
    order.createdDate = Timestamp.now();
    order.status = Constant.ridePlaced;
    order.paymentType = controller.selectedPaymentMethod.value;

    order.paymentStatus = false;
    order.service = controller.selectedServicesType.value;
    order.adminCommission = Constant.adminCommission;
    order.otp = Constant.getReferralCode();
    order.taxList = Constant.taxList;

    await FireStoreUtils.setOrder(order)
        .then((value) {
          ShowToastDialog.showToast("Ride placed successfully");
          EasyLoading.dismiss();
          setState(() {
            isLoading = false;
          });

          // controller.sourceLocationController.value.clear();
          // controller.destinationLocationController.value.clear();
          widget.pageController.animateToPage(
            2,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        })
        .catchError((error) {
          ShowToastDialog.showToast("Failed to place ride");
        });
    setState(() {
      isLoading = false;
    });
  }

  void showPaymentMethodSheet(BuildContext context) {
    final controller = Get.put(MainScreenController());

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Select Payment Method",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ...paymentOptions.map(
                (option) => ListTile(
                  leading: Image.asset(option['icon']!, height: 30, width: 30),
                  title: Text(option['label']!),
                  trailing: Obx(
                    () => Radio<String>(
                      value: option['label']!,
                      groupValue: controller.selectedPaymentMethod.value,
                      onChanged: (val) {
                        controller.selectedPaymentMethod.value = val!;

                        Navigator.pop(context);
                      },
                    ),
                  ),
                  onTap: () {
                    controller.selectedPaymentMethod.value = option['label']!;
                    controller.selectedPaymentMethodIcon.value =
                        option['icon']!;
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void showSafetyOptionsSheet(BuildContext context) {
    final controller = Get.put(MainScreenController());

    final safetyOptions = [
      'Child Safety',
      'More than 1 seat',
      'Seat Belt',
      'Prefer Front Row',
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Select Safety Preferences",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ...safetyOptions.map(
                (option) => Obx(
                  () => CheckboxListTile(
                    title: Text(
                      option,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: controller.selectedSafetyOptions.contains(option),
                    onChanged: (bool? value) {
                      if (value == true) {
                        controller.selectedSafetyOptions.add(option);
                      } else {
                        controller.selectedSafetyOptions.remove(option);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AppButton(onPressed: () => Navigator.pop(context), text: 'Close'),
            ],
          ),
        );
      },
    );
  }
}
