// ignore_for_file: unused_local_variable

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/model/user_model.dart';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/services/firebase_services.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

class ReferralList extends ConsumerStatefulWidget {
  const ReferralList({super.key});

  @override
  ConsumerState<ReferralList> createState() => _ReferralListState();
}

class _ReferralListState extends ConsumerState<ReferralList> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseServices().users
          .where("referrerId", isEqualTo: '${user?.referralId}')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color.fromARGB(255, 1, 24, 13),
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Image.asset('assets/gifs/welcome.gif'),
                ),
                SizedBox(height: 10),
                Text(
                  "When there are referrals they will show up here...",
                  style: headerSmall(context),
                ),
              ],
            ),
          );
        }
        if (!snapshot.hasData) {
          return Center(
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Image.asset('assets/gifs/welcome.gif'),
                ),
                SizedBox(height: 10),
                Text(
                  "When there are referrals they will show up here...",
                  style: headerSmall(context),
                ),
              ],
            ),
          );
        }
        if (snapshot.data!.docs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Image.asset('assets/gifs/welcome.gif'),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "When there are referrals they will show up here...",
                    style: headerSmall(context),
                  ),
                ],
              ),
            ),
          );
        }

        // Map the documents to UserModel instances
        List<UserModel> referredUsers = snapshot.data!.docs.map((doc) {
          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
          return UserModel(
            id: doc.id,
            fullName: data['fullName'] ?? 'User',
            profilePic: data['profilePic'] ?? Constant.userPlaceHolder,
          );
        }).toList();

        int totalInvitedFriends = snapshot.data!.docs.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(left: 15, right: 15),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 1, 24, 13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Friends Invited: $totalInvitedFriends',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    width: 70,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Center(
                      child: Text(
                        'Status',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 350,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: referredUsers.length,
                itemBuilder: (context, index) {
                  var referredUser = referredUsers[index];

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.grey,
                      backgroundImage: NetworkImage(
                        referredUser.profilePic ?? Constant.userPlaceHolder,
                      ),
                    ),
                    title: Text(
                      referredUser.fullName ?? '',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.grey,
                      ),
                    ),
                    trailing: referredUser.isActive == true
                        ? Container(
                            width: 80,
                            padding: const EdgeInsets.only(
                              top: 5,
                              bottom: 5,
                              left: 5,
                              right: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text(
                              'Verified',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          )
                        : Container(
                            width: 80,
                            padding: const EdgeInsets.only(
                              top: 5,
                              bottom: 5,
                              left: 5,
                              right: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text(
                              'Unverified',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
