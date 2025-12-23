import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/controller/profile_controller.dart';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/button_them.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:taxicity/themes/text_field_them.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final ProfileController controller;

  late final TextEditingController fullNameController;
  late final TextEditingController phoneNumberController;
  late final TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    controller = Get.find<ProfileController>();

    final user = ref.read(userProvider);
    fullNameController = TextEditingController(text: user?.fullName);
    phoneNumberController = TextEditingController(text: user?.phoneNumber);
    emailController = TextEditingController(text: user?.email);
  }

  @override
  void dispose() {
    fullNameController.dispose();
    phoneNumberController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final color = Globals.getColor();
    final colorInverted = Globals.getInvertedColor();

    final image = user?.profilePic ?? '';
    final placeholder = Constant.userPlaceHolder;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: Responsive.width(45, context),
              width: Responsive.width(100, context),
              color: AppColors.primary,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    bottom: 50,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(23),
                      child: Obx(() {
                        if (controller.profileImage.value.isNotEmpty &&
                            File(controller.profileImage.value).existsSync()) {
                          return Image.file(
                            File(controller.profileImage.value),
                            height: Responsive.width(30, context),
                            width: Responsive.width(30, context),
                            fit: BoxFit.cover,
                          );
                        }

                        return CachedNetworkImage(
                          imageUrl: image.isEmpty ? placeholder : image,
                          height: Responsive.width(30, context),
                          width: Responsive.width(30, context),
                          fit: BoxFit.cover,
                        );
                      }),
                    ),
                  ),
                  Positioned(
                    bottom: 50,
                    right: Responsive.width(36, context),
                    child: InkWell(
                      onTap: () => buildBottomSheet(context, controller, ref),
                      child: ClipOval(
                        child: Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(8),
                          child: SvgPicture.asset(
                            'assets/icons/ic_edit_profile.svg',
                            width: 12,
                            height: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Transform.translate(
                offset: const Offset(0, -22),
                child: Container(
                  decoration: BoxDecoration(
                    color: colorInverted,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(25),
                      topRight: Radius.circular(25),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextFieldThem.buildTextFiled(
                          context,
                          hintText: 'Full name',
                          controller: fullNameController,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: phoneNumberController,
                          enabled: false,
                          style: bodyMedium(context),
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: color == AppColors.white
                                ? AppColors.darkTextField
                                : AppColors.textField,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                            prefixStyle: bodyMedium(context),
                            suffixStyle: bodyMedium(context),
                            prefixIcon: CountryCodePicker(
                              onChanged: (_) {},
                              textStyle: bodyMedium(context),
                              initialSelection: user?.countryCode ?? 'NG',
                              flagDecoration: const BoxDecoration(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(2),
                                ),
                              ),
                              showCountryOnly: false,
                              showOnlyCountryWhenClosed: false,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: BorderSide(
                                color: color == AppColors.white
                                    ? AppColors.darkTextFieldBorder
                                    : AppColors.textFieldBorder,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFieldThem.buildTextFiled(
                          context,
                          hintText: 'Email',
                          controller: emailController,
                          enable: false,
                        ),
                        const SizedBox(height: 20),
                        ButtonThem.buildButton(
                          context,
                          title: 'Update Profile',
                          onPress: () async {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Profile updated successfully"),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

buildBottomSheet(
  BuildContext context,
  ProfileController controller,
  WidgetRef ref,
) {
  return showModalBottomSheet(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return SizedBox(
            height: Responsive.height(22, context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Text(
                    "Please Select".tr,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () => controller.pickFile(
                              ref: ref,
                              source: ImageSource.camera,
                            ),
                            icon: const Icon(Icons.camera_alt, size: 32),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 3),
                            child: Text("Camera".tr),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () => controller.pickFile(
                              ref: ref,
                              source: ImageSource.gallery,
                            ),
                            icon: const Icon(
                              Icons.photo_library_sharp,
                              size: 32,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: 3),
                            child: Text("Gallery".tr),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
