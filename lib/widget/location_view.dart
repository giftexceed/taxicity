import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/themes/responsive.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dash/flutter_dash.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LocationView extends StatelessWidget {
  final String? sourceLocation;
  final String? destinationLocation;

  const LocationView({
    super.key,
    this.sourceLocation,
    this.destinationLocation,
  });

  @override
  Widget build(BuildContext context) {
    var color = Globals.getColor();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            SvgPicture.asset(
              color == AppColors.white
                  ? 'assets/icons/ic_source_dark.svg'
                  : 'assets/icons/ic_source.svg',
              width: 18,
            ),
            Dash(
              direction: Axis.vertical,
              length: Responsive.height(4, context),
              dashLength: 6,
              dashColor: AppColors.dottedDivider,
            ),
            SvgPicture.asset(
              color == AppColors.white
                  ? 'assets/icons/ic_destination_dark.svg'
                  : 'assets/icons/ic_destination.svg',
              width: 18,
            ),
          ],
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sourceLocation.toString(),
                maxLines: 2,
                style: bodySmall(context),
              ),
              SizedBox(height: Responsive.height(2, context)),
              Text(
                destinationLocation.toString(),
                maxLines: 2,
                style: bodySmall(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
