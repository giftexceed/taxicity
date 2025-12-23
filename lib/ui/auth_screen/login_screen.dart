import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/show_toast_dialog.dart';
import 'package:taxicity/controller/login_controller.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/providers/auth_provider.dart';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/ui/auth_screen/forgot_password.dart';
import 'package:taxicity/ui/auth_screen/signup_screen.dart';
import 'package:taxicity/ui/auth_screen/verify_code_screen.dart';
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

class LoginScreen extends ConsumerStatefulWidget {
  static const String id = "login-screen";

  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailTextController = TextEditingController();
  final _passwordTextController = TextEditingController();

  String? email;
  String? password;
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool _visible = false;
  bool isRegistration = false;

  @override
  Widget build(BuildContext context) {
    double sh = MediaQuery.of(context).size.height;
    final AuthenticationProvider authProvider =
        provider.Provider.of<AuthenticationProvider>(context, listen: false);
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
                                Text(
                                  "Sign In",
                                  style: TextStyle(
                                    fontFamily: 'Anton',
                                    fontSize: 35,
                                    fontWeight: FontWeight.w600,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(height: 30),
                                Column(
                                  children: [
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
                                      onSuffixIconPressed: () {
                                        setState(() {
                                          _visible = !_visible;
                                        });
                                      },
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
                                  onPressed: isLoading
                                      ? () {}
                                      : () async {
                                          if (validateAndSave()) {
                                            setState(() {
                                              isLoading = true;
                                            });
                                            authProvider
                                                .loginAccount(email, password)
                                                .then((userCredential) async {
                                                  if (userCredential != null &&
                                                      context.mounted) {
                                                    final uid = userCredential
                                                        .user!
                                                        .uid;
                                                    final docSnapshot =
                                                        await FirebaseFirestore
                                                            .instance
                                                            .collection('users')
                                                            .doc(uid)
                                                            .get();

                                                    if (docSnapshot.exists) {
                                                      final userModel =
                                                          UserModel.fromJson(
                                                            docSnapshot.data()!,
                                                          );
                                                      ref
                                                          .read(
                                                            userProvider
                                                                .notifier,
                                                          )
                                                          .setUser(userModel);
                                                      if (userModel
                                                              .emailVerified ==
                                                          false) {
                                                        CoreUtils.pushReplace(
                                                          context,
                                                          VerificationCodeScreen(),
                                                        );
                                                        CoreUtils.showSnackbar(
                                                          context: context,
                                                          message:
                                                              'Kindly verify your email address',
                                                        );
                                                      } else {
                                                        CoreUtils.pushReplace(
                                                          context,
                                                          MainScreen(),
                                                        );
                                                        CoreUtils.showSnackbar(
                                                          context: context,
                                                          message:
                                                              'Login successful!',
                                                        );
                                                      }
                                                    }
                                                  } else {
                                                    setState(() {
                                                      isLoading = false;
                                                    });
                                                    CoreUtils.showSnackbar(
                                                      context: context,
                                                      message:
                                                          '${authProvider.error}',
                                                    );
                                                  }
                                                });
                                          } else {
                                            setState(() {
                                              isLoading = false;
                                            });
                                          }
                                        },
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
                                        "Or sign in with",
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
                                  text: " Sign Up",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      CoreUtils.navigateContext(
                                        context,
                                        SignupScreen(),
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
