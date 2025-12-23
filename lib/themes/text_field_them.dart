import 'package:taxicity/services/helper.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TextFieldThem {
  const TextFieldThem({Key? key});

  static buildTextFiled(
    BuildContext context, {
    required String hintText,
    required TextEditingController controller,
    TextInputType keyBoardType = TextInputType.text,
    bool enable = true,
    int maxLine = 1,
    bool showBorder = true,
  }) {
    var color = Globals.getColor();
    var colorInverted = Globals.getInvertedColor();

    return TextFormField(
      controller: controller,
      textAlign: TextAlign.start,
      enabled: enable,
      keyboardType: keyBoardType,
      maxLines: maxLine,
      style: GoogleFonts.poppins(color: colorInverted),
      decoration: InputDecoration(
        filled: true,
        fillColor: color,
        contentPadding: EdgeInsets.only(
          left: 10,
          right: 10,
          top: maxLine == 1 ? 0 : 10,
        ),
        disabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.grey2.withValues(alpha: 0.5)),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.grey2.withValues(alpha: 0.5)),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.grey2.withValues(alpha: 0.5)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: color, width: 1),
        ),
        border: UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.grey2.withValues(alpha: 0.5)),
        ),
        hintText: hintText,
        hintStyle: GoogleFonts.poppins(color: colorInverted, fontSize: 14),
      ),
    );
  }

  static buildTextFiledWithPrefixIcon(
    BuildContext context, {
    required String hintText,
    required TextEditingController controller,
    required Widget prefix,
    TextInputType keyBoardType = TextInputType.text,
    bool enable = true,
  }) {
    var color = Globals.getColor();

    return TextFormField(
      controller: controller,
      textAlign: TextAlign.start,
      enabled: enable,
      keyboardType: keyBoardType,
      style: GoogleFonts.poppins(color: color),
      decoration: InputDecoration(
        prefix: prefix,
        filled: true,
        fillColor: AppColors.textField,
        contentPadding: const EdgeInsets.only(left: 10, right: 10),
        disabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: AppColors.darkContainerBorder.withValues(alpha: 1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: AppColors.darkContainerBorder.withValues(alpha: 1),
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: AppColors.darkContainerBorder.withValues(alpha: 1),
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: AppColors.darkContainerBorder.withValues(alpha: 1),
          ),
        ),
        hintText: hintText,
        hintStyle: GoogleFonts.poppins(color: color, fontSize: 14),
      ),
    );
  }

  static buildTextFiledWithSuffixIcon(
    BuildContext context, {
    required String hintText,
    required TextEditingController controller,
    required Widget suffixIcon,
    TextInputType keyBoardType = TextInputType.text,
    bool enable = true,
  }) {
    var color = Globals.getColor();

    return TextFormField(
      controller: controller,
      textAlign: TextAlign.start,
      enabled: enable,
      keyboardType: keyBoardType,
      style: GoogleFonts.poppins(color: color),
      decoration: InputDecoration(
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: AppColors.textField,
        contentPadding: const EdgeInsets.only(left: 10, right: 10),
        disabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: AppColors.textFieldBorder.withValues(alpha: 1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: AppColors.textFieldBorder.withValues(alpha: 1),
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: AppColors.textFieldBorder.withValues(alpha: 1),
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(
            color: AppColors.textFieldBorder.withValues(alpha: 1),
          ),
        ),
        hintText: hintText,
      ),
    );
  }
}
