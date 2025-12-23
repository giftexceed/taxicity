import 'package:taxicity/controller/main_screen_controller.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/ui/main_screen/widget/search_dialogue.dart';
import 'package:taxicity/widget/core_utils.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

class FindDestination extends ConsumerStatefulWidget {
  final List<String> recentPlaces;
  final PageController pageController;

  const FindDestination({
    super.key,
    required this.pageController,
    required this.recentPlaces,
  });

  @override
  ConsumerState<FindDestination> createState() => _FindDestinationState();
}

class _FindDestinationState extends ConsumerState<FindDestination> {
  final mainController = Get.put(MainScreenController());

  @override
  initState() {
    mainController.onCarTypeSelected('Ride');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final color = Globals.getInvertedColor();
    final controller = Get.put(MainScreenController());

    return DraggableScrollableSheet(
      initialChildSize: 0.45,
      minChildSize: 0.4,
      maxChildSize: 0.45,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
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

              // Top Categories
              SizedBox(
                height: 70,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    _CategoryItem(icon: 'assets/icons/car.png', label: 'Ride'),
                    _CategoryItem(
                      icon: 'assets/icons/water-truck.png',
                      label: 'Water Tanker',
                    ),
                    _CategoryItem(
                      icon: 'assets/icons/sand-truck.png',
                      label: 'Sand Truck',
                    ),
                    _CategoryItem(
                      icon: 'assets/icons/stone-truck.png',
                      label: 'Stone Truck',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Search Field
              GestureDetector(
                onTap: () {
                  controller.sourceLocationController.value.text = '';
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
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: Colors.black54),
                      SizedBox(width: 10),
                      Text(
                        'Where to & for how much?',
                        style: TextStyle(color: Colors.black54, fontSize: 19),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Recent Locations
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Text('Recent Locations', style: bodySmall(context)),
              ),
              const SizedBox(height: 10),

              ...widget.recentPlaces
                  .take(4)
                  .map(
                    (place) => ListTile(
                      leading: const Icon(
                        Icons.access_time,
                        color: Colors.grey,
                      ),
                      title: Text(place, style: bodyMedium(context)),
                      subtitle: Text(
                        "Tap to select",
                        style: labelMedium(context),
                      ),
                      onTap: () {
                        mainController
                                .destinationLocationController
                                .value
                                .text =
                            place;
                        widget.pageController.animateToPage(
                          1,
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      },
                    ),
                  ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final String icon;
  final String label;

  const _CategoryItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final mainController = Get.put(MainScreenController());

    return Obx(() {
      final isSelected =
          mainController.selectedCarImagePath.value == icon.toLowerCase();

      return GestureDetector(
        onTap: () {
          mainController.selectedCarImagePath.value = icon.toLowerCase();
          mainController.selectedCarLabel.value = label;

          mainController.onCarTypeSelected(label);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: isSelected ? Colors.grey.shade300 : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(icon, height: 30),
              const SizedBox(height: 5),
              Text(
                label,
                style: isSelected
                    ? labelMedium(
                        context,
                      ).invert(context).copyWith(color: AppColors.grey)
                    : labelMedium(context),
              ),
            ],
          ),
        ),
      );
    });
  }
}
