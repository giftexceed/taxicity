import 'package:taxicity/controller/profile_controller.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/button_them.dart';
import 'package:taxicity/ui/profile_screen/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

class LandingTop extends ConsumerWidget {
  final ProfileController controller;
  final String referral;
  const LandingTop({
    super.key,
    required this.controller,
    required this.referral,
  });

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Referral code copied!")));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final referralCode = referral;
    final sh = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              /// 🔵 Top Incentive Banner
              Container(
                height: sh * 0.45,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(15),
                    bottomRight: Radius.circular(15),
                  ),
                ),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: SizedBox(
                        height: sh * 0.12,
                        child: Image.asset(
                          'assets/icons/car.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Invite Friends & Businesses",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Earn 1% for life when you refer a friend, they fund their wallet and complete a ride.",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: AppColors.white,
                            ),
                          ),

                          const SizedBox(height: 20),

                          /// 🟠 Referral Code Card
                          GestureDetector(
                            onTap: () =>
                                _copyToClipboard(context, referralCode),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withValues(alpha: .2),
                                    blurRadius: 5,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    referralCode,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.content_copy,
                                    color: Colors.black,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          /// 🔴 Share Button
                          ButtonThem.buildButton(
                            context,
                            title: "REFER FRIEND",
                            onPress: () =>
                                buildBottomSheet(context, controller, ref),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              /// 🟡 Description and Instructions
            ],
          ),
        ),
      ),
    );
  }

  Widget buildStepRow(
    BuildContext context,
    String icon,
    String title,
    Color bg,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .10),
                  blurRadius: 5,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(10),
            child: SvgPicture.asset(icon, width: 22, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Text(title, style: GoogleFonts.poppins(color: AppColors.white)),
        ],
      ),
    );
  }
}
