import 'dart:async';
import 'dart:convert';
import 'package:taxicity/controller/main_screen_controller.dart';
import 'package:taxicity/model/order_model.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/ui/main_screen/screens/accept_driver_offer.dart';
import 'package:taxicity/ui/main_screen/screens/offer_success.dart';
import 'package:taxicity/ui/main_screen/widget/driver_offer_list.dart';
import 'package:taxicity/ui/main_screen/widget/find_destination.dart';
import 'package:taxicity/ui/main_screen/screens/find_driver.dart';
import 'package:taxicity/utils/custom_drawer.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  final LatLng _initialPosition = const LatLng(10.5297, 7.4385);
  final mainController = Get.put(MainScreenController());
  GoogleMapController? mapController;
  final Set<Marker> _markers = {};
  bool mapIsReady = false;

  final fromController = TextEditingController();
  final toController = TextEditingController();
  final pageController = PageController();

  final List<String> recentPlaces = [];

  // Countdown tracking
  final Map<String, int> _countdowns = {};
  final Map<String, Timer> _timers = {};

  @override
  void initState() {
    super.initState();
    _fetchNearbyPickupSuggestions();
  }

  @override
  void dispose() {
    fromController.dispose();
    toController.dispose();
    pageController.dispose();
    _timers.values.forEach((t) => t.cancel());
    super.dispose();
  }

  Future<String?> reverseGeocode(double lat, double lng) async {
    const apiKey = "";
    final url =
        "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey";

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'OK') {
        final results = data['results'] as List;

        // Prefer street addresses over plus codes
        final streetResult = results.firstWhere((r) {
          final types = List<String>.from(r['types']);
          return types.contains("street_address") ||
              types.contains("premise") ||
              types.contains("route");
        }, orElse: () => results.first);

        return streetResult['formatted_address'];
      }
    }
    return null;
  }

  void _fetchNearbyPickupSuggestions() async {
    try {
      final position = await Geolocator.getCurrentPosition();

      final suggestions = <String>[];
      for (int i = 0; i < 5; i++) {
        final offsetLat = position.latitude + (0.0005 * i);
        final offsetLng = position.longitude + (0.0005 * i);
        final address = await reverseGeocode(offsetLat, offsetLng);
        if (address != null) {
          suggestions.add(address);
        }
      }

      setState(() {
        recentPlaces
          ..clear()
          ..addAll(suggestions);
      });
    } catch (e) {
      debugPrint("Failed to fetch nearby suggestions: $e");
    }
  }

  void startCountdown(String driverId, OrderModel order) {
    if (_countdowns.containsKey(driverId)) return;
    _countdowns[driverId] = 20;

    _timers[driverId] = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _countdowns[driverId] = (_countdowns[driverId]! - 1);
      });
      if (_countdowns[driverId]! <= 0) {
        timer.cancel();
        _rejectDriver(driverId, order);
      }
    });
  }

  void _rejectDriver(String driverId, OrderModel order) async {
    _countdowns.remove(driverId);
    _timers[driverId]?.cancel();

    final rejectedList = (order.rejectedDriverId ?? [])..add(driverId);
    final acceptedList = (order.acceptedDriverId ?? [])..remove(driverId);

    final updatedOrder = order
      ..rejectedDriverId = rejectedList
      ..acceptedDriverId = acceptedList;

    await FireStoreUtils.setOrder(updatedOrder);
  }

  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final color = Globals.getColor();
    var size = Globals.size(context);

    return Scaffold(
      key: scaffoldKey,
      drawer: CustomAppDrawer(),
      body: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              onMapCreated: (controller) async {
                mapController = controller;
                mapIsReady = true;
                final position = await Geolocator.getCurrentPosition();
                final userLocation = LatLng(
                  position.latitude,
                  position.longitude,
                );
                mapController!.animateCamera(
                  CameraUpdate.newLatLngZoom(userLocation, 14.0),
                );
              },
              markers: _markers,
              initialCameraPosition: CameraPosition(
                target: _initialPosition,
                zoom: 14.0,
              ),
            ),
          ),
          PageView(
            controller: pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              FindDestination(
                pageController: pageController,
                recentPlaces: recentPlaces,
              ),
              FindDriver(pageController: pageController),
              AcceptDriverOffer(pageController: pageController),
              OfferSuccessScreen(pageController: pageController),
            ],
          ),
          Positioned(
            top: 50,
            left: 20,
            child: GestureDetector(
              onTap: () => scaffoldKey.currentState?.openDrawer(),
              child: const CircleAvatar(
                backgroundColor: Colors.white,
                radius: 25,
                child: Icon(Icons.menu, color: Colors.black),
              ),
            ),
          ),
          Obx(() {
            return Positioned(
              top: 20,
              right: 15,
              child: Container(
                color: Colors.transparent,
                height: size.height * .5,
                width: size.width * 0.85,
                child: DriverOffersLocalList(
                  orderId: mainController.orderId.value,
                  color: color,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
