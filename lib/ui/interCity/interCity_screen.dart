import 'dart:io';

import 'package:bottom_picker/bottom_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/controller/interCity_controller.dart';
import 'package:taxicity/model/conversation_model.dart';
import 'package:taxicity/model/intercity_order_model.dart';
import 'package:taxicity/model/intercity_service_model.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/button_them.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:taxicity/themes/text_field_them.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class InterCityScreen extends StatelessWidget {
  const InterCityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var color = Globals.getColor();

    return GetX<InterCityController>(
      init: InterCityController(),
      builder: (controller) {
        double uniformHeight = 20;
        return Scaffold(
          backgroundColor: AppColors.primary,
          body: controller.isLoading.value
              ? Constant.loader()
              : SafeArea(
                  child: Column(
                    children: [
                      SizedBox(
                        height: Responsive.width(4, context),
                        width: Responsive.width(100, context),
                      ),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(25),
                              topRight: Radius.circular(25),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: SingleChildScrollView(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 10),
                                    InkWell(
                                      onTap: () async {},
                                      child: TextFieldThem.buildTextFiled(
                                        context,
                                        hintText: 'From'.tr,
                                        controller: controller
                                            .sourceLocationController
                                            .value,
                                        enable: false,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    InkWell(
                                      onTap: () async {},
                                      child: TextFieldThem.buildTextFiled(
                                        context,
                                        hintText: 'To'.tr,
                                        controller: controller
                                            .destinationLocationController
                                            .value,
                                        enable: false,
                                      ),
                                    ),
                                    const SizedBox(height: 15),
                                    Text("Select Option".tr),
                                    const SizedBox(height: 05),
                                    SizedBox(
                                      height: Responsive.height(18, context),
                                      child: ListView.builder(
                                        itemCount:
                                            controller.intercityService.length,
                                        scrollDirection: Axis.horizontal,
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemBuilder: (context, index) {
                                          IntercityServiceModel serviceModel =
                                              controller
                                                  .intercityService[index];
                                          return Obx(
                                            () => InkWell(
                                              onTap: () {
                                                controller
                                                        .selectedInterCityType
                                                        .value =
                                                    serviceModel;
                                                controller.calculateAmount();
                                              },
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  6.0,
                                                ),
                                                child: Container(
                                                  width: Responsive.width(
                                                    28,
                                                    context,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        controller
                                                                .selectedInterCityType
                                                                .value ==
                                                            serviceModel
                                                        ? color ==
                                                                  AppColors
                                                                      .white
                                                              ? AppColors
                                                                    .darkModePrimary
                                                              : AppColors
                                                                    .newPrimary
                                                                    .withValues(
                                                                      alpha:
                                                                          0.6,
                                                                    )
                                                        : color ==
                                                              AppColors.white
                                                        ? AppColors.darkService
                                                        : AppColors.lightGray,
                                                    // : controller
                                                    //             .colors[
                                                    //         index %
                                                    //             controller
                                                    //                 .colors
                                                    //                 .length]
                                                    borderRadius:
                                                        const BorderRadius.all(
                                                          Radius.circular(20),
                                                        ),
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Container(
                                                        decoration: BoxDecoration(
                                                          color: Theme.of(
                                                            context,
                                                          ).colorScheme.surface,
                                                          shape:
                                                              BoxShape.circle,
                                                          // borderRadius:
                                                          //     const BorderRadius
                                                          //         .all(
                                                          //   Radius.circular(50),
                                                          // ),
                                                        ),
                                                        child: ClipRRect(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                50.0,
                                                              ),
                                                          child: CachedNetworkImage(
                                                            imageUrl:
                                                                serviceModel
                                                                    .image
                                                                    .toString(),
                                                            fit: BoxFit.cover,
                                                            height:
                                                                Responsive.height(
                                                                  8,
                                                                  context,
                                                                ),
                                                            width:
                                                                Responsive.width(
                                                                  18,
                                                                  context,
                                                                ),
                                                            placeholder:
                                                                (
                                                                  context,
                                                                  url,
                                                                ) =>
                                                                    Constant.loader(),
                                                            errorWidget:
                                                                (
                                                                  context,
                                                                  url,
                                                                  error,
                                                                ) => Image.network(
                                                                  Constant
                                                                      .userPlaceHolder,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                        height: 10,
                                                      ),
                                                      Text(
                                                        serviceModel.name
                                                            .toString(),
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
                                    const SizedBox(height: 10),
                                    InkWell(
                                      onTap: () async {
                                        BottomPicker.dateTime(
                                          onSubmit: (index) {
                                            controller.dateAndTime = index;
                                            DateFormat dateFormat = DateFormat(
                                              "EEE dd MMMM , HH:mm aa",
                                            );
                                            String string = dateFormat.format(
                                              index,
                                            );

                                            controller
                                                    .whenController
                                                    .value
                                                    .text =
                                                string;
                                          },
                                          minDateTime: DateTime.now(),

                                          //
                                          displaySubmitButton: true,
                                          pickerTitle: Text(
                                            'Confirm'.tr,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          buttonSingleColor: AppColors.primary,
                                        ).show(context);
                                      },
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.date_range,
                                            color: AppColors.newPrimaryDark
                                                .withValues(alpha: 0.9),
                                          ),
                                          Expanded(
                                            child: TextFieldThem.buildTextFiled(
                                              context,
                                              hintText: 'When'.tr,
                                              controller: controller
                                                  .whenController
                                                  .value,
                                              enable: false,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: uniformHeight),
                                    controller.selectedInterCityType.value.id ==
                                            "647f350983ba2"
                                        ? Column(
                                            children: [
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.line_weight,
                                                    color: AppColors
                                                        .newPrimaryDark
                                                        .withValues(alpha: 0.9),
                                                  ),
                                                  Expanded(
                                                    child: TextFieldThem.buildTextFiled(
                                                      context,
                                                      hintText:
                                                          'Parcel weight (In Kg.)'
                                                              .tr,
                                                      controller: controller
                                                          .parcelWeight
                                                          .value,
                                                      keyBoardType:
                                                          TextInputType.number,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: uniformHeight),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.line_weight,
                                                    color: AppColors
                                                        .newPrimaryDark
                                                        .withValues(alpha: 0.9),
                                                  ),
                                                  Expanded(
                                                    child: TextFieldThem.buildTextFiled(
                                                      context,
                                                      hintText:
                                                          'Parcel dimension(In ft.)'
                                                              .tr,
                                                      controller: controller
                                                          .parcelDimension
                                                          .value,
                                                      keyBoardType:
                                                          TextInputType.number,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              parcelImageWidget(
                                                context,
                                                controller,
                                              ),
                                            ],
                                          )
                                        : Row(
                                            children: [
                                              Icon(
                                                Icons.people,
                                                color: AppColors.newPrimaryDark
                                                    .withValues(alpha: 0.9),
                                              ),
                                              Expanded(
                                                child:
                                                    TextFieldThem.buildTextFiled(
                                                      context,
                                                      hintText:
                                                          'Number of Passengers'
                                                              .tr,
                                                      controller: controller
                                                          .noOfPassengers
                                                          .value,
                                                      keyBoardType:
                                                          TextInputType.number,
                                                    ),
                                              ),
                                            ],
                                          ),
                                    Obx(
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
                                          ? Column(
                                              children: [
                                                SizedBox(height: uniformHeight),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 5,
                                                      ),
                                                  child: Container(
                                                    decoration:
                                                        const BoxDecoration(
                                                          color: AppColors.gray,
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                Radius.circular(
                                                                  10,
                                                                ),
                                                              ),
                                                        ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 10,
                                                            vertical: 10,
                                                          ),
                                                      child: Center(
                                                        child: RichText(
                                                          text: TextSpan(
                                                            text:
                                                                'Recommended Price ${Constant.amountShow(amount: controller.amount.value)}. \nApprox time ${controller.duration}'
                                                                    .tr,
                                                            style: TextStyle(
                                                              fontSize: 18,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  color ==
                                                                      AppColors
                                                                          .white
                                                                  ? Colors.black
                                                                  : Colors
                                                                        .black,
                                                            ),
                                                            children: [
                                                              TextSpan(
                                                                text:
                                                                    controller
                                                                            .selectedInterCityType
                                                                            .value
                                                                            .offerRate ==
                                                                        true
                                                                    ? '. '.tr
                                                                    : '',
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  controller
                                                              .selectedInterCityType
                                                              .value
                                                              .offerRate ==
                                                          true
                                                      ? 'Enter your rate'.tr
                                                      : '',
                                                ),
                                                const SizedBox(height: 1),
                                              ],
                                            )
                                          : Container(),
                                    ),

                                    Obx(
                                      () =>
                                          controller
                                                      .selectedInterCityType
                                                      .value
                                                      .offerRate ==
                                                  true &&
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
                                          ? Row(
                                              children: [
                                                Icon(
                                                  Icons.money,
                                                  color: AppColors
                                                      .newPrimaryDark
                                                      .withValues(alpha: 0.9),
                                                ),
                                                Expanded(
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceEvenly,
                                                    children: [
                                                      GestureDetector(
                                                        onTap: () {
                                                          controller
                                                              .adjustAmount(
                                                                false,
                                                              );
                                                        },
                                                        child: priceAdjust(
                                                          Icons.remove,
                                                          color ==
                                                                  AppColors
                                                                      .white
                                                              ? true
                                                              : false,
                                                        ),
                                                      ),
                                                      Text(
                                                        Constant.amountShow(
                                                          amount: controller
                                                              .amount
                                                              .value,
                                                        ),
                                                        style: TextStyle(
                                                          fontSize: 22,
                                                        ),
                                                      ),
                                                      GestureDetector(
                                                        onTap: () {
                                                          controller
                                                              .adjustAmount(
                                                                true,
                                                              );
                                                        },
                                                        child: priceAdjust(
                                                          Icons.add,
                                                          color ==
                                                                  AppColors
                                                                      .white
                                                              ? true
                                                              : false,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            )
                                          : Text(''),
                                    ),
                                    SizedBox(height: uniformHeight),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.chat,
                                          color: AppColors.newPrimaryDark
                                              .withValues(alpha: 0.9),
                                        ),
                                        Expanded(
                                          child: TextFieldThem.buildTextFiled(
                                            context,
                                            hintText: 'Comments'.tr,
                                            controller: controller
                                                .commentsController
                                                .value,
                                            keyBoardType: TextInputType.text,
                                          ),
                                        ),
                                      ],
                                    ),
                                    // TextFieldThem.buildTextFiled(
                                    //   context,
                                    //   hintText: 'Comments'.tr,
                                    //   controller:
                                    //       controller.commentsController.value,
                                    //   keyBoardType: TextInputType.text,
                                    // ),
                                    SizedBox(height: uniformHeight),
                                    InkWell(
                                      onTap: () {
                                        paymentMethodDialog(
                                          context,
                                          controller,
                                        );
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              width: 1.0,
                                              color: AppColors.grey2.withValues(
                                                alpha: 0.9,
                                              ),
                                            ),
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 12,
                                          ),
                                          child: Row(
                                            children: [
                                              SvgPicture.asset(
                                                'assets/icons/ic_payment.svg',
                                                width: 26,
                                                color: AppColors.newPrimaryDark
                                                    .withValues(alpha: 0.9),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  controller
                                                          .selectedPaymentMethod
                                                          .value
                                                          .isNotEmpty
                                                      ? controller
                                                            .selectedPaymentMethod
                                                            .value
                                                      : "Select Payment type"
                                                            .tr,
                                                ),
                                              ),
                                              const Icon(
                                                Icons.arrow_drop_down_outlined,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: uniformHeight),
                                    ButtonThem.buildButton(
                                      context,
                                      title: "Ride Placed".tr,
                                      btnWidthRatio: Responsive.width(
                                        100,
                                        context,
                                      ),
                                      onPress: () async {
                                        if (controller
                                                .selectedInterCityType
                                                .value
                                                .id ==
                                            "647f350983ba2") {
                                          if (controller
                                              .sourceLocationController
                                              .value
                                              .text
                                              .isEmpty) {
                                            ShowToastDialog.showToast(
                                              "Please select source location"
                                                  .tr,
                                            );
                                          } else if (controller
                                              .destinationLocationController
                                              .value
                                              .text
                                              .isEmpty) {
                                            ShowToastDialog.showToast(
                                              "Please select destination location"
                                                  .tr,
                                            );
                                          } else if (controller
                                              .selectedPaymentMethod
                                              .value
                                              .isEmpty) {
                                            ShowToastDialog.showToast(
                                              "Please select Payment Method".tr,
                                            );
                                          } else if (controller
                                              .parcelDimension
                                              .value
                                              .text
                                              .isEmpty) {
                                            ShowToastDialog.showToast(
                                              "Please select date and time".tr,
                                            );
                                          } else if (controller
                                                      .selectedInterCityType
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
                                            ShowToastDialog.showLoader(
                                              "Please wait".tr,
                                            );

                                            List<dynamic> parcelImages = [];
                                            if (controller.images != null) {
                                              for (var element
                                                  in controller.images!) {
                                                Url url = await Constant()
                                                    .uploadChatImageToFireStorage(
                                                      File(element.path),
                                                    );
                                                parcelImages.add(url.url);
                                              }
                                            }

                                            InterCityOrderModel
                                            intercityOrderModel =
                                                InterCityOrderModel();
                                            intercityOrderModel.id =
                                                Constant.getUuid();
                                            intercityOrderModel.userId =
                                                FireStoreUtils.getCurrentUid();
                                            intercityOrderModel
                                                .sourceLocationName = controller
                                                .sourceLocationController
                                                .value
                                                .text;
                                            intercityOrderModel.sourceCity =
                                                controller
                                                    .sourceCityController
                                                    .value
                                                    .text;
                                            intercityOrderModel
                                                    .sourceLocationLAtLng =
                                                controller
                                                    .sourceLocationLAtLng
                                                    .value;

                                            intercityOrderModel.parcelImage =
                                                parcelImages;
                                            intercityOrderModel.parcelWeight =
                                                controller
                                                    .parcelWeight
                                                    .value
                                                    .text;
                                            intercityOrderModel
                                                .parcelDimension = controller
                                                .parcelDimension
                                                .value
                                                .text;

                                            intercityOrderModel
                                                    .destinationLocationName =
                                                controller
                                                    .destinationLocationController
                                                    .value
                                                    .text;
                                            intercityOrderModel
                                                .destinationCity = controller
                                                .destinationCityController
                                                .value
                                                .text;
                                            intercityOrderModel
                                                    .destinationLocationLAtLng =
                                                controller
                                                    .destinationLocationLAtLng
                                                    .value;
                                            intercityOrderModel.distance =
                                                controller.distance.value;
                                            intercityOrderModel.offerRate =
                                                controller
                                                        .selectedInterCityType
                                                        .value
                                                        .offerRate ==
                                                    true
                                                ? controller
                                                      .offerYourRateController
                                                      .value
                                                      .text
                                                : controller.amount.value;
                                            intercityOrderModel
                                                .intercityServiceId = controller
                                                .selectedInterCityType
                                                .value
                                                .id;
                                            intercityOrderModel
                                                .intercityService = controller
                                                .selectedInterCityType
                                                .value;

                                            intercityOrderModel.createdDate =
                                                Timestamp.now();
                                            intercityOrderModel.status =
                                                Constant.ridePlaced;
                                            intercityOrderModel.paymentType =
                                                controller
                                                    .selectedPaymentMethod
                                                    .value;
                                            intercityOrderModel.paymentStatus =
                                                false;
                                            intercityOrderModel.whenTime =
                                                DateFormat("HH:mm").format(
                                                  controller.dateAndTime!,
                                                );
                                            intercityOrderModel
                                                .whenDates = DateFormat(
                                              "dd-MMM-yyyy",
                                            ).format(controller.dateAndTime!);
                                            intercityOrderModel
                                                .numberOfPassenger = controller
                                                .noOfPassengers
                                                .value
                                                .text;
                                            intercityOrderModel.comments =
                                                controller
                                                    .commentsController
                                                    .value
                                                    .text;
                                            intercityOrderModel.otp =
                                                Constant.getReferralCode();
                                            intercityOrderModel.taxList =
                                                Constant.taxList;
                                            intercityOrderModel
                                                    .adminCommission =
                                                Constant.adminCommission;
                                            intercityOrderModel.distanceType =
                                                Constant.distanceType;
                                            FireStoreUtils.setInterCityOrder(
                                              intercityOrderModel,
                                            ).then((value) {
                                              ShowToastDialog.closeLoader();
                                              if (value == true) {
                                                ShowToastDialog.showToast(
                                                  "Ride Placed successfully".tr,
                                                );
                                                controller.dashboardController
                                                    .selectedDrawerIndex(3);
                                              }
                                            });
                                          }
                                        } else {
                                          if (controller
                                              .sourceLocationController
                                              .value
                                              .text
                                              .isEmpty) {
                                            ShowToastDialog.showToast(
                                              "Please select source location"
                                                  .tr,
                                            );
                                          } else if (controller
                                              .destinationLocationController
                                              .value
                                              .text
                                              .isEmpty) {
                                            ShowToastDialog.showToast(
                                              "Please select destination location"
                                                  .tr,
                                            );
                                          } else if (controller
                                              .selectedPaymentMethod
                                              .value
                                              .isEmpty) {
                                            ShowToastDialog.showToast(
                                              "Please select Payment Method".tr,
                                            );
                                          } else if (controller
                                              .noOfPassengers
                                              .value
                                              .text
                                              .isEmpty) {
                                            ShowToastDialog.showToast(
                                              "Please enter Number of passenger"
                                                  .tr,
                                            );
                                          } else if (controller
                                              .whenController
                                              .value
                                              .text
                                              .isEmpty) {
                                            ShowToastDialog.showToast(
                                              "Please select date and time".tr,
                                            );
                                          } else if (controller
                                                      .selectedInterCityType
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
                                            ShowToastDialog.showLoader(
                                              "Please wait".tr,
                                            );
                                            InterCityOrderModel
                                            intercityOrderModel =
                                                InterCityOrderModel();
                                            intercityOrderModel.id =
                                                Constant.getUuid();
                                            intercityOrderModel.userId =
                                                FireStoreUtils.getCurrentUid();
                                            intercityOrderModel
                                                .sourceLocationName = controller
                                                .sourceLocationController
                                                .value
                                                .text;
                                            intercityOrderModel.sourceCity =
                                                controller
                                                    .sourceCityController
                                                    .value
                                                    .text;
                                            intercityOrderModel
                                                    .sourceLocationLAtLng =
                                                controller
                                                    .sourceLocationLAtLng
                                                    .value;

                                            intercityOrderModel
                                                    .destinationLocationName =
                                                controller
                                                    .destinationLocationController
                                                    .value
                                                    .text;
                                            intercityOrderModel
                                                .destinationCity = controller
                                                .destinationCityController
                                                .value
                                                .text;
                                            intercityOrderModel
                                                    .destinationLocationLAtLng =
                                                controller
                                                    .destinationLocationLAtLng
                                                    .value;
                                            intercityOrderModel.distance =
                                                controller.distance.value;
                                            intercityOrderModel.offerRate =
                                                controller
                                                        .selectedInterCityType
                                                        .value
                                                        .offerRate ==
                                                    true
                                                ? controller
                                                      .offerYourRateController
                                                      .value
                                                      .text
                                                : controller.amount.value;
                                            intercityOrderModel
                                                .intercityServiceId = controller
                                                .selectedInterCityType
                                                .value
                                                .id;
                                            intercityOrderModel
                                                .intercityService = controller
                                                .selectedInterCityType
                                                .value;

                                            intercityOrderModel.createdDate =
                                                Timestamp.now();
                                            intercityOrderModel.status =
                                                Constant.ridePlaced;
                                            intercityOrderModel.paymentType =
                                                controller
                                                    .selectedPaymentMethod
                                                    .value;
                                            intercityOrderModel.paymentStatus =
                                                false;
                                            intercityOrderModel.whenTime =
                                                DateFormat("HH:mm").format(
                                                  controller.dateAndTime!,
                                                );
                                            intercityOrderModel
                                                .whenDates = DateFormat(
                                              "dd-MMM-yyyy",
                                            ).format(controller.dateAndTime!);
                                            intercityOrderModel
                                                .numberOfPassenger = controller
                                                .noOfPassengers
                                                .value
                                                .text;
                                            intercityOrderModel.comments =
                                                controller
                                                    .commentsController
                                                    .value
                                                    .text;
                                            intercityOrderModel.otp =
                                                Constant.getReferralCode();
                                            intercityOrderModel.taxList =
                                                Constant.taxList;
                                            intercityOrderModel
                                                    .adminCommission =
                                                Constant.adminCommission;
                                            intercityOrderModel.distanceType =
                                                Constant.distanceType;
                                            FireStoreUtils.setInterCityOrder(
                                              intercityOrderModel,
                                            ).then((value) {
                                              ShowToastDialog.closeLoader();
                                              if (value == true) {
                                                ShowToastDialog.showToast(
                                                  "Ride Placed successfully".tr,
                                                );
                                                controller.dashboardController
                                                    .selectedDrawerIndex(3);
                                              }
                                            });
                                          }
                                        }
                                      },
                                    ),
                                    SizedBox(height: uniformHeight),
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
      },
    );
  }

  paymentMethodDialog(BuildContext context, InterCityController controller) {
    var color = Globals.getColor();
    return showModalBottomSheet(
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
                            Expanded(
                              child: Center(
                                child: Text("Select Payment Method".tr),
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
                                visible:
                                    controller
                                        .paymentModel
                                        .value
                                        .cash
                                        ?.enable ==
                                    true,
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
                                              .cash!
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
                                                          .cash!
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
                                                        .cash!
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
                                                      .cash!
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
                                    controller
                                        .paymentModel
                                        .value
                                        .wallet
                                        ?.enable ==
                                    true,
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
                                    controller
                                        .paymentModel
                                        .value
                                        .strip
                                        ?.enable ==
                                    true,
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
                                    controller
                                        .paymentModel
                                        .value
                                        .paypal
                                        ?.enable ==
                                    true,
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
                                                  controller
                                                          .paymentModel
                                                          .value
                                                          .paypal
                                                          ?.name
                                                          ?.toString() ??
                                                      'Default Name',
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value:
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
                                                            null)
                                                    ? controller
                                                          .paymentModel
                                                          .value
                                                          .paypal!
                                                          .name
                                                          .toString()
                                                    : 'Fallback Value',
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
                                    controller
                                        .paymentModel
                                        .value
                                        .payStack
                                        ?.enable ==
                                    true,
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
                                                  controller
                                                          .paymentModel
                                                          .value
                                                          .payStack
                                                          ?.name
                                                          ?.toString() ??
                                                      'Default Name',
                                                  style: GoogleFonts.poppins(),
                                                ),
                                              ),
                                              Radio(
                                                value:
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
                                                            null)
                                                    ? controller
                                                          .paymentModel
                                                          .value
                                                          .payStack!
                                                          .name
                                                          .toString()
                                                    : 'Fallback Value',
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
                                    controller
                                        .paymentModel
                                        .value
                                        .flutterWave
                                        ?.enable ==
                                    true,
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
                                                      'Default Name',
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
                                                    : 'Fallback Value',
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
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ButtonThem.buildButton(
                        context,
                        title: "Pay".tr,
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

  parcelImageWidget(BuildContext context, InterCityController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 15),
      child: SizedBox(
        height: 100,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ListView.builder(
                itemCount: controller.images!.length,
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Container(
                      width: 100,
                      height: 100.0,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          fit: BoxFit.cover,
                          image: FileImage(
                            File(controller.images![index].path),
                          ),
                        ),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(8.0),
                        ),
                      ),
                      child: InkWell(
                        onTap: () {
                          controller.images!.removeAt(index);
                        },
                        child: const Icon(Icons.remove_circle, size: 30),
                      ),
                    ),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: InkWell(
                  onTap: () {
                    _onCameraClick(context, controller);
                  },
                  child: Image.asset(
                    'assets/images/parcel_add_image.png',
                    height: 100,
                    width: 100,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _onCameraClick(BuildContext context, InterCityController controller) {
    final action = CupertinoActionSheet(
      message: Text(
        'Add your parcel image.'.tr,
        style: TextStyle(fontSize: 15.0),
      ),
      actions: <Widget>[
        CupertinoActionSheetAction(
          isDefaultAction: false,
          onPressed: () async {
            Get.back();
            await ImagePicker().pickMultiImage().then((value) {
              value.forEach((element) {
                controller.images!.add(element);
              });
            });
          },
          child: Text('Choose image from gallery'.tr),
        ),
        CupertinoActionSheetAction(
          isDestructiveAction: false,
          onPressed: () async {
            Get.back();
            final XFile? photo = await ImagePicker().pickImage(
              source: ImageSource.camera,
            );
            if (photo != null) {
              controller.images!.add(photo);
            }
          },
          child: Text('Take a picture'.tr),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        child: Text('Cancel'.tr),
        onPressed: () {
          Get.back();
        },
      ),
    );
    showCupertinoModalPopup(context: context, builder: (context) => action);
  }
}

class priceAdjust extends StatelessWidget {
  priceAdjust(this.icondata, this.theme);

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
