import 'package:taxicity/controller/main_screen_controller.dart';
import 'package:taxicity/themes/app_colors.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SearchDialog extends StatefulWidget {
  final VoidCallback onContinue;

  const SearchDialog({super.key, required this.onContinue});

  @override
  State<SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<SearchDialog> {
  final controller = Get.put(MainScreenController());
  final focusNodeSource = FocusNode();
  final focusNodeDest = FocusNode();

  final List<String> recentPlaces = [];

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

  @override
  void initState() {
    super.initState();
    _fetchNearbyPickupSuggestions();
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

  Future<List<String>> searchGooglePlaces(String query) async {
    if (query.isEmpty) return [];

    const apiKey = "";
    final url =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$query&key=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final predictions = data["predictions"] as List;
      return predictions
          .map((p) => p["description"] as String)
          .take(5)
          .toList();
    } else {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Enter your route', style: headerMedium(context)),
                const SizedBox(height: 20),
                if (controller.selectedCarLabel.value == 'Ride')
                  TextFormField(
                    controller: controller.sourceLocationController.value,
                    focusNode: focusNodeSource,
                    style: bodyMedium(context),
                    cursorColor: AppColors.primary,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.radio_button_checked,
                        color: Colors.green,
                      ),
                      hintText: 'From',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade500),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade500),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) async {
                      if (value.length < 3) return;
                      final results = await searchGooglePlaces(value);
                      setState(() {
                        recentPlaces
                          ..clear()
                          ..addAll(results);
                      });
                    },
                  ),
                const SizedBox(height: 20),

                // TO
                Obx(() {
                  return TextFormField(
                    controller: controller.destinationLocationController.value,
                    focusNode: focusNodeDest,
                    style: bodyMedium(context),
                    cursorColor: AppColors.primary,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                      ),
                      hintText: 'To',
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade500),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade500),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) async {
                      if (value.length < 3) return;
                      final results = await searchGooglePlaces(value);
                      setState(() {
                        recentPlaces
                          ..clear()
                          ..addAll(results);
                      });
                    },
                  );
                }),
                const SizedBox(height: 20),

                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: ListView.builder(
                    itemCount: recentPlaces.length,
                    itemBuilder: (context, index) {
                      final place = recentPlaces[index];
                      return ListTile(
                        leading: const Icon(
                          Icons.access_time,
                          color: Colors.grey,
                        ),
                        title: Text(
                          place,
                          style: bodyMedium(context),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          "Tap to select",
                          style: labelMedium(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () {
                          if (focusNodeSource.hasFocus) {
                            // User is typing in the FROM field
                            controller.sourceLocationController.value.text =
                                place;
                          } else if (focusNodeDest.hasFocus) {
                            // User is typing in the TO field
                            controller.destinationLocationController.value
                                .text = place;
                            Navigator.pop(context);
                            widget.onContinue();
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
