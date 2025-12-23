import 'package:taxicity/services/helper.dart';
import 'package:flutter/material.dart';

class ReferralBalance extends StatelessWidget {
  const ReferralBalance({super.key});

  @override
  Widget build(BuildContext context) {
    final Color color = Globals.getColor();

    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10, bottom: 10),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              color: color,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total earned Balance',
                    style: TextStyle(fontSize: 10, color: Colors.white),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Text("NGN", style: const TextStyle(fontSize: 10)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
