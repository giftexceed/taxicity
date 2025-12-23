import 'dart:async';

import 'package:taxicity/model/driver_user_model.dart';
import 'package:taxicity/model/order/driverId_accept_reject.dart';
import 'package:taxicity/ui/main_screen/models/driver_offer_model.dart';
import 'package:taxicity/ui/main_screen/widget/driver_swipe_card.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/constant/collection_name.dart';
import 'package:taxicity/model/order_model.dart';
import 'package:taxicity/utils/fire_store_utils.dart';

class DriverOffersLocalList extends StatefulWidget {
  final String orderId;
  final Color color;

  const DriverOffersLocalList({
    super.key,
    required this.orderId,
    required this.color,
  });

  @override
  State<DriverOffersLocalList> createState() => _DriverOffersLocalListState();
}

class _DriverOffersLocalListState extends State<DriverOffersLocalList> {
  final List<DriverWithOrder> _items = [];
  final Map<String, int> _countdowns = {};
  Timer? _poller;
  Timer? _countdownTicker;
  int _pollSeq = 0;
  bool _disposed = false;

  final int _totalSeconds = 20;

  @override
  void initState() {
    super.initState();
    _pollOnce();
    _poller = Timer.periodic(const Duration(seconds: 5), (_) => _pollOnce());
    _countdownTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed) return;

      final expiredDrivers = <String>[];

      setState(() {
        _countdowns.updateAll((driverId, value) {
          if (value > 0) {
            return value - 1;
          } else {
            expiredDrivers.add(driverId);
            return 0;
          }
        });
      });

      // Reject after countdown finishes
      for (final driverId in expiredDrivers) {
        final item = _items.firstWhere(
          (e) => e.driver.id == driverId,
          orElse: () => null as dynamic,
        );
        _rejectDriver(driverId, item.order);
      }
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _poller?.cancel();
    _countdownTicker?.cancel();
    super.dispose();
  }

  Future<DriverUserModel?> _fetchDriverOnce(String driverId) async {
    try {
      return await FireStoreUtils.getDriverStream(
        driverId,
      ).first.timeout(const Duration(seconds: 5));
    } catch (_) {
      return null;
    }
  }

  Future<DriverIdAcceptReject?> _fetchAcceptRejectOnce(
    String orderId,
    String driverId,
  ) async {
    try {
      return await FireStoreUtils.getAcceptedOrdersStream(
        orderId,
        driverId,
      ).first.timeout(const Duration(seconds: 5));
    } catch (_) {
      return null;
    }
  }

  Future<void> _pollOnce() async {
    final mySeq = ++_pollSeq;

    try {
      final qs = await FirebaseFirestore.instance
          .collection(CollectionName.orders)
          .where("id", isEqualTo: widget.orderId)
          .where("acceptedDriverId", isNull: false)
          .limit(1)
          .get();

      if (qs.docs.isEmpty) {
        if (!_disposed && mySeq == _pollSeq) {
          setState(() => _items.clear());
        }
        return;
      }

      final order = OrderModel.fromJson(qs.docs.first.data());
      final driverIds = (order.acceptedDriverId ?? <String>[]).toList();

      if (driverIds.isEmpty) {
        if (!_disposed && mySeq == _pollSeq) {
          setState(() => _items.clear());
        }
        return;
      }

      final fetched = await Future.wait(
        driverIds.map((driverId) async {
          final driver = await _fetchDriverOnce(driverId);
          if (driver == null) return null;

          final ar = await _fetchAcceptRejectOnce(order.id!, driverId);
          if (ar == null) return null;

          return DriverWithOrder(
            driver: driver,
            acceptReject: ar,
            order: order,
          );
        }),
      );

      final newList = fetched.whereType<DriverWithOrder>().toList();

      if (!_disposed && mySeq == _pollSeq) {
        newList.sort(
          (a, b) => driverIds
              .indexOf(a.driver.id!)
              .compareTo(driverIds.indexOf(b.driver.id!)),
        );

        // Initialize countdown for new drivers
        for (final item in newList) {
          _countdowns.putIfAbsent(item.driver.id!, () => _totalSeconds);
        }

        setState(() {
          _items
            ..clear()
            ..addAll(newList);
        });
      }
    } catch (e) {
      debugPrint('DriverOffersLocalList poll error: $e');
    }
  }

  Future<void> _rejectDriver(String driverId, OrderModel order) async {
    final rejectedList = (order.rejectedDriverId ?? [])..add(driverId);
    final acceptedList = (order.acceptedDriverId ?? [])..remove(driverId);

    final updatedOrder = order
      ..rejectedDriverId = rejectedList
      ..acceptedDriverId = acceptedList;

    await FireStoreUtils.setOrder(updatedOrder);

    setState(() {
      _items.removeWhere((e) => e.driver.id == driverId);
      _countdowns.remove(driverId);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox();

    return ListView.builder(
      key: const PageStorageKey('drivers_local_list'),
      physics: const BouncingScrollPhysics(),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        final remaining = _countdowns[item.driver.id!] ?? _totalSeconds;

        return Dismissible(
          key: ValueKey(item.driver.id),
          direction: DismissDirection.horizontal,
          onDismissed: (_) {
            // Remove the driver locally so Flutter stops rendering it immediately
            setState(() {
              _items.removeWhere((d) => d.driver.id == item.driver.id);
              _countdowns.remove(item.driver.id);
            });

            // Then handle the backend rejection
            _rejectDriver(item.driver.id!, item.order);
          },
          background: Container(color: Colors.transparent),
          secondaryBackground: Container(color: Colors.transparent),
          child: RepaintBoundary(
            child: DriverSwipeCard(
              key: ValueKey(item.driver.id),
              driverModel: item.driver,
              acceptReject: item.acceptReject,
              orderModel: item.order,
              color: widget.color,
              countdownSeconds: remaining,
              totalSeconds: _totalSeconds,
              onReject: () => _rejectDriver(item.driver.id!, item.order),
            ),
          ),
        );
      },
    );
  }
}
