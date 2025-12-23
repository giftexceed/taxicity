import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LabelTextField extends StatelessWidget {
  final String title;
  final Widget? suffixIcon;
  final Color? invertedColor;
  final String hint;
  final bool obscureText;
  final Widget? prefixIcon;
  final int? maxLines;
  final bool? filled;
  final bool? showBorders;
  final void Function(String)? onChanged;
  final TextEditingController? controller;
  final bool? enabled;
  final bool readOnly;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final TextInputType? textInputType;
  final void Function()? onSuffixIconPressed;
  final IconData? suffixIconData;
  final String? prefixText;
  final void Function()? onTap;
  const LabelTextField({
    super.key,
    required this.title,
    required this.hint,
    this.controller,
    this.prefixIcon,
    this.textInputType,
    this.maxLines = 1,
    this.validator,
    this.obscureText = false,
    this.suffixIcon,
    this.inputFormatters,
    this.onChanged,
    this.invertedColor,
    this.onSuffixIconPressed,
    this.suffixIconData,
    this.enabled,
    this.readOnly = false,
    this.prefixText,
    this.filled,
    this.showBorders,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: tabStyle(context)),
                const SizedBox(height: 5),
              ],
            ),
          Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
            child: TextFormField(
              onTap: onTap,
              inputFormatters: inputFormatters,
              validator: validator,
              enabled: enabled,
              keyboardType: textInputType,
              obscureText: obscureText,
              onChanged: onChanged,
              maxLines: maxLines,
              autofocus: false,
              readOnly: readOnly,
              cursorColor: Colors.grey,
              controller: controller,
              style: TextStyle(
                color: AppColors.black,
                fontSize: 20,
                fontWeight: FontWeight.normal,
              ),
              decoration: InputDecoration(
                prefixText: prefixText,
                prefixStyle: TextStyle(
                  color: Colors.blueGrey.shade300,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                fillColor: AppColors.grey.withValues(alpha: 0.3),
                filled: filled ?? true,
                prefixIcon: prefixIcon,
                hintText: hint,
                suffixIcon: IconButton(
                  onPressed: onSuffixIconPressed ?? () {},
                  icon: Icon(suffixIconData),
                ),
                suffixIconColor: invertedColor,
                hintStyle: const TextStyle(
                  color: Colors.black45,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 13,
                  horizontal: 8,
                ),
                border: OutlineInputBorder(
                  borderSide: showBorders != null
                      ? const BorderSide()
                      : BorderSide.none,
                  borderRadius: const BorderRadius.all(Radius.circular(15)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
