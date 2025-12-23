import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/model/inbox_model.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:taxicity/ui/chat_screen/chat_screen.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var color = Globals.getColor();
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: Responsive.width(6, context),
              width: Responsive.width(100, context),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('chat')
                        .where(
                          "taxicityId",
                          isEqualTo: FireStoreUtils.getCurrentUid(),
                        )
                        .orderBy('createdAt', descending: true)
                        .snapshots(), // Real-time updates
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Constant.loader(); // Your custom loader widget
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset('assets/icons/car.png', height: 80),
                              SizedBox(height: 30),
                              Text(
                                "No Conversation found".tr,
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final docs = snapshot.data!.docs;

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data =
                              docs[index].data() as Map<String, dynamic>;
                          final inboxModel = InboxModel.fromJson(data);

                          return InkWell(
                            onTap: () async {
                              final taxicity =
                                  await FireStoreUtils.getUserProfile(
                                    inboxModel.taxicityId.toString(),
                                  );
                              final driver = await FireStoreUtils.getDriver(
                                inboxModel.driverId.toString(),
                              );

                              if (taxicity != null && driver != null) {
                                Get.to(
                                  ChatScreens(
                                    driverId: driver.id,
                                    taxicityId: taxicity.id,
                                    taxicityName: taxicity.fullName,
                                    taxicityProfileImage: taxicity.profilePic,
                                    driverName: driver.fullName,
                                    driverProfileImage: driver.profilePic,
                                    orderId: inboxModel.orderId,
                                    token: driver.fcmToken,
                                  ),
                                );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: color == AppColors.white
                                      ? AppColors.darkContainerBackground
                                      : AppColors.containerBackground,
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                  border: Border.all(
                                    color: color == AppColors.white
                                        ? AppColors.darkContainerBorder
                                        : AppColors.containerBorder,
                                    width: 0.5,
                                  ),
                                  boxShadow: color == AppColors.white
                                      ? null
                                      : [
                                          BoxShadow(
                                            color: Colors.grey.withOpacity(0.5),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                  ),
                                  child: ListTile(
                                    leading: ClipOval(
                                      child: CachedNetworkImage(
                                        width: 40,
                                        height: 40,
                                        imageUrl:
                                            inboxModel.driverProfileImage ?? '',
                                        imageBuilder:
                                            (context, imageProvider) =>
                                                Container(
                                                  decoration: BoxDecoration(
                                                    image: DecorationImage(
                                                      image: imageProvider,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                ),
                                        errorWidget: (context, url, error) =>
                                            Image.network(
                                              Constant.userPlaceHolder,
                                              fit: BoxFit.cover,
                                            ),
                                      ),
                                    ),
                                    title: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            inboxModel.taxicityName ?? '',
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          Constant.dateFormatTimestamp(
                                            inboxModel.createdAt,
                                          ),
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                    subtitle: Text(
                                      "Ride Id : #${inboxModel.orderId}".tr,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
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
