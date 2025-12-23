import 'package:cached_network_image/cached_network_image.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/constant/send_notification.dart';
import 'package:taxicity/model/driver_user_model.dart';
import 'package:taxicity/model/order/driverId_accept_reject.dart';
import 'package:taxicity/model/order_model.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:taxicity/ui/orders/order_screen.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:taxicity/widget/app_button.dart';
import 'package:taxicity/widget/driver_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class DriverSwipeCard extends StatelessWidget {
  final DriverUserModel driverModel;
  final DriverIdAcceptReject acceptReject;
  final OrderModel orderModel;
  final Color color;
  final VoidCallback onReject;
  final int countdownSeconds;
  final int totalSeconds;

  const DriverSwipeCard({
    required this.driverModel,
    required this.acceptReject,
    required this.orderModel,
    required this.color,
    required this.countdownSeconds,
    this.totalSeconds = 20,
    super.key,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final info = driverModel.vehicleInformation!;
    final rules = info.driverRules ?? [];
    var size = MediaQuery.of(context).size;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.containerBackground,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: AppColors.containerBorder, width: 0.5),
        boxShadow: color == AppColors.white
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(.10),
                  blurRadius: 5,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DriverView(
              driverId: driverModel.id!,
              amount: acceptReject.offerAmount.toString(),
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/ic_car.svg',
                      width: 18,
                      color: color,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      info.vehicleType ?? '',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/ic_color.svg',
                      width: 18,
                      color: color,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      info.vehicleColor ?? '',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Image.asset(
                      'assets/icons/ic_number.png',
                      width: 18,
                      color: color,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      info.vehicleNumber ?? '',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          if (rules.isNotEmpty)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: rules.length,
              itemBuilder: (context, index) {
                final rule = rules[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      CachedNetworkImage(
                        imageUrl: rule.image ?? '',
                        fit: BoxFit.fill,
                        color: color,
                        height: Responsive.width(4, context),
                        width: Responsive.width(4, context),
                        placeholder: (context, url) => Constant.loader(),
                        errorWidget: (context, url, error) =>
                            Image.network(Constant.userPlaceHolder),
                      ),
                      const SizedBox(width: 10),
                      Text(rule.name ?? ""),
                    ],
                  ),
                );
              },
            ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                /// Decline button
                Expanded(
                  child: AppButton(
                    height: size.height * 0.045,
                    text: "Decline".tr,
                    onPressed: onReject,
                  ),
                ),
                const SizedBox(width: 10),

                /// Accept button with countdown background
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      /// Progress background
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: countdownSeconds / totalSeconds,
                            backgroundColor: Colors.red.withOpacity(0.2),
                            valueColor: AlwaysStoppedAnimation(
                              const Color.fromARGB(255, 28, 90, 30),
                            ),
                          ),
                        ),
                      ),

                      /// Clickable Accept button text
                      AppButton(
                        text: "Accept".tr,
                        height: size.height * 0.045,
                        color:
                            Colors.transparent, // Transparent to show progress
                        onPressed: () async {
                          final updatedOrder = orderModel
                            ..acceptedDriverId = []
                            ..driverId = acceptReject.driverId
                            ..status = Constant.rideActive
                            ..finalRate = acceptReject.offerAmount;

                          await FireStoreUtils.setOrder(updatedOrder);

                          await SendNotification.sendOneNotification(
                            token: driverModel.fcmToken ?? '',
                            title: 'Ride Confirmed'.tr,
                            body:
                                'Your ride request has been accepted by the passenger. Please proceed to the pickup location.'
                                    .tr,
                            payload: {},
                          );
                          Get.to(() => OrderScreen());
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
