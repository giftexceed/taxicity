import 'package:taxicity/themes/app_colors.dart';
import 'package:flutter/material.dart';

class CustomGradiantButton extends StatelessWidget {
  final String text;
  final Color textColor;
  final bool hasBorder;
  final bool hasIcon;
  final Widget? iconWidget;
  final double padding;
  const CustomGradiantButton({
    super.key,
    required this.text,
    this.hasBorder = false,
    this.hasIcon = false,
    this.iconWidget,
    this.textColor = AppColors.white,
    this.padding = 15,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: padding),
      width: double.infinity,
      decoration: BoxDecoration(
        border: hasBorder ? Border.all(color: AppColors.col) : null,
        borderRadius: BorderRadius.circular(20),
        gradient: hasBorder
            ? null
            : const LinearGradient(
                colors: [
                  Color(0xFFF76F96),
                  Color(0xFFF66D95),
                  Color(0xFFEB507E),
                  Color(0xFFE64375),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          hasIcon ? iconWidget ?? Icon(Icons.abc) : SizedBox.shrink(),
          SizedBox(width: 10),
          Text(
            text,
            style: TextStyle(
              fontSize: 15,
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
