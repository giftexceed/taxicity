import 'package:taxicity/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/collection_name.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/ui/auth_screen/welcome_screen.dart';
import 'package:taxicity/ui/main_screen/screens/main_screen.dart';
import 'package:taxicity/utils/Preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../ui/newonboarding.dart';

import 'package:flutter_spinkit/flutter_spinkit.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    handleStartup(ref); // pass ref to controller
  }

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

      Get.offAll(() => const MainScreen());
    } catch (e) {
      debugPrint("Splash error: $e");
      Get.offAll(() => const WelcomeScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Image(image: AssetImage("assets/images/app_logo.png"), width: 100),
            SizedBox(height: 50),
            SpinKitChasingDots(color: Colors.orange, size: 70),
          ],
        ),
      ),
    );
  }
}
