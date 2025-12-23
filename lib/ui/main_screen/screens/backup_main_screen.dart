import 'dart:async';
import 'dart:ui' as ui;
import 'package:taxicity/controller/main_screen_controller.dart';
import 'package:taxicity/model/order_model.dart';
import 'package:taxicity/providers/user_provider.dart';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/ui/main_screen/screens/accept_driver_offer.dart';
import 'package:taxicity/ui/main_screen/screens/offer_success.dart';
import 'package:taxicity/ui/main_screen/widget/driver_offer_list.dart';
import 'package:taxicity/ui/main_screen/widget/find_destination.dart';
import 'package:taxicity/ui/main_screen/screens/find_driver.dart';
import 'package:taxicity/utils/custom_drawer.dart';
import 'package:taxicity/utils/fire_store_utils.dart';
import 'package:taxicity/widget/core_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart' show rootBundle;

class BackupMainScreen extends ConsumerStatefulWidget {
  const BackupMainScreen({super.key});

  @override
  ConsumerState<BackupMainScreen> createState() => _BackupMainScreenState();
}

class _BackupMainScreenState extends ConsumerState<BackupMainScreen> {
  final LatLng _initialPosition = const LatLng(10.5297, 7.4385);
  final mainController = Get.put(MainScreenController());
  GoogleMapController? mapController;
  BitmapDescriptor? _carIcon;
  final Set<Marker> _carMarkers = {};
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
    _loadCarIcon();
    _addDummyCars();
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

  void _fetchNearbyPickupSuggestions() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      final mainPlace = placemarks.first;
      final mainAddress =
          "${mainPlace.name}, ${mainPlace.street}, ${mainPlace.subLocality}, ${mainPlace.locality}";
      final mainController = Get.put(MainScreenController());
      mainController.sourceLocationController.value.text = mainAddress;

      final suggestions = <String>[];
      for (int i = 0; i < 2; i++) {
        final offset = 0.0005 * i;
        final nearby = await placemarkFromCoordinates(
          position.latitude + offset,
          position.longitude + offset,
        );
        final place = nearby.first;
        suggestions.add(
          "${place.name}, ${place.street}, ${place.subLocality}, ${place.locality}",
        );
      }

      setState(() {
        recentPlaces
          ..clear()
          ..addAll(suggestions.whereType<String>());
      });
    } catch (e) {
      debugPrint("Failed to fetch nearby suggestions: $e");
    }
  }

  void _loadCarIcon() async {
    final byteData = await rootBundle.load('assets/icons/car.png');
    final codec = await ui.instantiateImageCodec(
      byteData.buffer.asUint8List(),
      targetWidth: 96,
    );
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final byteDataPng = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = byteDataPng!.buffer.asUint8List();
    final bitmap = BitmapDescriptor.fromBytes(bytes);
    setState(() {
      _carIcon = bitmap;
    });
  }

  void _addDummyCars() {
    List<LatLng> carPositions = [
      LatLng(6.602, 3.351),
      LatLng(6.6015, 3.352),
      LatLng(6.6012, 3.353),
      LatLng(6.6022, 3.3505),
    ];
    for (int i = 0; i < carPositions.length; i++) {
      _carMarkers.add(
        Marker(
          markerId: MarkerId('car_$i'),
          position: carPositions[i],
          icon: _carIcon ?? BitmapDescriptor.defaultMarker,
        ),
      );
    }
  }

  void _addMarker(LatLng userLocation) {
    final user = ref.read(userProvider);
    CoreUtils().updateLocation(user!);
    _markers.add(
      Marker(
        markerId: const MarkerId("user_location"),
        position: userLocation,
        icon: BitmapDescriptor.defaultMarker,
        infoWindow: InfoWindow(
          title: user.fullName ?? '',
          snippet: user.phoneNumber ?? '',
        ),
      ),
    );
    setState(() {});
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
                _addMarker(userLocation);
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
