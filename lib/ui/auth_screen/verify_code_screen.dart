import 'dart:async';
import 'dart:developer';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/services/firebase_services.dart';
import 'package:taxicity/services/services.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/ui/main_screen/screens/main_screen.dart';
import 'package:taxicity/widget/app_button.dart';
import 'package:taxicity/widget/core_utils.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VerificationCodeScreen extends ConsumerStatefulWidget {
  const VerificationCodeScreen({super.key});

  @override
  ConsumerState<VerificationCodeScreen> createState() =>
      _VerificationCodeScreenState();
}

class _VerificationCodeScreenState
    extends ConsumerState<VerificationCodeScreen> {
  final TextEditingController _hiddenController = TextEditingController();
  String enteredPin = "";
  bool isPinVisible = false;
  int remainingSeconds = 60;
  Timer? countdownTimer;
  final FocusNode _pinFocusNode = FocusNode();
  String _currentOtp = '';
  String email = '';
  String uid = '';

  @override
  void initState() {
    super.initState();
    getOtp();
    startTimer();
    _hiddenController.addListener(() {
      if (_hiddenController.text.length <= 6) {
        setState(() {
          enteredPin = _hiddenController.text;
        });
      } else {
        _hiddenController.text = enteredPin;
      }
    });
  }

  getOtp() async {
    final user = ref.read(userProvider);
    setState(() {
      email = user?.email ?? '';
      uid = user?.id ?? '';
    });
    log('message email $email uid $uid');
    final newOtp = await Services.sendOtp(email);
    _currentOtp = newOtp ?? '';
  }

  void startTimer() {
    countdownTimer?.cancel();
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        setState(() {
          remainingSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    _hiddenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double sh = MediaQuery.of(context).size.height;
    final double sw = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('Verify Otp', style: headerMedium(context)),
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        child: SizedBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                width: double.infinity,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    const Text(
                      'Verification',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.black,
                        ),
                        children: [
                          const TextSpan(text: 'Enter the 6 digit pin for '),
                          TextSpan(
                            text: email,
                            style: const TextStyle(color: AppColors.blue),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Hidden TextField
                    Opacity(
                      opacity: 0,
                      child: TextFormField(
                        focusNode: _pinFocusNode,
                        onTapOutside: (event) {
                          !_pinFocusNode.hasFocus
                              ? FocusScope.of(
                                  context,
                                ).requestFocus(_pinFocusNode)
                              : FocusScope.of(context).unfocus();
                        },
                        autofocus: true,
                        controller: _hiddenController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        style: const TextStyle(color: Colors.transparent),
                        decoration: const InputDecoration(counterText: ''),
                      ),
                    ),

                    // PIN Display
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        6,
                        (index) => GestureDetector(
                          onTap: () {
                            !_pinFocusNode.hasFocus
                                ? FocusScope.of(
                                    context,
                                  ).requestFocus(_pinFocusNode)
                                : FocusScope.of(context).unfocus();
                          },
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: sh * 0.01),
                            width: sw * 0.1,
                            height: sw * 0.1,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.0),
                              gradient: const LinearGradient(
                                colors: [AppColors.primary, AppColors.grey],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                            child: Container(
                              margin: EdgeInsets.all(sh * 0.003),
                              width: sw * 0.14,
                              height: sw * 0.14,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.0),
                                color: Colors.black,
                              ),
                              child: Center(
                                child: Text(
                                  (index < enteredPin.length)
                                      ? isPinVisible
                                            ? enteredPin[index]
                                            : enteredPin[index]
                                      : ' ',
                                  style: TextStyle(
                                    fontSize: sh * 0.025,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Left: Resend link
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 13),
                            children: [
                              const TextSpan(
                                text: ("Didn't get a code?"),
                                style: TextStyle(color: AppColors.black),
                              ),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: GestureDetector(
                                  onTap: remainingSeconds <= 0
                                      ? () async {
                                          final res = await _resendOtp();
                                          if (res) {
                                            setState(() {
                                              remainingSeconds = 60;
                                              startTimer();
                                            });
                                          }
                                        }
                                      : () {},
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 5,
                                    ),
                                    child: Text(
                                      ("Resend"),
                                      style: TextStyle(
                                        color: AppColors.blue,
                                        fontSize: 12,
                                        fontStyle: FontStyle.italic,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.none,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Right: Timer
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 13),
                            children: [
                              const TextSpan(
                                text: "Time Left: ",
                                style: TextStyle(color: AppColors.black),
                              ),
                              TextSpan(
                                text:
                                    "${remainingSeconds.toString().padLeft(2, '0')}:00",
                                style: const TextStyle(color: AppColors.blue),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Continue button
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        onPressed: () {
                          _verifyEmail();
                        },
                        text: ("continue"),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  void _verifyEmail() async {
    if (enteredPin.length < 6) {
      CoreUtils.showSnackbar(context: context, message: 'Must be 6 digits');
      return;
    }

    if (enteredPin == _currentOtp) {
      await FirebaseServices().users.doc(uid).update({'emailVerified': true});
      CoreUtils.showSnackbar(context: context, message: 'Email verified');
      CoreUtils.pushReplace(context, MainScreen());

      // Navigate forward or show success UI
    } else {
      CoreUtils.showSnackbar(context: context, message: 'OTP mismatch');
    }
  }

  Future<bool> _resendOtp() async {
    try {
      final newOtp = await Services.sendOtp(email);
      if (newOtp != null) {
        setState(() {
          _currentOtp = newOtp;
        });
        CoreUtils.showSnackbar(context: context, message: 'New OTP sent');
        return true;
      } else {
        CoreUtils.showSnackbar(
          context: context,
          message: 'Failed to resend OTP',
        );
        return false;
      }
    } catch (e) {
      CoreUtils.showSnackbar(context: context, message: 'Error: $e');
      return false;
    }
  }
}
