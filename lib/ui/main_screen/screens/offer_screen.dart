import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/model/order/location_lat_lng.dart';
import 'package:taxicity/model/order_model.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/ui/main_screen/widget/search_dialogue.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:taxicity/widget/app_button.dart';
import 'package:taxicity/widget/core_utils.dart';
import 'package:flutter/material.dart';
import 'package:taxicity/controller/main_screen_controller.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class OfferFareScreen extends StatefulWidget {
  final PageController pageController;
  const OfferFareScreen({super.key, required this.pageController});

  @override
  State<OfferFareScreen> createState() => _OfferFareScreenState();
}

class _OfferFareScreenState extends State<OfferFareScreen> {
  bool autoAccept = false;
  final controller = Get.put(MainScreenController());
  final paymentOptions = [
    {'label': 'Cash', 'icon': 'assets/icons/money.png'},
    {'label': 'Bank Transfer', 'icon': 'assets/icons/phone.png'},
    {'label': 'Wallet', 'icon': 'assets/icons/wallet-filled.png'},
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 20),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Icon(Icons.close, size: 30),
                  ),
                  const Text(
                    'Offer your fare',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 12),
                ],
              ),

              const SizedBox(height: 12),

              // Fare section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You can change the recommended fare',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    return RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'NGN',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: controller.price.value.toStringAsFixed(0),
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),

              const SizedBox(height: 20),

              // Payment option
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Image.asset(
                  controller.selectedPaymentMethodIcon.value,
                  width: 24,
                  height: 24,
                ),
                title: Text(
                  controller.selectedPaymentMethod.value,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  showPaymentMethodSheet(context);
                },
              ),

              const Divider(height: 30),

              // Auto accept switch
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.send, color: Colors.black),
                title: const Text(
                  'Automatically accept the nearest driver for NGN2,500',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                ),
                trailing: Switch(
                  activeColor: AppColors.primary,
                  activeTrackColor: AppColors.primary.withValues(alpha: .5),
                  inactiveThumbColor: Colors.grey,
                  inactiveTrackColor: Colors.grey.withValues(alpha: .5),
                  value: autoAccept,
                  onChanged: (val) => setState(() => autoAccept = val),
                ),
              ),

              const Divider(height: 30),

              // Location section
              GestureDetector(
                onTap: () {
                  controller.destinationLocationController.value.text = '';
                  CoreUtils.navigateContext(
                    context,
                    SearchDialog(
                      onContinue: () {
                        widget.pageController.animateToPage(
                          1,
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      },
                    ),
                  );
                },
                child: Column(
                  children: [
                    _LocationTile(
                      color: Colors.green,
                      title: controller.sourceLocationController.value.text,
                      tag: 'Entrance',
                    ),
                    const SizedBox(height: 10),
                    _LocationTile(
                      color: Colors.red,
                      title:
                          controller.destinationLocationController.value.text,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: AppButton(
                    onPressed: _findDriver,
                    text: 'Find Driver',
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _findDriver() async {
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

    OrderModel order = OrderModel();
    order.id = Constant.getUuid();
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
        })
        .catchError((error) {
          ShowToastDialog.showToast("Failed to place ride");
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
}

// Reusable location tile
class _LocationTile extends StatelessWidget {
  final Color color;
  final String title;
  final String? tag;

  const _LocationTile({required this.color, required this.title, this.tag});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.circle, size: 18, color: color),
      title: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      ),
      trailing: tag != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(tag!, style: const TextStyle(fontSize: 12)),
            )
          : null,
    );
  }
}
