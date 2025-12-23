import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController extends GetxController {
  RxBool isLoading = true.obs;
  Rx<UserModel> userModel = UserModel().obs;

  Rx<TextEditingController> fullNameController = TextEditingController().obs;
  Rx<TextEditingController> emailController = TextEditingController().obs;
  Rx<TextEditingController> phoneNumberController = TextEditingController().obs;
  RxString countryCode = "+1".obs;

  @override
  void onInit() {
    // TODO: implement onInit
    getData();
    super.onInit();
  }

  getData() async {
    await FireStoreUtils.getUserProfile(FireStoreUtils.getCurrentUid()).then((
      value,
    ) {
      if (value != null) {
        userModel.value = value;

        phoneNumberController.value.text = userModel.value.phoneNumber
            .toString();
        countryCode.value = userModel.value.countryCode.toString();
        emailController.value.text = userModel.value.email.toString();
        fullNameController.value.text = userModel.value.fullName.toString();
        profileImage.value = userModel.value.profilePic.toString();
        isLoading.value = false;
      }
    });
  }

  final ImagePicker _imagePicker = ImagePicker();
  RxString profileImage = "".obs;

  Future pickFile({required ImageSource source, required WidgetRef ref}) async {
    try {
      final user = ref.watch(userProvider);
      XFile? image = await _imagePicker.pickImage(source: source);

      if (image == null) return;

      // Upload to Firebase Storage
      final file = File(image.path);
      final uid = user?.id;
      if (uid == null) {
        ShowToastDialog.showToast("User not logged in");
        return;
      }

      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profileImage')
          .child('$uid.jpg');

      await storageRef.putFile(file);
      final downloadurl = await storageRef.getDownloadURL();

      // Update Firestore user document
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'profilePic': downloadurl,
      });

      // Update local values
      user?.profilePic = downloadurl;
      profileImage.value = file.path;

      Get.back();
    } on PlatformException catch (e) {
      ShowToastDialog.showToast("Failed to Pick: \n$e");
    } catch (e) {
      ShowToastDialog.showToast("Error: $e");
    }
  }
}
