import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/collection_name.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/model/driver_user_model.dart';
import 'package:taxicity/model/order_model.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/button_them.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:taxicity/ui/chat_screen/chat_screen.dart';
import 'package:taxicity/ui/orders/complete_order_screen.dart';
import 'package:taxicity/ui/orders/live_tracking_screen.dart';
import 'package:taxicity/ui/orders/order_details_screen.dart';
import 'package:taxicity/ui/orders/payment_order_screen.dart';
import 'package:taxicity/ui/review/review_screen.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:taxicity/widget/driver_view.dart';
import 'package:taxicity/widget/location_view.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var colors = Globals.getInvertedColor();

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: Responsive.width(10, context),
              width: Responsive.width(100, context),
              color: AppColors.primary,
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: colors,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: DefaultTabController(
                      length: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TabBar(
                            labelColor: colors,
                            indicatorColor: AppColors.primary,
                            dividerColor: AppColors.primary,
                            tabs: [
                              Tab(
                                child: Text(
                                  "Active Rides".tr,
                                  textAlign: TextAlign.center,
                                  style: bodyMedium(context),
                                ),
                              ),
                              Tab(
                                child: Text(
                                  "Completed Rides".tr,
                                  textAlign: TextAlign.center,
                                  style: bodyMedium(context),
                                ),
                              ),
                              Tab(
                                child: Text(
                                  "Canceled Rides".tr,
                                  textAlign: TextAlign.center,
                                  style: bodyMedium(context),
                                ),
                              ),
                            ],
                          ),
                          Expanded(
                            child: TabBarView(
                              children: [
                                StreamBuilder<QuerySnapshot>(
                                  stream: FirebaseFirestore.instance
                                      .collection(CollectionName.orders)
                                      .where(
                                        "userId",
                                        isEqualTo:
                                            FireStoreUtils.getCurrentUid(),
                                      )
                                      .where(
                                        "status",
                                        whereIn: [
                                          Constant.ridePlaced,
                                          Constant.rideInProgress,
                                          Constant.rideComplete,
                                          Constant.rideActive,
                                        ],
                                      )
                                      .where("paymentStatus", isEqualTo: false)
                                      .orderBy("createdDate", descending: true)
                                      .snapshots(),
                                  builder:
                                      (
                                        BuildContext context,
                                        AsyncSnapshot<QuerySnapshot> snapshot,
                                      ) {
                                        if (snapshot.hasError) {
                                          return Center(
                                            child: Text(
                                              'Something went wrong'.tr,
                                            ),
                                          );
                                        }
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return Constant.loader();
                                        }
                                        return snapshot.data!.docs.isEmpty
                                            ? Center(
                                                child: Text(
                                                  "No active rides found".tr,
                                                ),
                                              )
                                            : ListView.builder(
                                                itemCount:
                                                    snapshot.data!.docs.length,
                                                scrollDirection: Axis.vertical,
                                                shrinkWrap: true,
                                                itemBuilder: (context, index) {
                                                  OrderModel orderModel =
                                                      OrderModel.fromJson(
                                                        snapshot
                                                                .data!
                                                                .docs[index]
                                                                .data()
                                                            as Map<
                                                              String,
                                                              dynamic
                                                            >,
                                                      );
                                                  return InkWell(
                                                    onTap: () {
                                                      if (orderModel.status ==
                                                              Constant
                                                                  .rideActive ||
                                                          orderModel.status ==
                                                              Constant
                                                                  .rideInProgress) {
                                                        Get.to(
                                                          const LiveTrackingScreen(),
                                                          arguments: {
                                                            "orderModel":
                                                                orderModel,
                                                            "type":
                                                                "orderModel",
                                                          },
                                                        );
                                                      }
                                                    },
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            10,
                                                          ),
                                                      child: Container(
                                                        decoration: BoxDecoration(
                                                          color: colors,
                                                          borderRadius:
                                                              const BorderRadius.all(
                                                                Radius.circular(
                                                                  10,
                                                                ),
                                                              ),
                                                          border: Border.all(
                                                            color: colors,
                                                            width: 0.5,
                                                          ),
                                                          boxShadow:
                                                              colors ==
                                                                  AppColors
                                                                      .white
                                                              ? null
                                                              : [
                                                                  BoxShadow(
                                                                    color: Colors
                                                                        .grey
                                                                        .withValues(
                                                                          alpha:
                                                                              .10,
                                                                        ),
                                                                    blurRadius:
                                                                        5,
                                                                    offset: const Offset(
                                                                      0,
                                                                      4,
                                                                    ), // changes position of shadow
                                                                  ),
                                                                ],
                                                        ),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets.all(
                                                                12.0,
                                                              ),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              orderModel.status ==
                                                                          Constant
                                                                              .rideComplete ||
                                                                      orderModel
                                                                              .status ==
                                                                          Constant
                                                                              .rideActive
                                                                  ? const SizedBox()
                                                                  : Row(
                                                                      children: [
                                                                        Expanded(
                                                                          child: Text(
                                                                            orderModel.status.toString(),
                                                                            style: bodyLarge(
                                                                              context,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        Row(
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.center,
                                                                          children: [
                                                                            Text(
                                                                              Constant.currencyModel!.symbol.toString(),
                                                                              style: bodyLarge(
                                                                                context,
                                                                              ),
                                                                            ),
                                                                            const SizedBox(
                                                                              width: 5.0,
                                                                            ),
                                                                            Text(
                                                                              orderModel.status ==
                                                                                      Constant.ridePlaced
                                                                                  ? double.parse(
                                                                                      orderModel.offerRate.toString(),
                                                                                    ).toStringAsFixed(
                                                                                      Constant.currencyModel!.decimalDigits!,
                                                                                    )
                                                                                  : double.parse(
                                                                                      orderModel.finalRate.toString(),
                                                                                    ).toStringAsFixed(
                                                                                      Constant.currencyModel!.decimalDigits!,
                                                                                    ),
                                                                              style: bodyLarge(
                                                                                context,
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      ],
                                                                    ),
                                                              orderModel.status ==
                                                                          Constant
                                                                              .rideComplete ||
                                                                      orderModel
                                                                              .status ==
                                                                          Constant
                                                                              .rideActive
                                                                  ? Padding(
                                                                      padding: const EdgeInsets.symmetric(
                                                                        vertical:
                                                                            10,
                                                                      ),
                                                                      child: DriverView(
                                                                        driverId: orderModel
                                                                            .driverId
                                                                            .toString(),
                                                                        amount:
                                                                            orderModel.status ==
                                                                                Constant.ridePlaced
                                                                            ? double.parse(
                                                                                orderModel.offerRate.toString(),
                                                                              ).toStringAsFixed(
                                                                                Constant.currencyModel!.decimalDigits!,
                                                                              )
                                                                            : double.parse(
                                                                                orderModel.finalRate.toString(),
                                                                              ).toStringAsFixed(
                                                                                Constant.currencyModel!.decimalDigits!,
                                                                              ),
                                                                      ),
                                                                    )
                                                                  : Container(),
                                                              const SizedBox(
                                                                height: 10,
                                                              ),
                                                              LocationView(
                                                                sourceLocation:
                                                                    orderModel
                                                                        .sourceLocationName
                                                                        .toString(),
                                                                destinationLocation:
                                                                    orderModel
                                                                        .destinationLocationName
                                                                        .toString(),
                                                              ),
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets.symmetric(
                                                                      vertical:
                                                                          14,
                                                                    ),
                                                                child: Container(
                                                                  decoration: BoxDecoration(
                                                                    color:
                                                                        colors,
                                                                    borderRadius:
                                                                        const BorderRadius.all(
                                                                          Radius.circular(
                                                                            10,
                                                                          ),
                                                                        ),
                                                                  ),
                                                                  child: Padding(
                                                                    padding: const EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          10,
                                                                    ),
                                                                    child: Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .center,
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .center,
                                                                      children: [
                                                                        Expanded(
                                                                          child:
                                                                              orderModel.status ==
                                                                                      Constant.rideInProgress ||
                                                                                  orderModel.status ==
                                                                                      Constant.ridePlaced ||
                                                                                  orderModel.status ==
                                                                                      Constant.rideComplete
                                                                              ? Text(
                                                                                  orderModel.status.toString(),
                                                                                  style: bodyLarge(
                                                                                    context,
                                                                                  ),
                                                                                )
                                                                              : Row(
                                                                                  children: [
                                                                                    Text(
                                                                                      "OTP".tr,
                                                                                      style: bodyLarge(
                                                                                        context,
                                                                                      ),
                                                                                    ),
                                                                                    Text(
                                                                                      " : ${orderModel.otp}",
                                                                                      style: bodyLarge(
                                                                                        context,
                                                                                      ),
                                                                                    ),
                                                                                  ],
                                                                                ),
                                                                        ),
                                                                        Text(
                                                                          Constant().formatTimestamp(
                                                                            orderModel.createdDate,
                                                                          ),
                                                                          style: bodyLarge(
                                                                            context,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              Visibility(
                                                                visible:
                                                                    orderModel
                                                                        .status ==
                                                                    Constant
                                                                        .ridePlaced,
                                                                child: ButtonThem.buildButton(
                                                                  context,
                                                                  title:
                                                                      "View bids (${orderModel.acceptedDriverId != null ? orderModel.acceptedDriverId!.length.toString() : "0"})"
                                                                          .tr,
                                                                  btnHeight: 44,
                                                                  onPress: () async {
                                                                    Get.to(
                                                                      const OrderDetailsScreen(),
                                                                      arguments: {
                                                                        "orderModel":
                                                                            orderModel,
                                                                      },
                                                                    );
                                                                    // paymentMethodDialog(context, controller, orderModel);
                                                                  },
                                                                ),
                                                              ),
                                                              Visibility(
                                                                visible:
                                                                    orderModel
                                                                        .status !=
                                                                    Constant
                                                                        .ridePlaced,
                                                                child: Row(
                                                                  children: [
                                                                    Expanded(
                                                                      child: InkWell(
                                                                        onTap: () async {
                                                                          UserModel?
                                                                          taxicity = await FireStoreUtils.getUserProfile(
                                                                            orderModel.userId.toString(),
                                                                          );
                                                                          DriverUserModel?
                                                                          driver = await FireStoreUtils.getDriver(
                                                                            orderModel.driverId.toString(),
                                                                          );

                                                                          Get.to(
                                                                            ChatScreens(
                                                                              driverId: driver!.id,
                                                                              taxicityId: taxicity!.id,
                                                                              taxicityName: taxicity.fullName,
                                                                              taxicityProfileImage: taxicity.profilePic,
                                                                              driverName: driver.fullName,
                                                                              driverProfileImage: driver.profilePic,
                                                                              orderId: orderModel.id,
                                                                              token: driver.fcmToken,
                                                                            ),
                                                                          );
                                                                        },
                                                                        child: Container(
                                                                          height:
                                                                              44,
                                                                          decoration: BoxDecoration(
                                                                            color:
                                                                                AppColors.primary,
                                                                            borderRadius: BorderRadius.circular(
                                                                              5,
                                                                            ),
                                                                          ),
                                                                          child: Icon(
                                                                            Icons.chat,
                                                                            color:
                                                                                colors,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    const SizedBox(
                                                                      width: 10,
                                                                    ),
                                                                    Expanded(
                                                                      child: InkWell(
                                                                        onTap: () async {
                                                                          DriverUserModel?
                                                                          driver = await FireStoreUtils.getDriver(
                                                                            orderModel.driverId.toString(),
                                                                          );
                                                                          Constant.makePhoneCall(
                                                                            "${driver!.countryCode}${driver.phoneNumber}",
                                                                          );
                                                                        },
                                                                        child: Container(
                                                                          height:
                                                                              44,
                                                                          decoration: BoxDecoration(
                                                                            color:
                                                                                AppColors.primary,
                                                                            borderRadius: BorderRadius.circular(
                                                                              5,
                                                                            ),
                                                                          ),
                                                                          child: Icon(
                                                                            Icons.call,
                                                                            color:
                                                                                colors,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                height: 10,
                                                              ),
                                                              Visibility(
                                                                visible:
                                                                    orderModel
                                                                            .status ==
                                                                        Constant
                                                                            .rideComplete &&
                                                                    (orderModel.paymentStatus ==
                                                                            null ||
                                                                        orderModel.paymentStatus ==
                                                                            false),
                                                                child: ButtonThem.buildButton(
                                                                  context,
                                                                  title:
                                                                      "Pay".tr,
                                                                  btnHeight: 44,
                                                                  onPress: () async {
                                                                    Get.to(
                                                                      const PaymentOrderScreen(),
                                                                      arguments: {
                                                                        "orderModel":
                                                                            orderModel,
                                                                      },
                                                                    );
                                                                    // paymentMethodDialog(context, controller, orderModel);
                                                                  },
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              );
                                      },
                                ),
                                StreamBuilder<QuerySnapshot>(
                                  stream: FirebaseFirestore.instance
                                      .collection(CollectionName.orders)
                                      .where(
                                        "userId",
                                        isEqualTo:
                                            FireStoreUtils.getCurrentUid(),
                                      )
                                      .where(
                                        "status",
                                        isEqualTo: Constant.rideComplete,
                                      )
                                      .where("paymentStatus", isEqualTo: true)
                                      .orderBy("createdDate", descending: true)
                                      .snapshots(),
                                  builder:
                                      (
                                        BuildContext context,
                                        AsyncSnapshot<QuerySnapshot> snapshot,
                                      ) {
                                        if (snapshot.hasError) {
                                          return Center(
                                            child: Text(
                                              'Something went wrong'.tr,
                                            ),
                                          );
                                        }
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return Constant.loader();
                                        }
                                        return snapshot.data!.docs.isEmpty
                                            ? Center(
                                                child: Text(
                                                  "No completed rides found".tr,
                                                ),
                                              )
                                            : ListView.builder(
                                                itemCount:
                                                    snapshot.data!.docs.length,
                                                scrollDirection: Axis.vertical,
                                                shrinkWrap: true,
                                                itemBuilder: (context, index) {
                                                  OrderModel orderModel =
                                                      OrderModel.fromJson(
                                                        snapshot
                                                                .data!
                                                                .docs[index]
                                                                .data()
                                                            as Map<
                                                              String,
                                                              dynamic
                                                            >,
                                                      );
                                                  return Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          10,
                                                        ),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: colors,
                                                        borderRadius:
                                                            const BorderRadius.all(
                                                              Radius.circular(
                                                                10,
                                                              ),
                                                            ),
                                                        border: Border.all(
                                                          color:
                                                              colors ==
                                                                  AppColors
                                                                      .white
                                                              ? AppColors
                                                                    .darkContainerBorder
                                                              : AppColors
                                                                    .containerBorder,
                                                          width: 0.5,
                                                        ),
                                                        boxShadow:
                                                            colors ==
                                                                AppColors.white
                                                            ? null
                                                            : [
                                                                BoxShadow(
                                                                  color: Colors
                                                                      .black
                                                                      .withOpacity(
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
                                                      child: InkWell(
                                                        onTap: () {
                                                          if (orderModel
                                                                      .status ==
                                                                  Constant
                                                                      .rideComplete &&
                                                              orderModel
                                                                      .paymentStatus ==
                                                                  true) {
                                                            Get.to(
                                                              const CompleteOrderScreen(),
                                                              arguments: {
                                                                "orderModel":
                                                                    orderModel,
                                                              },
                                                            );
                                                          }
                                                        },
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets.all(
                                                                12.0,
                                                              ),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              DriverView(
                                                                driverId: orderModel
                                                                    .driverId
                                                                    .toString(),
                                                                amount:
                                                                    orderModel
                                                                            .status ==
                                                                        Constant
                                                                            .ridePlaced
                                                                    ? double.parse(
                                                                        orderModel
                                                                            .offerRate
                                                                            .toString(),
                                                                      ).toStringAsFixed(
                                                                        Constant
                                                                            .currencyModel!
                                                                            .decimalDigits!,
                                                                      )
                                                                    : double.parse(
                                                                        orderModel
                                                                            .finalRate
                                                                            .toString(),
                                                                      ).toStringAsFixed(
                                                                        Constant
                                                                            .currencyModel!
                                                                            .decimalDigits!,
                                                                      ),
                                                              ),
                                                              const Padding(
                                                                padding:
                                                                    EdgeInsets.symmetric(
                                                                      vertical:
                                                                          4,
                                                                    ),
                                                                child: Divider(
                                                                  thickness: 1,
                                                                ),
                                                              ),
                                                              LocationView(
                                                                sourceLocation:
                                                                    orderModel
                                                                        .sourceLocationName
                                                                        .toString(),
                                                                destinationLocation:
                                                                    orderModel
                                                                        .destinationLocationName
                                                                        .toString(),
                                                              ),
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets.symmetric(
                                                                      vertical:
                                                                          14,
                                                                    ),
                                                                child: Container(
                                                                  decoration: BoxDecoration(
                                                                    color:
                                                                        colors,
                                                                    borderRadius:
                                                                        const BorderRadius.all(
                                                                          Radius.circular(
                                                                            10,
                                                                          ),
                                                                        ),
                                                                  ),
                                                                  child: Padding(
                                                                    padding: const EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          10,
                                                                      vertical:
                                                                          12,
                                                                    ),
                                                                    child: Center(
                                                                      child: Row(
                                                                        children: [
                                                                          Expanded(
                                                                            child: Text(
                                                                              orderModel.status.toString(),
                                                                              style: bodyLarge(
                                                                                context,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                          Text(
                                                                            Constant().formatTimestamp(
                                                                              orderModel.createdDate,
                                                                            ),
                                                                            style: bodyLarge(
                                                                              context,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              Row(
                                                                children: [
                                                                  Expanded(
                                                                    child: ButtonThem.buildButton(
                                                                      context,
                                                                      title:
                                                                          "Review"
                                                                              .tr,
                                                                      btnHeight:
                                                                          44,
                                                                      onPress: () async {
                                                                        Get.to(
                                                                          const ReviewScreen(),
                                                                          arguments: {
                                                                            "type":
                                                                                "orderModel",
                                                                            "orderModel":
                                                                                orderModel,
                                                                          },
                                                                        );
                                                                      },
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                    width: 10,
                                                                  ),
                                                                  Row(
                                                                    children: [
                                                                      InkWell(
                                                                        onTap: () async {
                                                                          UserModel?
                                                                          taxicity = await FireStoreUtils.getUserProfile(
                                                                            orderModel.userId.toString(),
                                                                          );
                                                                          DriverUserModel?
                                                                          driver = await FireStoreUtils.getDriver(
                                                                            orderModel.driverId.toString(),
                                                                          );

                                                                          Get.to(
                                                                            ChatScreens(
                                                                              driverId: driver!.id,
                                                                              taxicityId: taxicity!.id,
                                                                              taxicityName: taxicity.fullName,
                                                                              taxicityProfileImage: taxicity.profilePic,
                                                                              driverName: driver.fullName,
                                                                              driverProfileImage: driver.profilePic,
                                                                              orderId: orderModel.id,
                                                                              token: driver.fcmToken,
                                                                            ),
                                                                          );
                                                                        },
                                                                        child: Container(
                                                                          height:
                                                                              44,
                                                                          width:
                                                                              44,
                                                                          decoration: BoxDecoration(
                                                                            color:
                                                                                AppColors.primary,
                                                                            borderRadius: BorderRadius.circular(
                                                                              5,
                                                                            ),
                                                                          ),
                                                                          child: Icon(
                                                                            Icons.chat,
                                                                            color:
                                                                                colors,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      const SizedBox(
                                                                        width:
                                                                            10,
                                                                      ),
                                                                      InkWell(
                                                                        onTap: () async {
                                                                          DriverUserModel?
                                                                          driver = await FireStoreUtils.getDriver(
                                                                            orderModel.driverId.toString(),
                                                                          );
                                                                          Constant.makePhoneCall(
                                                                            "${driver!.countryCode}${driver.phoneNumber}",
                                                                          );
                                                                        },
                                                                        child: Container(
                                                                          height:
                                                                              44,
                                                                          width:
                                                                              44,
                                                                          decoration: BoxDecoration(
                                                                            color:
                                                                                AppColors.primary,
                                                                            borderRadius: BorderRadius.circular(
                                                                              5,
                                                                            ),
                                                                          ),
                                                                          child: Icon(
                                                                            Icons.call,
                                                                            color:
                                                                                colors,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                              );
                                      },
                                ),
                                StreamBuilder<QuerySnapshot>(
                                  stream: FirebaseFirestore.instance
                                      .collection(CollectionName.orders)
                                      .where(
                                        "userId",
                                        isEqualTo:
                                            FireStoreUtils.getCurrentUid(),
                                      )
                                      .where(
                                        "status",
                                        isEqualTo: Constant.rideCanceled,
                                      )
                                      .orderBy("createdDate", descending: true)
                                      .snapshots(),
                                  builder:
                                      (
                                        BuildContext context,
                                        AsyncSnapshot<QuerySnapshot> snapshot,
                                      ) {
                                        if (snapshot.hasError) {
                                          return Center(
                                            child: Text(
                                              'Something went wrong'.tr,
                                            ),
                                          );
                                        }
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return Constant.loader();
                                        }
                                        return snapshot.data!.docs.isEmpty
                                            ? Center(
                                                child: Text(
                                                  "No completed rides found".tr,
                                                ),
                                              )
                                            : ListView.builder(
                                                itemCount:
                                                    snapshot.data!.docs.length,
                                                scrollDirection: Axis.vertical,
                                                shrinkWrap: true,
                                                itemBuilder: (context, index) {
                                                  OrderModel orderModel =
                                                      OrderModel.fromJson(
                                                        snapshot
                                                                .data!
                                                                .docs[index]
                                                                .data()
                                                            as Map<
                                                              String,
                                                              dynamic
                                                            >,
                                                      );
                                                  return Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          10,
                                                        ),
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: colors,
                                                        borderRadius:
                                                            const BorderRadius.all(
                                                              Radius.circular(
                                                                10,
                                                              ),
                                                            ),
                                                        border: Border.all(
                                                          color:
                                                              colors ==
                                                                  AppColors
                                                                      .white
                                                              ? AppColors
                                                                    .darkContainerBorder
                                                              : AppColors
                                                                    .containerBorder,
                                                          width: 0.5,
                                                        ),
                                                        boxShadow:
                                                            colors ==
                                                                AppColors.white
                                                            ? null
                                                            : [
                                                                BoxShadow(
                                                                  color: Colors
                                                                      .black
                                                                      .withValues(
                                                                        alpha:
                                                                            .10,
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
                                                        padding:
                                                            const EdgeInsets.all(
                                                              12.0,
                                                            ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            orderModel.status ==
                                                                        Constant
                                                                            .rideComplete ||
                                                                    orderModel
                                                                            .status ==
                                                                        Constant
                                                                            .rideActive
                                                                ? const SizedBox()
                                                                : Row(
                                                                    children: [
                                                                      Expanded(
                                                                        child: Text(
                                                                          orderModel
                                                                              .status
                                                                              .toString(),
                                                                          style: bodyLarge(
                                                                            context,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      Row(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.center,
                                                                        children: [
                                                                          Text(
                                                                            Constant.currencyModel!.symbol.toString(),
                                                                            style: bodyLarge(
                                                                              context,
                                                                            ),
                                                                          ),
                                                                          const SizedBox(
                                                                            width:
                                                                                5.0,
                                                                          ),
                                                                          Text(
                                                                            double.parse(
                                                                              orderModel.offerRate.toString(),
                                                                            ).toStringAsFixed(
                                                                              Constant.currencyModel!.decimalDigits!,
                                                                            ),
                                                                            style: bodyLarge(
                                                                              context,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  ),
                                                            const SizedBox(
                                                              height: 10,
                                                            ),
                                                            LocationView(
                                                              sourceLocation:
                                                                  orderModel
                                                                      .sourceLocationName
                                                                      .toString(),
                                                              destinationLocation:
                                                                  orderModel
                                                                      .destinationLocationName
                                                                      .toString(),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets.symmetric(
                                                                    vertical:
                                                                        14,
                                                                  ),
                                                              child: Container(
                                                                decoration: BoxDecoration(
                                                                  color: colors,
                                                                  borderRadius:
                                                                      const BorderRadius.all(
                                                                        Radius.circular(
                                                                          10,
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
                                                                  child: Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      Expanded(
                                                                        child: Text(
                                                                          orderModel
                                                                              .status
                                                                              .toString(),
                                                                        ),
                                                                      ),
                                                                      Text(
                                                                        Constant().formatTimestamp(
                                                                          orderModel
                                                                              .createdDate,
                                                                        ),
                                                                        style: bodyLarge(
                                                                          context,
                                                                        ),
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
                                                  );
                                                },
                                              );
                                      },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
