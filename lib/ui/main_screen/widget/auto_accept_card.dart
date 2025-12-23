import 'package:taxicity/services/helper.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';

class AutoAcceptCard extends StatelessWidget {
  final double price;
  final bool isEnabled;
  final ValueChanged<bool> onToggle;

  const AutoAcceptCard({
    super.key,
    required this.price,
    required this.isEnabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final colorInvert = Globals.getInvertedColor();

    return Card(
      color: colorInvert,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.send, size: 24, color: Colors.blue),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Automatically accept the nearest driver for NGN$price",
                style: labelLarge(context),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Switch(value: isEnabled, onChanged: onToggle),
          ],
        ),
      ),
    );
  }
}
