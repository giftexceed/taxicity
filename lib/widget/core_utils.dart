import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';

Duration toastDuration = const Duration(seconds: 3);

class CoreUtils {
  static void push(BuildContext context, Widget nextScreen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => nextScreen),
    );
  }

  static void pushReplace(BuildContext context, Widget nextScreen) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => nextScreen),
    );
  }

  static void pushRepAll(BuildContext context, Widget nextScreen) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => nextScreen),
      (route) => false,
    );
  }

  static void navigateNamed({
    required BuildContext context,
    required String route,
    Object? arguments,
    bool root = false,
  }) {
    Navigator.of(
      context,
      rootNavigator: root,
    ).pushNamed(route, arguments: arguments);
  }

  static void navigateBack({required BuildContext context, dynamic data}) =>
      Navigator.pop(context, data);

  static void navigateStepsBack({
    required BuildContext context,
    required int steps,
  }) {
    int count = 0;
    Navigator.of(context).popUntil((_) => count++ >= steps);
  }

  static void navigateContext(
    BuildContext context,
    Widget page, {
    bool fullScreen = true,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => page,
        fullscreenDialog: fullScreen,
      ),
    );
  }

  static void showBottomSheet(
    BuildContext context,
    Widget widget, [
    bool isScrollControlled = true,
  ]) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: isScrollControlled,
      builder: (context) => Wrap(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return SizedBox(width: constraints.maxWidth, child: widget);
            },
          ),
        ],
      ),
    );
  }

  static void showToast(String message, [EasyLoadingToastPosition? position]) {
    position ??= EasyLoadingToastPosition.bottom;
    if (EasyLoading.isShow) EasyLoading.dismiss();
    EasyLoading.showToast(
      message,
      toastPosition: position,
      duration: toastDuration,
    );
  }

  static void showError(String message, [Duration? duration]) {
    if (EasyLoading.isShow) EasyLoading.dismiss();
    EasyLoading.showError(message, duration: duration ?? toastDuration);
  }

  static void showSuccess(String message, [Duration? duration, bool? dismiss]) {
    if (EasyLoading.isShow) EasyLoading.dismiss();
    EasyLoading.showSuccess(
      message,
      duration: duration ?? toastDuration,
      dismissOnTap: dismiss ?? false,
    );
  }

  Future<void> updateLocation(UserModel user) async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition();
      final latitude = position.latitude;
      final longitude = position.longitude;

      String platform;

      if (kIsWeb) {
        platform = 'web';
      } else if (Platform.isAndroid) {
        platform = 'android';
      } else if (Platform.isIOS) {
        platform = 'ios';
      } else {
        platform = 'unknown';
      }

      // Store location data in Firestore
      await FirebaseFirestore.instance.collection('users').doc(user.id).update({
        'latitude': latitude,
        'longitude': longitude,
        'platform': platform,
        'online': true,
        'lastOnline': Timestamp.now(),
      });
    } catch (e) {
      // Handle errors
      debugPrint('Error activating location: $e');
    }
  }

  static void showSnackbar({
    required BuildContext context,
    required String message,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Center(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
            side: const BorderSide(color: Colors.white, width: 2),
          ),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      );
  }

  static void showLoader(BuildContext context, {String? message}) {
    showDialog(
      context: context,
      builder: (_) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.background),
              const SizedBox(height: 4),
              if (message != null)
                Text(
                  '$message ....',
                  style: GoogleFonts.ptSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  static void showActionDialog({
    required BuildContext context,
    required String title,
    required String content,
    required void Function()? onPressed,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(title),
          content: Text(content),
          actions: <Widget>[
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: TextButton(
                child: const Text(
                  "Cancel",
                  style: TextStyle(color: Colors.black),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
            const SizedBox(width: 20),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: TextButton(
                onPressed: onPressed,
                child: Text(title, style: const TextStyle(color: Colors.black)),
              ),
            ),
          ],
        );
      },
    );
  }
}
