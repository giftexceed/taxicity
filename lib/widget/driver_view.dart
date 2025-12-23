import 'package:cached_network_image/cached_network_image.dart';
import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/model/driver_user_model.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DriverView extends StatefulWidget {
  final String driverId;
  final String amount;

  const DriverView({super.key, required this.driverId, required this.amount});

  @override
  State<DriverView> createState() => _DriverViewState();
}

class _DriverViewState extends State<DriverView> {
  late Future<DriverUserModel?> _driverFuture;

  @override
  void initState() {
    super.initState();
    // Fetch once when widget is created
    _driverFuture = FireStoreUtils.getDriver(widget.driverId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DriverUserModel?>(
      future: _driverFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Constant.loader();
        }

        final driver = snapshot.data;
        final imageUrl = driver?.profilePic ?? Constant.userPlaceHolder;
        final name = driver?.fullName ?? "Unknown Driver";
        final reviewCount = driver?.reviewsCount?.toString() ?? "0";
        final reviewSum = driver?.reviewsSum?.toString() ?? "0";

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(10)),
              child: CachedNetworkImage(
                height: 50,
                width: 50,
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Constant.loader(),
                errorWidget: (context, url, error) =>
                    Image.network(Constant.userPlaceHolder),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 22,
                        color: AppColors.ratingColour,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        Constant.calculateReview(
                          reviewCount: reviewCount,
                          reviewSum: reviewSum,
                        ),
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              "NGN${widget.amount}",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        );
      },
    );
  }
}
