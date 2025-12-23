import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/controller/login_controller.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/providers/auth_provider.dart';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/ui/auth_screen/forgot_password.dart';
import 'package:taxicity/ui/auth_screen/login_screen.dart';
import 'package:taxicity/ui/main_screen/screens/main_screen.dart';
import 'package:taxicity/widget/app_button.dart';
import 'package:taxicity/widget/core_utils.dart';
import 'package:taxicity/widget/custom_gradient_button.dart';
import 'package:taxicity/widget/label_text_field.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart' as provider;

class SignupScreen extends ConsumerStatefulWidget {
  static const String id = "signup-screen";

  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _emailTextController = TextEditingController();
  final _nameTextController = TextEditingController();
  final _phoneTextController = TextEditingController();
  final _passwordTextController = TextEditingController();
  final _referralIdTextController = TextEditingController();
  String referralId = '';

  String? email;
  String? password;
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool _visible = false;
  bool isRegistration = false;

  @override
  void initState() {
    generateReferralId();
    super.initState();
  }

  void generateReferralId() {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
    const digits = '0123456789';
    final random = Random();

    setState(() {
      referralId =
          List.generate(
            4,
            (_) => letters[random.nextInt(letters.length)],
          ).join() +
          List.generate(5, (_) => digits[random.nextInt(digits.length)]).join();
    });

    debugPrint('ref id $referralId');
  }

  @override
  Widget build(BuildContext context) {
    double sh = MediaQuery.of(context).size.height;
    final LoginController controller = Get.put(LoginController());
    var color = Globals.getColor();
    return Scaffold(
      body: Form(
        key: _formKey,
        child: SafeArea(
          child: SizedBox(
            height: sh,
            child: Container(
              height: sh * 0.9,
              margin: EdgeInsets.only(top: sh * 0.05),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(14.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Sign Up",
                                  style: TextStyle(
                                    fontFamily: 'Anton',
                                    fontSize: 35,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.black,
                                  ),
                                ),
                                const SizedBox(height: 30),
                                Column(
                                  children: [
                                    LabelTextField(
                                      title: "Name",
                                      onChanged: (val) {},
                                      controller: _nameTextController,
                                      prefixIcon: Icon(Icons.person_outline),
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return "Enter your full name";
                                        }
                                        setState(() {
                                          _nameTextController.text = value;
                                          email = value;
                                        });
                                        return null;
                                      },
                                      textInputType: TextInputType.name,
                                      hint: "Name",
                                    ),
                                    SizedBox(height: 20),
                                    LabelTextField(
                                      title: "Phone Number",
                                      hint: "Phone number".tr,
                                      validator: (value) =>
                                          value != null && value.isNotEmpty
                                          ? null
                                          : 'Required',
                                      textInputType: TextInputType.number,
                                      controller: controller
                                          .phoneNumberController
                                          .value,
                                      onChanged: (value) {
                                        _phoneTextController.text = value;
                                      },
                                      prefixIcon: CountryCodePicker(
                                        onChanged: (value) {
                                          controller.countryCode.value = value
                                              .dialCode
                                              .toString();
                                        },
                                        dialogBackgroundColor: color,
                                        initialSelection:
                                            controller.countryCode.value,
                                        comparator: (a, b) => b.name!.compareTo(
                                          a.name.toString(),
                                        ),
                                        flagDecoration: const BoxDecoration(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(2),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 20),
                                    LabelTextField(
                                      title: "Email",
                                      onChanged: (val) {},
                                      controller: _emailTextController,
                                      prefixIcon: Icon(Icons.email_outlined),
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return "Enter your email";
                                        }
                                        setState(() {
                                          _emailTextController.text = value;
                                          email = value;
                                        });
                                        return null;
                                      },
                                      textInputType: TextInputType.emailAddress,
                                      hint: "Email",
                                    ),
                                    SizedBox(height: 20),
                                    LabelTextField(
                                      controller: _referralIdTextController,
                                      title: 'Referral Id (optional)',
                                      textInputType:
                                          TextInputType.streetAddress,
                                      hint: "Enter your referral ID",
                                      prefixIcon: const Icon(
                                        Icons.person_2_outlined,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 20),
                                    LabelTextField(
                                      onSuffixIconPressed: () {
                                        setState(() {
                                          _visible = !_visible;
                                        });
                                      },
                                      title: "Password",
                                      prefixIcon: Icon(Icons.lock_outline),
                                      onChanged: (val) {},
                                      obscureText: _visible == true
                                          ? false
                                          : true,
                                      controller: _passwordTextController,
                                      validator: (value) {
                                        if (value!.isEmpty) {
                                          return 'Password';
                                        }
                                        if (value.length <= 6) {
                                          return 'Password must be more than 6 characters';
                                        }
                                        setState(() {
                                          password = value;
                                        });

                                        return null;
                                      },
                                      textInputType:
                                          TextInputType.visiblePassword,
                                      hint: "Enter your password",
                                      suffixIcon: IconButton(
                                        icon: _visible
                                            ? Icon(
                                                Icons.remove_red_eye_outlined,
                                                color: AppColors.grey2,
                                              )
                                            : Icon(
                                                Icons.visibility_off,
                                                color: AppColors.grey2,
                                              ),
                                        onPressed: () {
                                          setState(() {
                                            _visible = !_visible;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(),
                                    GestureDetector(
                                      onTap: () {
                                        CoreUtils.push(
                                          context,
                                          ForgotPassword(),
                                        );
                                      },
                                      child: Text(
                                        'forgot Password',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.grey2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                AppButton(
                                  isLoading: isLoading,
                                  onPressed: isLoading ? () {} : submitForm,
                                  text: 'Sign In',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Divider(color: AppColors.grey),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                      ),
                                      child: Text(
                                        "Or sign up with",
                                        style: TextStyle(
                                          fontSize: 17,
                                          color: AppColors.grey2,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(color: AppColors.grey),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: sh * 0.03),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 30),
                                width: double.infinity,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () async {
                                          ShowToastDialog.showLoader(
                                            "Please wait".tr,
                                          );
                                          await controller
                                              .signInWithGoogle()
                                              .then((value) {
                                                ShowToastDialog.closeLoader();
                                              });
                                        },
                                        child: CustomGradiantButton(
                                          text: 'Google',
                                          textColor: AppColors.black,
                                          hasIcon: true,
                                          hasBorder: true,
                                          iconWidget: Image.asset(
                                            'assets/icons/ic_google.png',
                                            height: 30,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 15),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () async {
                                          ShowToastDialog.showLoader(
                                            "Please wait".tr,
                                          );
                                          await controller
                                              .signInWithApple()
                                              .then((value) {
                                                ShowToastDialog.closeLoader();
                                              });
                                        },
                                        child: CustomGradiantButton(
                                          hasBorder: true,
                                          text: 'Apple',
                                          textColor: AppColors.black,
                                          hasIcon: true,
                                          iconWidget: Image.asset(
                                            'assets/icons/ic_apple.png',
                                            height: 30,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          RichText(
                            text: TextSpan(
                              text: "Don’t have an account?",
                              style: TextStyle(
                                fontSize: 18,
                                color: AppColors.grey2,
                              ),
                              children: [
                                TextSpan(
                                  text: " Sign In",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      CoreUtils.navigateContext(
                                        context,
                                        LoginScreen(),
                                      );
                                    },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void submitForm() async {
    if (validateAndSave()) {
      final AuthenticationProvider authProvider =
          provider.Provider.of<AuthenticationProvider>(context, listen: false);
      final LoginController controller = Get.put(LoginController());

      try {
        setState(() {
          isLoading = true;
        });
        await authProvider
            .registerUser(
              email: _emailTextController.text,
              password: _passwordTextController.text,
            )
            .then((credential) async {
              final uid = credential!.user!.uid;
              await authProvider.saveUserDatatoDb(
                latitude: 0.0,
                longitude: 0.0,
                id: credential.user!.uid,
                fullName: _nameTextController.text,
                email: _emailTextController.text,
                phoneNumber: _phoneTextController.text,
                countryCode: controller.countryCode.value,
                fcmToken: '',
                loginType: 'email',
                isActive: true,
                createdAt: Timestamp.now(),
                profilePic: Constant.userPlaceHolder,
                reviewsCount: "0.0",
                reviewsSum: "0.0",
                walletAmount: "0",
                referralId: referralId.toString(),
                referrerId: _referralIdTextController.text.isEmpty
                    ? '726102'
                    : _referralIdTextController.text,
              );
              final docSnapshot = await FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .get();

              if (docSnapshot.exists) {
                final userModel = UserModel.fromJson(docSnapshot.data()!);
                ref.read(userProvider.notifier).setUser(userModel);
              }
              setState(() {
                isLoading = false;
                isRegistration = true;
              });
              if (mounted) {
                CoreUtils.pushReplace(context, MainScreen());
              }
            });
      } catch (e) {
        debugPrint("Gone $e");
        debugPrint(authProvider.error);
        if (mounted) {
          CoreUtils.showSnackbar(
            context: context,
            message: "${authProvider.error}",
          );
        }

        setState(() {
          isLoading = false;
        });
        throw Exception(e);
      }
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  bool validateAndSave() {
    final form = _formKey.currentState;
    if (form!.validate()) {
      form.save();
      return true;
    } else {
      return false;
    }
  }
}
