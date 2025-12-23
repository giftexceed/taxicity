import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/collection_name.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/ui/auth_screen/verify_code_screen.dart';
import 'package:taxicity/ui/auth_screen/welcome_screen.dart';
import 'package:taxicity/ui/main_screen/screens/main_screen.dart';
import 'package:taxicity/utils/Preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

import '../ui/newonboarding.dart';

class SplashController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> handleStartup(WidgetRef ref) async {
    await Future.delayed(const Duration(seconds: 2));

    final finishedOnboarding = Preferences.getBoolean(
      Preferences.isFinishOnBoardingKey,
    );
    if (!finishedOnboarding) {
      Get.offAll(() => const LatestOnboarding());
      return;
    }

    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      Get.offAll(() => const WelcomeScreen());
      return;
    }

    try {
      final doc = await _firestore
          .collection(CollectionName.users)
          .doc(firebaseUser.uid)
          .get();

      if (!doc.exists) {
        Get.offAll(() => const WelcomeScreen());
        return;
      }

      final userModel = UserModel.fromJson(doc.data()!);
      ref.read(userProvider.notifier).setUser(userModel);

      if (userModel.emailVerified == true) {
        Get.offAll(() => const MainScreen());
      } else {
        Get.offAll(() => const VerificationCodeScreen());
      }
    } catch (e) {
      debugPrint("Splash error: $e");
      Get.offAll(() => const WelcomeScreen());
    }
  }
}
