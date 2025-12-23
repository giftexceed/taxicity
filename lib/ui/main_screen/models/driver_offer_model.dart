import 'package:taxicity/model/driver_user_model.dart';
import 'package:taxicity/model/order/driverId_accept_reject.dart';
import 'package:taxicity/model/order_model.dart';

class DriverOfferData {
  final OrderModel order;
  final DriverUserModel driver;
  final DriverIdAcceptReject acceptReject;

  DriverOfferData({
    required this.order,
    required this.driver,
    required this.acceptReject,
  });
}

class DriverWithOrder {
  final DriverUserModel driver;
  final DriverIdAcceptReject acceptReject;
  final OrderModel order;

  DriverWithOrder({
    required this.driver,
    required this.acceptReject,
    required this.order,
  });
}
