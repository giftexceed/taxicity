import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/ui/main_screen/widget/auto_accept_card.dart';
import 'package:taxicity/ui/main_screen/widget/count_down_card.dart';
import 'package:taxicity/ui/main_screen/widget/driver_avatar.dart';
import 'package:taxicity/widget/app_button.dart';
import 'package:taxicity/widget/core_utils.dart';
import 'package:flutter/material.dart';
import 'package:taxicity/controller/main_screen_controller.dart';
import 'package:get/get.dart';

class AcceptDriverOffer extends StatefulWidget {
  final PageController pageController;
  const AcceptDriverOffer({super.key, required this.pageController});

  @override
  State<AcceptDriverOffer> createState() => _AcceptDriverOfferState();
}

class _AcceptDriverOfferState extends State<AcceptDriverOffer> {
  bool autoAccept = false;
  final controller = Get.put(MainScreenController());
  bool isLoading = false;

  bool isEnabled = false;

  @override
  Widget build(BuildContext context) {
    final colorInvert = Globals.getInvertedColor();
    return SizedBox(
      child: DraggableScrollableSheet(
        initialChildSize: 0.45,
        minChildSize: 0.4,
        maxChildSize: 0.45,
        builder: (context, scrollcontroller) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: ListView(
              padding: EdgeInsets.zero,
              controller: scrollcontroller,
              children: [
                // Header
                Center(
                  child: Container(
                    height: 5,
                    width: 40,
                    decoration: BoxDecoration(
                      color: AppColors.grey,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                DriverAvatarStack(),
                const SizedBox(height: 20),

                CountdownCard(
                  onFinished: () {
                    widget.pageController.animateToPage(
                      3,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                    );
                  },
                ),
                const SizedBox(height: 20),

                AutoAcceptCard(
                  price: controller.price.value,
                  isEnabled: isEnabled,
                  onToggle: (value) {
                    debugPrint("Toggle changed: $value");
                    setState(() {
                      isEnabled = !isEnabled;
                    });
                  },
                ),

                const SizedBox(height: 20),
                Card(
                  color: colorInvert,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 15,
                    ),
                    child: AppButton(
                      isLoading: isLoading,
                      onPressed: () {
                        CoreUtils.showActionDialog(
                          context: context,
                          title: 'Cancel Order',
                          content:
                              'Are you sure you want to cancel this order?',
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                            });
                            controller
                                    .destinationLocationController
                                    .value
                                    .text =
                                '';
                            controller.orderId.value = '';

                            widget.pageController.animateToPage(
                              0,
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                            );
                            setState(() {
                              isLoading = false;
                            });
                            Navigator.of(context).pop();
                          },
                        );
                      },
                      textColor: AppColors.black,
                      text: 'Cancel Order',
                      color: Colors.grey.shade300,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
