import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/ui/main_screen/widget/auto_accept_card.dart';
import 'package:taxicity/ui/main_screen/widget/raise_fare_card.dart';
import 'package:taxicity/ui/main_screen/widget/search_dialogue.dart';
import 'package:taxicity/widget/app_button.dart';
import 'package:taxicity/widget/core_utils.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:taxicity/controller/main_screen_controller.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class OfferSuccessScreen extends StatefulWidget {
  final PageController pageController;
  const OfferSuccessScreen({super.key, required this.pageController});

  @override
  State<OfferSuccessScreen> createState() => _OfferSuccessScreenState();
}

class _OfferSuccessScreenState extends State<OfferSuccessScreen> {
  bool autoAccept = false;
  final controller = Get.put(MainScreenController());
  bool isLoading = false;
  void _showSearchSheet() {
    showBottomSheet(
      showDragHandle: true,
      context: context,
      builder: (_) => SearchDialog(
        onContinue: () {
          Navigator.of(context).pop();
          widget.pageController.animateToPage(
            1,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        },
      ),
    );
  }

  bool isEnabled = false;

  @override
  Widget build(BuildContext context) {
    final color = Globals.getColor();
    final colorInvert = Globals.getInvertedColor();
    return SizedBox(
      child: DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.4,
        maxChildSize: 0.5,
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
                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Waiting for orders from drivers',
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                  ],
                ),

                Divider(
                  color: AppColors.grey.withValues(alpha: 0.2),
                  height: 25,
                  thickness: 4,
                ),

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

                // Fare section
                RaiseFareCard(pageController: widget.pageController),

                // Payment option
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
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/icons/money.png',
                          width: 24,
                          height: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'NGN${controller.price.value.toStringAsFixed(0)} Cash',
                            style: TextStyle(
                              color: color,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                  ),
                ),
                // Location section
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
                    child: GestureDetector(
                      onTap: () {
                        controller.sourceLocationController.value.text = '';
                        controller.destinationLocationController.value.text =
                            '';
                        _showSearchSheet();
                      },
                      child: Column(
                        children: [
                          _LocationTile(
                            color: Colors.green,
                            title:
                                controller.sourceLocationController.value.text,
                            tag: 'Entrance',
                          ),
                          const SizedBox(height: 10),
                          _LocationTile(
                            color: Colors.red,
                            title: controller
                                .destinationLocationController
                                .value
                                .text,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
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

// Reusable location tile
class _LocationTile extends StatelessWidget {
  final Color color;
  final String title;
  final String? tag;

  const _LocationTile({required this.color, required this.title, this.tag});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.circle, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: labelMedium(context),
          ),
        ),
        if (tag != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(tag!, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ],
    );
  }
}
