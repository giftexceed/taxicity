import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/constant/send_notification.dart';
import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/controller/home_controller.dart';
import 'package:taxicity/model/order_model.dart';
import 'package:taxicity/model/service_model.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/button_them.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dash/flutter_dash.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../interCity/intercity_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _mapStyle;

  void initstate() {
    super.initState();
    rootBundle.loadString('assets/txt/map_style.txt').then((string) {
      _mapStyle = string;
    });
  }

  // Declare a RxBool variable to track button state
  bool isIncrementClicked = false;
  int initialAmount = 0;

  GoogleMapController? myMapController;

  @override
  Widget build(BuildContext context) {
    final color = Globals.getColor();

    return GetX<HomeController>(
      init: HomeController(),
      builder: (controller) {
        return Scaffold(
          bottomSheet: Container(
            decoration: const BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: color == AppColors.white
                    ? AppColors.primary
                    : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(0),
                  bottomLeft: Radius.circular(0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.grey2.withValues(alpha: 0.2),
                    spreadRadius: 2,
                    blurRadius: 7,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              height: Responsive.height(46, context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: 5),
                      SizedBox(
                        height: Responsive.height(12, context),
                        width: Responsive.height(100, context),
                        child: ListView.builder(
                          itemCount: controller.serviceList.length,
                          scrollDirection: Axis.horizontal,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            ServiceModel serviceModel =
                                controller.serviceList[index];
                            return Obx(
                              () => InkWell(
                                onTap: () {
                                  controller.selectedType.value = serviceModel;
                                  controller.calculateAmount();
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(15.0),
                                  child: Container(
                                    width: Responsive.width(40, context),
                                    decoration: BoxDecoration(
                                      color:
                                          controller.selectedType.value ==
                                              serviceModel
                                          ? color == AppColors.white
                                                ? AppColors.newPrimary
                                                      .withValues(alpha: 0.5)
                                                : AppColors.newPrimary
                                                      .withValues(alpha: 0.7)
                                          : color == AppColors.white
                                          ? AppColors.darkService
                                          : AppColors.lightGray,
                                      borderRadius: const BorderRadius.all(
                                        Radius.circular(10),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.all(
                                                  Radius.circular(0),
                                                ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(0.1),
                                            child: CachedNetworkImage(
                                              imageUrl: serviceModel.image
                                                  .toString(),
                                              fit: BoxFit.contain,
                                              height: Responsive.height(
                                                5,
                                                context,
                                              ),
                                              width: Responsive.width(
                                                17,
                                                context,
                                              ),
                                              placeholder: (context, url) =>
                                                  Constant.loader(),
                                              errorWidget:
                                                  (
                                                    context,
                                                    url,
                                                    error,
                                                  ) => Image.network(
                                                    Constant.userPlaceHolder,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 0),
                                        Text(
                                          serviceModel.title.toString(),
                                          style: GoogleFonts.poppins(
                                            color:
                                                controller.selectedType.value ==
                                                    serviceModel
                                                ? color == AppColors.white
                                                      ? Colors.white
                                                      : Colors.white
                                                : color == AppColors.white
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Row(
                        children: [
                          Column(
                            children: [
                              SvgPicture.asset(
                                color == AppColors.white
                                    ? 'assets/icons/ic_source_dark.svg'
                                    : 'assets/icons/ic_source.svg',
                                width: 13,
                              ),
                              Dash(
                                direction: Axis.vertical,
                                length: Responsive.height(6, context),
                                dashLength: 12,
                                dashColor: AppColors.dottedDivider,
                              ),
                              SvgPicture.asset(
                                color == AppColors.white
                                    ? 'assets/icons/ic_destination_dark.svg'
                                    : 'assets/icons/ic_destination.svg',
                                width: 18,
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Obx(() {
                        bool canAdjustAmount =
                            controller.selectedType.value.offerRate == true &&
                            controller.sourceLocationLAtLng.value.latitude !=
                                null &&
                            controller
                                    .destinationLocationLAtLng
                                    .value
                                    .latitude !=
                                null;

                        int amount = int.tryParse(controller.amount.value) ?? 0;

                        if (initialAmount == 0) {
                          initialAmount =
                              amount; // Set initialAmount to the value from the controller
                        }

                        void handleIncrement() {
                          controller.adjustAmount(true);
                          isIncrementClicked = true;
                        }

                        void handleDecrement() {
                          if (isIncrementClicked && amount > initialAmount) {
                            controller.adjustAmount(false);
                          }
                        }

                        return canAdjustAmount
                            ? Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      handleDecrement();
                                    },
                                    child: priceAdjust(
                                      Icons.remove,
                                      color == AppColors.white,
                                    ),
                                  ),
                                  Text(
                                    Constant.amountShow(
                                      amount: controller.amount.value,
                                    ),
                                    style: TextStyle(fontSize: 22),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      handleIncrement();
                                      isIncrementClicked =
                                          false; // Reset the increment flag to false
                                    },
                                    child: priceAdjust(
                                      Icons.add,
                                      color == AppColors.white,
                                    ),
                                  ),
                                ],
                              )
                            : SizedBox.shrink();
                      }),
                      const SizedBox(height: 1),
                      // Visibility(
                      //   visible:
                      //       controller.selectedType.value.offerRate == true,
                      //   child: TextFieldThem.buildTextFiledWithPrefixIcon(
                      //     context,
                      //     hintText: "Offer your fare".tr,
                      //     controller:
                      //         controller.offerYourRateController.value,
                      //     prefix: Padding(
                      //       padding: const EdgeInsets.only(right: 10),
                      //       child: Text(''),
                      //       // Constant.currencyModel?.symbol.toString() ?? ''
                      //     ),
                      //   ),
                      // ),
                      const SizedBox(height: 1),
                      InkWell(
                        onTap: () {
                          paymentMethodDialog(context, controller);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            // borderRadius:
                            //     const BorderRadius.all(Radius.circular(4)),
                            border: Border(
                              bottom: BorderSide(
                                width: 1.0,
                                color: AppColors.grey2.withValues(alpha: 0.5),
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/icons/ic_payment.svg',
                                  width: 20,
                                  color: color == AppColors.white
                                      ? AppColors.white
                                      : AppColors.subTitleColor,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    (controller
                                            .selectedPaymentMethod
                                            .value
                                            .isNotEmpty)
                                        ? controller.selectedPaymentMethod.value
                                        : "Select Payment type".tr,
                                    style: GoogleFonts.poppins(
                                      color: color == AppColors.white
                                          ? AppColors.white
                                          : AppColors.subTitleColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down_outlined),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 30),
                        child: ButtonThem.buildButton(
                          context,

                          ///find driver button
                          title: "Find Driver".tr,
                          btnWidthRatio: Responsive.width(100, context),
                          onPress: () async {
                            if (controller
                                .selectedPaymentMethod
                                .value
                                .isEmpty) {
                              ShowToastDialog.showToast(
                                "Please select Payment Method".tr,
                              );
                            } else if (controller
                                .sourceLocationController
                                .value
                                .text
                                .isEmpty) {
                              ShowToastDialog.showToast(
                                "Please select source location".tr,
                              );
                            } else if (controller
                                .destinationLocationController
                                .value
                                .text
                                .isEmpty) {
                              ShowToastDialog.showToast(
                                "Please select destination location".tr,
                              );
                            } else if (double.parse(
                                  controller.distance.value,
                                ) <=
                                2) {
                              ShowToastDialog.showToast(
                                "Please select more than two ${Constant.distanceType} location"
                                    .tr,
                              );
                            } else if (controller
                                        .selectedType
                                        .value
                                        .offerRate ==
                                    true &&
                                controller
                                    .offerYourRateController
                                    .value
                                    .text
                                    .isEmpty) {
                              ShowToastDialog.showToast(
                                "Please Enter offer rate".tr,
                              );
                            } else {
                              // ShowToastDialog.showLoader("Please wait");
                              OrderModel orderModel = OrderModel();
                              orderModel.id = Constant.getUuid();
                              orderModel.userId =
                                  FireStoreUtils.getCurrentUid();
                              orderModel.sourceLocationName = controller
                                  .sourceLocationController
                                  .value
                                  .text;
                              orderModel.destinationLocationName = controller
                                  .destinationLocationController
                                  .value
                                  .text;
                              orderModel.sourceLocationLAtLng =
                                  controller.sourceLocationLAtLng.value;
                              orderModel.destinationLocationLAtLng =
                                  controller.destinationLocationLAtLng.value;
                              orderModel.distance = controller.distance.value;
                              orderModel.distanceType = Constant.distanceType;
                              orderModel.offerRate =
                                  controller.selectedType.value.offerRate ==
                                      true
                                  ? controller
                                        .offerYourRateController
                                        .value
                                        .text
                                  : controller.amount.value;
                              orderModel.serviceId =
                                  controller.selectedType.value.id;

                              orderModel.createdDate = Timestamp.now();
                              orderModel.status = Constant.ridePlaced;
                              orderModel.paymentType =
                                  controller.selectedPaymentMethod.value;
                              orderModel.paymentStatus = false;
                              orderModel.service =
                                  controller.selectedType.value;
                              orderModel.adminCommission =
                                  Constant.adminCommission;
                              orderModel.otp = Constant.getReferralCode();
                              orderModel.taxList = Constant.taxList;

                              // FireStoreUtils().startStream();
                              FireStoreUtils().sendOrderData(orderModel).listen((
                                event,
                              ) {
                                event.forEach((element) async {
                                  if (element.fcmToken != null) {
                                    Map<String, dynamic> playLoad =
                                        <String, dynamic>{
                                          "type": "city_order",
                                          "orderId": orderModel.id,
                                        };
                                    await SendNotification.sendOneNotification(
                                      token: element.fcmToken.toString(),
                                      title: 'New Ride Available'.tr,
                                      body:
                                          'A taxicity has placed an ride near your location.'
                                              .tr,
                                      payload: playLoad,
                                    );
                                  }
                                });
                                FireStoreUtils().closeStream();
                              });
                              await FireStoreUtils.setOrder(orderModel).then((
                                value,
                              ) {
                                ShowToastDialog.showToast(
                                  "Ride Placed successfully".tr,
                                );
                                controller.dashboardController
                                    .selectedDrawerIndex(2);
                                ShowToastDialog.closeLoader();
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
          backgroundColor: AppColors.primary,
          body: controller.isLoading.value
              ? Constant.loader()
              : SafeArea(
                  child: Container(
                    color: Colors.white,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            height: Responsive.height(50, context),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              // borderRadius: const BorderRadius.only(
                              //     topLeft: Radius.circular(25),
                              //     topRight: Radius.circular(25)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 5,
                                horizontal: 2,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.only(top: 0),
                                child: Stack(
                                  // crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(0),
                                        child: SizedBox(
                                          width: double.infinity,
                                          // height: 350,
                                          child: GoogleMap(
                                            // mapType: MapType.terrain,
                                            myLocationEnabled: true,
                                            myLocationButtonEnabled: true,
                                            // mapType: MapType.terrain,
                                            zoomControlsEnabled: false,
                                            padding: const EdgeInsets.only(
                                              top: 300.0,
                                            ),
                                            initialCameraPosition:
                                                CameraPosition(
                                                  zoom: 45,
                                                  target: LatLng(
                                                    Constant.currentLocation !=
                                                            null
                                                        ? Constant
                                                              .currentLocation!
                                                              .latitude
                                                        : 49.0820,
                                                    Constant.currentLocation !=
                                                            null
                                                        ? Constant
                                                              .currentLocation!
                                                              .longitude
                                                        : 8.6753,
                                                  ),
                                                ),
                                            // initialCameraPosition:_kGooglePlex,
                                            // target: LatLng(Constant.currentLocation != null ? Constant.currentLocation!.latitude! : 45.521563, Constant.currentLocation != null ? Constant.currentLocation!.longitude! : -122.677433),
                                            onMapCreated:
                                                (
                                                  GoogleMapController
                                                  controller,
                                                ) {
                                                  myMapController = controller;
                                                  myMapController!.setMapStyle(
                                                    _mapStyle,
                                                  );
                                                },
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 0,
                                      left: 0,
                                      child: Obx(
                                        () =>
                                            controller
                                                        .sourceLocationLAtLng
                                                        .value
                                                        .latitude !=
                                                    null &&
                                                controller
                                                        .destinationLocationLAtLng
                                                        .value
                                                        .latitude !=
                                                    null
                                            ? SizedBox(
                                                width: Responsive.width(
                                                  100,
                                                  context,
                                                ),
                                                child: Center(
                                                  child: SizedBox(
                                                    width: 300,
                                                    child: Column(
                                                      children: [
                                                        const SizedBox(
                                                          height: 1,
                                                        ),
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 14,
                                                                vertical: 5,
                                                              ),
                                                          child: Container(
                                                            width:
                                                                Responsive.width(
                                                                  200,
                                                                  context,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  color ==
                                                                      AppColors
                                                                          .white
                                                                  ? AppColors
                                                                        .black
                                                                        .withValues(
                                                                          alpha:
                                                                              .3,
                                                                        )
                                                                  : AppColors
                                                                        .newPrimary
                                                                        .withValues(
                                                                          alpha:
                                                                              .3,
                                                                        ),
                                                              borderRadius:
                                                                  BorderRadius.all(
                                                                    Radius.circular(
                                                                      12,
                                                                    ),
                                                                  ),
                                                            ),
                                                            child: Padding(
                                                              padding:
                                                                  const EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        10,
                                                                    vertical:
                                                                        10,
                                                                  ),
                                                              child: Center(
                                                                child:
                                                                    controller
                                                                            .selectedType
                                                                            .value
                                                                            .offerRate ==
                                                                        true
                                                                    ? RichText(
                                                                        text: TextSpan(
                                                                          text:
                                                                              'Recommended price ~ ${Constant.amountShow(amount: controller.amount.value)}. \nTravel time: ~ ${controller.duration}.  ${double.parse(controller.distance.value).toStringAsFixed(Constant.currencyModel!.decimalDigits!)} ${Constant.distanceType}'.tr,
                                                                          style: TextStyle(
                                                                            fontSize:
                                                                                18,
                                                                            fontWeight:
                                                                                FontWeight.bold,
                                                                            color:
                                                                                color ==
                                                                                    AppColors.white
                                                                                ? Colors.black
                                                                                : Colors.black,
                                                                          ),
                                                                        ),
                                                                      )
                                                                    : RichText(
                                                                        text: TextSpan(
                                                                          text:
                                                                              'Your Price is ${Constant.amountShow(amount: controller.amount.value)}. Approx time ${controller.duration}. Approx distance ${double.parse(controller.distance.value).toStringAsFixed(Constant.currencyModel!.decimalDigits!)} ${Constant.distanceType}'.tr,
                                                                          style: GoogleFonts.poppins(
                                                                            color:
                                                                                Colors.black,
                                                                          ),
                                                                        ),
                                                                      ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : Container(),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 10,
                                      left: 0,
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 10.0,
                                        ),
                                        child: SizedBox(
                                          width: Responsive.width(100, context),
                                          child: Center(
                                            child: Container(
                                              width: 300,
                                              decoration: BoxDecoration(
                                                color: color == AppColors.white
                                                    ? AppColors.black
                                                          .withValues(
                                                            alpha: 0.3,
                                                          )
                                                    : AppColors.newPrimary
                                                          .withValues(
                                                            alpha: 0.3,
                                                          ),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                      Radius.circular(10),
                                                    ),
                                              ),
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  8.0,
                                                ),
                                                child: InkWell(
                                                  onTap: () {
                                                    // Navigate to the SecondPage when the text is tapped
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            InterCityScreen(),
                                                      ),
                                                    );
                                                  },
                                                  child: Text(
                                                    'Traveling state to state ? Click here',
                                                    textAlign: TextAlign.center,
                                                    style: GoogleFonts.poppins(
                                                      color:
                                                          color ==
                                                              AppColors.white
                                                          ? Colors.white
                                                          : Colors.black,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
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
        );
      },
    );
  }

  paymentMethodDialog(BuildContext context, HomeController controller) {
    var color = Globals.getColor();
    return showModalBottomSheet(
      // backgroundColor: Theme.of(context).colorScheme.background,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(15),
          topLeft: Radius.circular(15),
        ),
      ),
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      builder: (context1) {
        return FractionallySizedBox(
          heightFactor: 0.9,
          child: StatefulBuilder(
            builder: (context1, setState) {
              return Obx(
                () => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 10,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () {
                                Get.back();
                              },
                              child: const Icon(Icons.arrow_back_ios),
                            ),
                            const Expanded(
                              child: Center(
                                child: Text("Select Payment Method"),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Visibility(
                                // visible: controller.paymentModel.value.cash?.enable == true ?? false,
                                child: Obx(
                                  () => Column(
                                    children: [
                                      const SizedBox(height: 10),
                                      InkWell(
                                        onTap: () {
                                          if (controller
                                                      .paymentModel
                                                      .value
                                                      .cash !=
                                                  null &&
                                              controller
                                                      .paymentModel
                                                      .value
                                                      .cash!
                                                      .name !=
                                                  null) {
                                            controller
                                                .selectedPaymentMethod
                                                .value = controller
                                                .paymentModel
                                                .value
                                                .cash!
                                                .name
                                                .toString();
                                          } else {
                                            print('object');
                                          }
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.all(
                                                  Radius.circular(10),
                                                ),
                                            border: Border.all(
                                              color:
                                                  (controller
                                                              .paymentModel
                                                              .value
                                                              .cash !=
                                                          null &&
                                                      controller
                                                              .paymentModel
                                                              .value
                                                              .cash!
                                                              .name !=
                                                          null &&
                                                      controller
                                                              .selectedPaymentMethod
                                                              .value ==
                                                          controller
                                                              .paymentModel
                                                              .value
                                                              .cash!
                                                              .name
                                                              .toString())
                                                  ? color == AppColors.white
                                                        ? AppColors
                                                              .darkModePrimary
                                                        : AppColors.primary
                                                  : AppColors.textFieldBorder,
                                              width: 1,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 10,
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  height: 40,
                                                  width: 80,
                                                  decoration:
                                                      const BoxDecoration(
                                                        color:
                                                            AppColors.lightGray,
                                                        borderRadius:
                                                            BorderRadius.all(
                                                              Radius.circular(
                                                                5,
                                                              ),
                                                            ),
                                                      ),
                                                  child: const Padding(
                                                    padding: EdgeInsets.all(
                                                      8.0,
                                                    ),
                                                    child: Icon(
                                                      Icons.money,
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    controller
                                                            .paymentModel
                                                            .value
                                                            .cash
                                                            ?.name
                                                            ?.toString() ??
                                                        '',
                                                    style:
                                                        GoogleFonts.poppins(),
                                                  ),
                                                ),
                                                Radio(
                                                  value:
                                                      (controller
                                                                  .paymentModel
                                                                  .value
                                                                  .cash !=
                                                              null &&
                                                          controller
                                                                  .paymentModel
                                                                  .value
                                                                  .cash!
                                                                  .name !=
                                                              null)
                                                      ? controller
                                                            .paymentModel
                                                            .value
                                                            .cash!
                                                            .name
                                                            .toString()
                                                      : '',
                                                  groupValue: controller
                                                      .selectedPaymentMethod
                                                      .value,
                                                  activeColor:
                                                      color == AppColors.white
                                                      ? AppColors
                                                            .darkModePrimary
                                                      : AppColors.primary,
                                                  onChanged: (value) {
                                                    controller
                                                        .selectedPaymentMethod
                                                        .value = controller
                                                        .paymentModel
                                                        .value
                                                        .cash!
                                                        .name
                                                        .toString();
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Visibility(
                                visible:
                                    (controller.paymentModel.value.wallet !=
                                        null &&
                                    controller
                                            .paymentModel
                                            .value
                                            .wallet!
                                            .enable ==
                                        true),
                                child: Obx(
                                  () => Column(
                                    children: [
                                      const SizedBox(height: 10),
                                      InkWell(
                                        onTap: () {
                                          controller
                                              .selectedPaymentMethod
                                              .value = controller
                                              .paymentModel
                                              .value
                                              .wallet!
                                              .name
                                              .toString();
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.all(
                                                  Radius.circular(10),
                                                ),
                                            border: Border.all(
                                              color:
                                                  controller
                                                          .selectedPaymentMethod
                                                          .value ==
                                                      controller
                                                          .paymentModel
                                                          .value
                                                          .wallet!
                                                          .name
                                                          .toString()
                                                  ? color == AppColors.white
                                                        ? AppColors
                                                              .darkModePrimary
                                                        : AppColors.primary
                                                  : AppColors.textFieldBorder,
                                              width: 1,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 10,
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  height: 40,
                                                  width: 80,
                                                  decoration:
                                                      const BoxDecoration(
                                                        color:
                                                            AppColors.lightGray,
                                                        borderRadius:
                                                            BorderRadius.all(
                                                              Radius.circular(
                                                                5,
                                                              ),
                                                            ),
                                                      ),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          8.0,
                                                        ),
                                                    child: SvgPicture.asset(
                                                      'assets/icons/ic_wallet.svg',
                                                      color: AppColors.primary,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    controller
                                                        .paymentModel
                                                        .value
                                                        .wallet!
                                                        .name
                                                        .toString(),
                                                    style:
                                                        GoogleFonts.poppins(),
                                                  ),
                                                ),
                                                Radio(
                                                  value: controller
                                                      .paymentModel
                                                      .value
                                                      .wallet!
                                                      .name
                                                      .toString(),
                                                  groupValue: controller
                                                      .selectedPaymentMethod
                                                      .value,
                                                  activeColor:
                                                      color == AppColors.white
                                                      ? AppColors
                                                            .darkModePrimary
                                                      : AppColors.primary,
                                                  onChanged: (value) {
                                                    controller
                                                        .selectedPaymentMethod
                                                        .value = controller
                                                        .paymentModel
                                                        .value
                                                        .wallet!
                                                        .name
                                                        .toString();
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Visibility(
                                visible:
                                    (controller.paymentModel.value.strip !=
                                        null &&
                                    controller
                                            .paymentModel
                                            .value
                                            .strip!
                                            .enable ==
                                        true),
                                child: Obx(
                                  () => Column(
                                    children: [
                                      const SizedBox(height: 10),
                                      InkWell(
                                        onTap: () {
                                          controller
                                              .selectedPaymentMethod
                                              .value = controller
                                              .paymentModel
                                              .value
                                              .strip!
                                              .name
                                              .toString();
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                const BorderRadius.all(
                                                  Radius.circular(10),
                                                ),
                                            border: Border.all(
                                              color:
                                                  controller
                                                          .selectedPaymentMethod
                                                          .value ==
                                                      controller
                                                          .paymentModel
                                                          .value
                                                          .strip!
                                                          .name
                                                          .toString()
                                                  ? color == AppColors.white
                                                        ? AppColors
                                                              .darkModePrimary
                                                        : AppColors.primary
                                                  : AppColors.textFieldBorder,
                                              width: 1,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 10,
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  height: 40,
                                                  width: 80,
                                                  decoration:
                                                      const BoxDecoration(
                                                        color:
                                                            AppColors.lightGray,
                                                        borderRadius:
                                                            BorderRadius.all(
                                                              Radius.circular(
                                                                5,
                                                              ),
                                                            ),
                                                      ),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          8.0,
                                                        ),
                                                    child: Image.asset(
                                                      'assets/images/stripe.png',
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Text(
                                                    controller
                                                        .paymentModel
                                                        .value
                                                        .strip!
                                                        .name
                                                        .toString(),
                                                    style:
                                                        GoogleFonts.poppins(),
                                                  ),
                                                ),
                                                Radio(
                                                  value: controller
                                                      .paymentModel
                                                      .value
                                                      .strip!
                                                      .name
                                                      .toString(),
                                                  groupValue: controller
                                                      .selectedPaymentMethod
                                                      .value,
                                                  activeColor:
                                                      color == AppColors.white
                                                      ? AppColors
                                                            .darkModePrimary
                                                      : AppColors.primary,
                                                  onChanged: (value) {
                                                    controller
                                                        .selectedPaymentMethod
                                                        .value = controller
                                                        .paymentModel
                                                        .value
                                                        .strip!
                                                        .name
                                                        .toString();
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Visibility(
                                visible:
                                    (controller.paymentModel.value.paypal !=
                                        null &&
                                    controller
                                            .paymentModel
                                            .value
                                            .paypal!
                                            .enable ==
                                        true),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 10),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller
                                                .paymentModel
                                                .value
                                                .paypal!
                                                .name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(10),
                                          ),
                                          border: Border.all(
                                            color:
                                                (controller
                                                            .paymentModel
                                                            .value
                                                            .paypal !=
                                                        null &&
                                                    controller
                                                            .paymentModel
                                                            .value
                                                            .paypal!
                                                            .name !=
                                                        null &&
                                                    controller
                                                            .selectedPaymentMethod
                                                            .value ==
                                                        controller
                                                            .paymentModel
                                                            .value
                                                            .paypal!
                                                            .name
                                                            .toString())
                                                ? color == AppColors.white
                                                      ? AppColors
                                                            .darkModePrimary
                                                      : AppColors.primary
                                                : AppColors.textFieldBorder,
                                            width: 1,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.lightGray,
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(5),
                                                      ),
                                                ),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                    8.0,
                                                  ),
                                                  child: Image.asset(
                                                    'assets/images/paypal.png',
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  (controller
                                                          .paymentModel
                                                          .value
                                                          .paypal
                                                          ?.name
                                                          ?.toString()) ??
                                                      '',
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value:
                                                    controller
                                                        .paymentModel
                                                        .value
                                                        .paypal
                                                        ?.name
                                                        .toString() ??
                                                    '',
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor:
                                                    color == AppColors.white
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                      .selectedPaymentMethod
                                                      .value = controller
                                                      .paymentModel
                                                      .value
                                                      .paypal!
                                                      .name
                                                      .toString();
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible:
                                    (controller.paymentModel.value.payStack !=
                                        null &&
                                    controller
                                            .paymentModel
                                            .value
                                            .payStack!
                                            .enable ==
                                        true),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 10),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller
                                                .paymentModel
                                                .value
                                                .payStack!
                                                .name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(10),
                                          ),
                                          border: Border.all(
                                            color:
                                                (controller
                                                            .paymentModel
                                                            .value
                                                            .payStack !=
                                                        null &&
                                                    controller
                                                            .paymentModel
                                                            .value
                                                            .payStack!
                                                            .name !=
                                                        null &&
                                                    controller
                                                            .selectedPaymentMethod
                                                            .value ==
                                                        controller
                                                            .paymentModel
                                                            .value
                                                            .payStack!
                                                            .name
                                                            .toString())
                                                ? color == AppColors.white
                                                      ? AppColors
                                                            .darkModePrimary
                                                      : AppColors.primary
                                                : AppColors.textFieldBorder,
                                            width: 1,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.lightGray,
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(5),
                                                      ),
                                                ),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                    8.0,
                                                  ),
                                                  child: Image.asset(
                                                    'assets/images/paystack.png',
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  (controller
                                                          .paymentModel
                                                          .value
                                                          .payStack
                                                          ?.name
                                                          ?.toString()) ??
                                                      '',
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value:
                                                    controller
                                                        .paymentModel
                                                        .value
                                                        .payStack
                                                        ?.name
                                                        ?.toString() ??
                                                    '',
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor:
                                                    color == AppColors.white
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                      .selectedPaymentMethod
                                                      .value = controller
                                                      .paymentModel
                                                      .value
                                                      .payStack!
                                                      .name
                                                      .toString();
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible:
                                    (controller
                                            .paymentModel
                                            .value
                                            .mercadoPago !=
                                        null &&
                                    controller
                                            .paymentModel
                                            .value
                                            .mercadoPago!
                                            .enable ==
                                        true),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 10),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller
                                                .paymentModel
                                                .value
                                                .mercadoPago!
                                                .name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(10),
                                          ),
                                          border: Border.all(
                                            color:
                                                (controller
                                                            .paymentModel
                                                            .value
                                                            .mercadoPago !=
                                                        null &&
                                                    controller
                                                            .paymentModel
                                                            .value
                                                            .mercadoPago!
                                                            .name !=
                                                        null &&
                                                    controller
                                                            .selectedPaymentMethod
                                                            .value ==
                                                        controller
                                                            .paymentModel
                                                            .value
                                                            .mercadoPago!
                                                            .name
                                                            .toString())
                                                ? color == AppColors.white
                                                      ? AppColors
                                                            .darkModePrimary
                                                      : AppColors.primary
                                                : AppColors.textFieldBorder,
                                            width: 1,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.lightGray,
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(5),
                                                      ),
                                                ),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                    8.0,
                                                  ),
                                                  child: Image.asset(
                                                    'assets/images/mercadopago.png',
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  (controller
                                                          .paymentModel
                                                          .value
                                                          .mercadoPago
                                                          ?.name
                                                          ?.toString()) ??
                                                      '',
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value:
                                                    controller
                                                        .paymentModel
                                                        .value
                                                        .mercadoPago
                                                        ?.name
                                                        ?.toString() ??
                                                    '',
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor:
                                                    color == AppColors.white
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                      .selectedPaymentMethod
                                                      .value = controller
                                                      .paymentModel
                                                      .value
                                                      .mercadoPago!
                                                      .name
                                                      .toString();
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible:
                                    (controller
                                            .paymentModel
                                            .value
                                            .flutterWave !=
                                        null &&
                                    controller
                                            .paymentModel
                                            .value
                                            .flutterWave!
                                            .enable ==
                                        true),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 10),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller
                                                .paymentModel
                                                .value
                                                .flutterWave!
                                                .name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(10),
                                          ),
                                          border: Border.all(
                                            color:
                                                (controller
                                                            .paymentModel
                                                            .value
                                                            .flutterWave !=
                                                        null &&
                                                    controller
                                                            .paymentModel
                                                            .value
                                                            .flutterWave!
                                                            .name !=
                                                        null &&
                                                    controller
                                                            .selectedPaymentMethod
                                                            .value ==
                                                        controller
                                                            .paymentModel
                                                            .value
                                                            .flutterWave!
                                                            .name
                                                            .toString())
                                                ? color == AppColors.white
                                                      ? AppColors
                                                            .darkModePrimary
                                                      : AppColors.primary
                                                : AppColors.textFieldBorder,
                                            width: 1,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.lightGray,
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(5),
                                                      ),
                                                ),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                    8.0,
                                                  ),
                                                  child: Image.asset(
                                                    'assets/images/flutterwave.png',
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  controller
                                                          .paymentModel
                                                          .value
                                                          .flutterWave
                                                          ?.name
                                                          ?.toString() ??
                                                      '',
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value:
                                                    (controller
                                                                .paymentModel
                                                                .value
                                                                .flutterWave !=
                                                            null &&
                                                        controller
                                                                .paymentModel
                                                                .value
                                                                .flutterWave!
                                                                .name !=
                                                            null)
                                                    ? controller
                                                          .paymentModel
                                                          .value
                                                          .flutterWave!
                                                          .name
                                                          .toString()
                                                    : '',
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor:
                                                    color == AppColors.white
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                      .selectedPaymentMethod
                                                      .value = controller
                                                      .paymentModel
                                                      .value
                                                      .flutterWave!
                                                      .name
                                                      .toString();
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible:
                                    (controller.paymentModel.value.payfast !=
                                        null &&
                                    controller
                                            .paymentModel
                                            .value
                                            .payfast!
                                            .enable ==
                                        true),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 10),
                                    InkWell(
                                      onTap: () {
                                        controller.selectedPaymentMethod.value =
                                            controller
                                                .paymentModel
                                                .value
                                                .payfast!
                                                .name
                                                .toString();
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(10),
                                          ),
                                          border: Border.all(
                                            color:
                                                (controller
                                                            .paymentModel
                                                            .value
                                                            .payfast !=
                                                        null &&
                                                    controller
                                                            .paymentModel
                                                            .value
                                                            .payfast!
                                                            .name !=
                                                        null &&
                                                    controller
                                                            .selectedPaymentMethod
                                                            .value ==
                                                        controller
                                                            .paymentModel
                                                            .value
                                                            .payfast!
                                                            .name
                                                            .toString())
                                                ? color == AppColors.white
                                                      ? AppColors
                                                            .darkModePrimary
                                                      : AppColors.primary
                                                : AppColors.textFieldBorder,
                                            width: 1,
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                height: 40,
                                                width: 80,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.lightGray,
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(5),
                                                      ),
                                                ),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                    8.0,
                                                  ),
                                                  child: Image.asset(
                                                    'assets/images/payfast.png',
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  controller
                                                          .paymentModel
                                                          .value
                                                          .payfast
                                                          ?.name
                                                          ?.toString() ??
                                                      '',
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value:
                                                    (controller
                                                                .paymentModel
                                                                .value
                                                                .payfast !=
                                                            null &&
                                                        controller
                                                                .paymentModel
                                                                .value
                                                                .payfast!
                                                                .name !=
                                                            null)
                                                    ? controller
                                                          .paymentModel
                                                          .value
                                                          .payfast!
                                                          .name
                                                          .toString()
                                                    : '',
                                                groupValue: controller
                                                    .selectedPaymentMethod
                                                    .value,
                                                activeColor:
                                                    color == AppColors.white
                                                    ? AppColors.darkModePrimary
                                                    : AppColors.primary,
                                                onChanged: (value) {
                                                  controller
                                                      .selectedPaymentMethod
                                                      .value = controller
                                                      .paymentModel
                                                      .value
                                                      .payfast!
                                                      .name
                                                      .toString();
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ButtonThem.buildButton(
                        context,
                        title: "Pay",
                        onPress: () async {
                          Get.back();
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class PriceAdjust extends StatelessWidget {
  const PriceAdjust(this.icondata, this.theme, {super.key});

  final IconData icondata;
  final bool theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: theme ? AppColors.black : Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: theme
                ? AppColors.white.withValues(alpha: 0.2)
                : AppColors.grey2.withValues(alpha: 0.2),
            spreadRadius: 2,
            blurRadius: 7,
            offset: Offset(0, 0),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Icon(icondata, size: 30),
      ),
    );
  }
}
