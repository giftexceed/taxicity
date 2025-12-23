import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:taxicity/controller/dash_board_controller.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class Utils {
  static Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // showDialog(
    //   context: context,
    //   builder: (context) => ProminentDisclosureDialog(),
    // );
    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled. Prompt the user to enable them.
      showDialog(
        context: Get.context!,
        builder: (context) => AlertDialog(
          icon: Icon(Icons.warning, color: Colors.yellow),
          title: Text('Location services are disabled'),
          content: Text(
            'Allow location to get the most out of our app. See nearby rides, find your accurate location, and access all our features. Click below to open your phone settings and allow location. Then, refresh your app to get the full access to the app.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                openAppSettings();
              },
              child: Text('Enable location services'),
            ),
          ],
        ),
      );

      // Wait for the user to enable location services.
      await Future.delayed(const Duration(seconds: 20));

      // Check if location services are now enabled.
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Location services are still not enabled.
        return Future.error('Location services are disabled.');
      }
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // Show the user an explanatory UI explaining why your app needs the permission.

      // showDialog(
      //   context:  Get.context!, // Add this parameter.
      //   builder: (BuildContext context) {
      //     return AlertDialog(
      //       title: Text('Location Permission'),
      //       content: Text('Your app needs access to your location in order to provide you with the best possible experience. For example, we use your location to show you nearby places and events, and to provide you with accurate weather forecasts. If you deny us access to your location, we will not be able to provide you with these features.'),
      //       actions: [
      //         TextButton(
      //           onPressed: () {
      //             Navigator.of(context).pop();
      //           },
      //           child: Text('Cancel'),
      //         ),
      //         TextButton(
      //           onPressed: () {
      //             Geolocator.requestPermission();
      //             Navigator.of(context).pop();
      //           },
      //           child: Text('Allow'),
      //         ),
      //       ],
      //     );
      //   },
      // );

      // Request the permission again.
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.

      showDialog(
        context: Get.context!,
        builder: (context) => AlertDialog(
          icon: Icon(Icons.warning, color: Colors.yellow),
          title: Text('Location services are disabled'),
          content: Text(
            'Allow location to get the most out of our app. See nearby rides, find your accurate location, and access all our features. Click below to open your phone settings and allow location. Then, refresh your app to get the full access to the app.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                openAppSettings();
              },
              child: Text('Enable location services'),
            ),
          ],
        ),
      );

      // Show the location permission dialog.
      await Future.delayed(const Duration(seconds: 5));

      // Check if location services are now enabled.
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever) {
        // Location services are still not enabled.
        return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.',
        );
      }
    }
    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    return await Geolocator.getCurrentPosition();
  }

  buildAppDrawer(BuildContext context, DashBoardController controller) {
    var color = Globals.getColor();
    var drawerOptions = <Widget>[];
    for (var i = 0; i < controller.drawerItems.length; i++) {
      var d = controller.drawerItems[i];
      drawerOptions.add(
        InkWell(
          onTap: () {
            controller.onSelectItem(i);
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                color: i == controller.selectedDrawerIndex.value
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                borderRadius: const BorderRadius.all(Radius.circular(10)),
              ),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  SvgPicture.asset(
                    d.icon,
                    width: 30,
                    color: i == controller.selectedDrawerIndex.value
                        ? color == AppColors.white
                              ? Colors.black
                              : Colors.white
                        : color == AppColors.white
                        ? Colors.white
                        : AppColors.drawerIcon,
                  ),
                  const SizedBox(width: 20),
                  Text(
                    d.title,
                    style: GoogleFonts.poppins(
                      color: i == controller.selectedDrawerIndex.value
                          ? color == AppColors.white
                                ? Colors.black
                                : Colors.white
                          : color == AppColors.white
                          ? Colors.white
                          : Colors.black,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: ListView(
        children: [
          DrawerHeader(
            child: FutureBuilder<UserModel?>(
              future: FireStoreUtils.getUserProfile(
                FireStoreUtils.getCurrentUid(),
              ),
              builder: (context, snapshot) {
                switch (snapshot.connectionState) {
                  case ConnectionState.waiting:
                    return Constant.loader();
                  case ConnectionState.done:
                    if (snapshot.hasError) {
                      return Text(snapshot.error.toString());
                    } else {
                      UserModel driverModel = snapshot.data!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(60),
                            child: CachedNetworkImage(
                              height: Responsive.width(12, context),
                              width: Responsive.width(12, context),
                              imageUrl: driverModel.profilePic.toString(),
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Constant.loader(),
                              errorWidget: (context, url, error) =>
                                  Image.network(Constant.userPlaceHolder),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: Text(
                              driverModel.fullName.toString(),
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              driverModel.email.toString(),
                              style: GoogleFonts.poppins(),
                            ),
                          ),
                        ],
                      );
                    }
                  default:
                    return Text('Error'.tr);
                }
              },
            ),
          ),
          Column(children: drawerOptions),
        ],
      ),
    );
  }
}
