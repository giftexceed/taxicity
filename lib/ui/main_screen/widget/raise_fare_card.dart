import 'package:taxicity/controller/main_screen_controller.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/widget/app_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/widget/core_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/model/order/location_lat_lng.dart';
import 'package:taxicity/model/order_model.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RaiseFareCard extends StatefulWidget {
  final PageController pageController;

  const RaiseFareCard({super.key, required this.pageController});

  @override
  State<RaiseFareCard> createState() => _RaiseFareCardState();
}

class _RaiseFareCardState extends State<RaiseFareCard> {
  final controller = Get.put(MainScreenController());
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final color = Globals.getColor();
    final colorInvert = Globals.getInvertedColor();
    return Obx(
      () => Card(
        color: colorInvert,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 7, horizontal: 20),
                    decoration: BoxDecoration(
                      color: AppColors.gray,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: GestureDetector(
                      child: Text(
                        '-100',
                        style: TextStyle(
                          color: AppColors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () {
                        controller.adjustPrice(false);
                        controller.isPriceChanged.value = true;
                      },
                    ),
                  ),
                  Text(
                    'NGN${controller.price.value.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 25,
                      color: color,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 7, horizontal: 20),
                    decoration: BoxDecoration(
                      color: AppColors.gray,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: GestureDetector(
                      child: Text(
                        '+100',
                        style: TextStyle(
                          color: AppColors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () {
                        controller.adjustPrice(true);
                        controller.isPriceChanged.value = true;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              AppButton(
                isLoading: isLoading,
                text: 'Raise fare',
                onPressed: controller.isPriceChanged.value
                    ? () {
                        _findDriver(controller: controller);
                      }
                    : () {},
                color: controller.isPriceChanged.value
                    ? AppColors.primary
                    : AppColors.gray,
                textColor: controller.isPriceChanged.value
                    ? AppColors.white
                    : AppColors.grey,
              ),
            ],
          ),
        ),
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
          setState(() {
            isLoading = false;
          });
          ShowToastDialog.showToast("Failed to place ride");
        });
  }
}
