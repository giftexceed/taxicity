// ignore_for_file: unused_field, prefer_final_fields, unused_local_variable, no_leading_underscores_for_local_identifiers

import 'package:taxicity/providers/auth_provider.dart';
import 'package:taxicity/services/firebase_services.dart';
import 'package:taxicity/widget/app_button.dart';
import 'package:taxicity/widget/core_utils.dart';
import 'package:taxicity/widget/label_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ForgotPassword extends StatefulWidget {
  static const String id = 'reset-password';

  const ForgotPassword({super.key});
  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final _formKey = GlobalKey<FormState>();

  var _phoneNumberTextController = TextEditingController();
  var _emailTextController = TextEditingController();
  var _passwordTextController = TextEditingController();
  var _confirmPasswordTextController = TextEditingController();

  FirebaseServices _firebaseServices = FirebaseServices();

  String? phoneNumber;
  String? password;
  String? userName;
  String? email;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthenticationProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reset Password'),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Column(
                        // mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Recover your password',
                            style: TextStyle(fontFamily: 'Anton', fontSize: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'Forgot Password? ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            TextSpan(
                              text:
                                  "To reset your password please provide your email address.",
                              style: TextStyle(color: Colors.black87),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Column(
                        children: [
                          LabelTextField(
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Enter your email address';
                              }
                              setState(() {
                                _emailTextController.text = value;
                                email = value;
                              });
                              return null;
                            },
                            textInputType: TextInputType.emailAddress,
                            hint: "Enter your email address",
                            prefixIcon: const Icon(Icons.email),
                            title: 'Email Address',
                          ),
                        ],
                      ),
                      const SizedBox(height: 10 / 2),
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 30),
                        child: AppButton(
                          isLoading: _isLoading,
                          text: "Reset",
                          onPressed: () async {
                            setState(() {
                              _isLoading = true;
                            });

                            if (validateAndSave()) {
                              //go to reset button area

                              await FirebaseAuth.instance
                                  .sendPasswordResetEmail(
                                    email: _emailTextController.text,
                                  )
                                  .then((value) {
                                    Future.delayed(
                                      const Duration(seconds: 2),
                                      () {
                                        setState(() {
                                          _isLoading = false;
                                        });
                                        CoreUtils.showSnackbar(
                                          context: context,
                                          message:
                                              "Password reset link sent to your email successfully.",
                                        );
                                      },
                                    );
                                  })
                                  .catchError((error, stackTrace) {
                                    if (mounted) {
                                      CoreUtils.showSnackbar(
                                        context: context,
                                        message: "Error resetting password",
                                      );
                                      setState(() {
                                        _isLoading = false;
                                      });
                                      return;
                                    }
                                  });
                            } else {
                              setState(() {
                                _isLoading = false;
                              });

                              CoreUtils.showSnackbar(
                                context: context,
                                message: 'Error resetting password',
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
