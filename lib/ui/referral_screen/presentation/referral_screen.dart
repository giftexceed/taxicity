// ignore_for_file: unused_local_variable

import 'package:taxicity/controller/profile_controller.dart';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/ui/referral_screen/widget/landing_top.dart';
import 'package:taxicity/ui/referral_screen/widget/referral_balance.dart';
import 'package:taxicity/ui/referral_screen/widget/referral_list.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

class ReferralScreen extends ConsumerStatefulWidget {
  static const String id = "referrals";
  const ReferralScreen({super.key});

  @override
  ConsumerState<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends ConsumerState<ReferralScreen> {
  late ProfileController controller;
  bool visible = false;
  String friendId = '';
  String referralId = '';
  final amountController = TextEditingController();
  final pinController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool validateAndSave() {
    final form = _formKey.currentState;
    if (form!.validate()) {
      form.save();
      return true;
    } else {
      return false;
    }
  }

  void copyToClipboard(String text) {
    setState(() {
      Clipboard.setData(ClipboardData(text: text));

      Get.snackbar("Message", "'Copied to clipboard'");
    });
  }

  @override
  void initState() {
    super.initState();
    controller = Get.put(ProfileController());
    final user = ref.read(userProvider);
    referralId = user?.referralId ?? '';
  }

  @override
  Widget build(BuildContext context) {
    double sh = MediaQuery.of(context).size.height;

    var color = Globals.getColor();
    var colorInverted = Globals.getInvertedColor();

    return Scaffold(
      body: Form(
        key: _formKey,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: LandingTop(referral: referralId, controller: controller),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 15,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          color: colorInverted,
                          child: DefaultTabController(
                            length: 2,
                            child: Column(
                              children: [
                                TabBar(
                                  indicatorPadding: const EdgeInsets.all(5),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  indicator: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(color: Colors.black),
                                  ),
                                  labelStyle: labelLarge(
                                    context,
                                  ).invert(context),
                                  unselectedLabelColor: color,
                                  tabs: [
                                    Container(
                                      padding: const EdgeInsets.only(
                                        left: 10,
                                        right: 10,
                                      ),
                                      child: const Tab(text: 'Friends Invited'),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.only(
                                        left: 10,
                                        right: 10,
                                      ),
                                      child: const Tab(text: 'Total Earnings'),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: sh * 0.5,
                                  child: TabBarView(
                                    children: [
                                      ReferralList(),
                                      ReferralBalance(),
                                    ],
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
