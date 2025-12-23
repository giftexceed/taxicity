import 'dart:async';

import 'package:taxicity/model/driver_user_model.dart';
import 'package:taxicity/model/order/driverId_accept_reject.dart';
import 'package:taxicity/model/order_model.dart';
import 'package:taxicity/ui/main_screen/widget/driver_card_widget.dart';
import 'package:flutter/material.dart';

class DriverOfferCard extends StatefulWidget {
  final DriverUserModel driverModel;
  final DriverIdAcceptReject acceptReject;
  final OrderModel orderModel;
  final Color color;
  final VoidCallback onCancel;

  const DriverOfferCard({
    super.key,
    required this.driverModel,
    required this.acceptReject,
    required this.orderModel,
    required this.color,
    required this.onCancel,
  });

  @override
  State<DriverOfferCard> createState() => _DriverOfferCardState();
}

class _DriverOfferCardState extends State<DriverOfferCard> {
  double progress = 1.0; // 100%
  late Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        progress -= 1 / 20; // 20 seconds countdown
        if (progress <= 0) {
          timer.cancel();
          widget.onCancel();
        }
      });
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DriverCardWidget(
            driverModel: widget.driverModel,
            acceptReject: widget.acceptReject,
            orderModel: widget.orderModel,
            color: widget.color,
          ),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            color: Colors.red,
          ),
        ],
      ),
    );
  }
}
