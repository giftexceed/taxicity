import 'dart:io';

import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/controller/dash_board_controller.dart';
import 'package:taxicity/controller/profile_controller.dart';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomAppDrawer extends ConsumerWidget {
  const CustomAppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = Get.put(DashBoardController());
    final profileController = Get.find<ProfileController>();
    final invertedColor = Globals.getInvertedColor();
    final color = Globals.getColor();
    final user = ref.watch(userProvider);

    return Drawer(
      backgroundColor: invertedColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          if (user != null)
            DrawerHeader(
              padding: EdgeInsetsGeometry.symmetric(
                vertical: 10,
                horizontal: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() {
                      final localPath = profileController.profileImage.value;

                      if (localPath.isNotEmpty &&
                          File(localPath).existsSync()) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(60),
                          child: Image.file(
                            File(localPath),
                            height: Responsive.width(12, context),
                            width: Responsive.width(12, context),
                            fit: BoxFit.cover,
                          ),
                        );
                      }

                      final imageUrl =
                          user.profilePic ?? Constant.userPlaceHolder;

                      return ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: CachedNetworkImage(
                          height: Responsive.width(12, context),
                          width: Responsive.width(12, context),
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Constant.loader(),
                          errorWidget: (context, url, error) =>
                              Image.network(Constant.userPlaceHolder),
                        ),
                      );
                    }),
                    const SizedBox(height: 20),
                    Text(
                      user.fullName ?? '',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w400,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email ?? '',
                      style: GoogleFonts.poppins(color: color, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ...List.generate(
            controller.drawerItems.length,
            (i) => Obx(() {
              final selected = controller.selectedDrawerIndex.value == i;
              final item = controller.drawerItems[i];
              final selectedColor = color;
              final isLight = color == AppColors.white;

              return InkWell(
                onTap: () => controller.getDrawerItemWidget(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6.0,
                    horizontal: 10,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: selected ? selectedColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          item.icon,
                          width: 24,
                          height: 24,
                          colorFilter: ColorFilter.mode(
                            selected
                                ? (isLight ? Colors.black : Colors.white)
                                : (isLight
                                      ? Colors.white
                                      : AppColors.drawerIcon),
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Text(
                          item.title,
                          style: GoogleFonts.poppins(
                            color: selected
                                ? (isLight ? Colors.black : Colors.white)
                                : (isLight ? Colors.white : Colors.black),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
