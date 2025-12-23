import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DriverAvatarStack extends StatefulWidget {
  const DriverAvatarStack({super.key});

  @override
  State<DriverAvatarStack> createState() => _DriverAvatarStackState();
}

class _DriverAvatarStackState extends State<DriverAvatarStack> {
  final double _radius = 16;
  final double _overlap = 20;

  final List<String> _allDrivers = [];
  final List<String> _currentDrivers = [];
  Timer? _timer;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _fetchDriverAvatars();
  }

  Future<void> _fetchDriverAvatars() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('driverAvatars').get();

      _allDrivers.addAll(snapshot.docs.map((doc) => doc['imageUrl'] as String));

      int avatarCount = 4 + _random.nextInt(10); // 4..13
      avatarCount = min(avatarCount, _allDrivers.length);

      final shuffled = List<String>.from(_allDrivers)..shuffle(_random);
      final List<String> selectedAvatars = shuffled.take(avatarCount).toList();

      // Start timer to gradually add avatars
      int index = 0;
      _timer = Timer.periodic(const Duration(milliseconds: 600), (timer) {
        if (index >= selectedAvatars.length) {
          _timer?.cancel();
          return;
        }
        setState(() {
          _currentDrivers.add(selectedAvatars[index]);
          index++;
        });
      });
    } catch (e) {
      debugPrint('Error fetching driver avatars: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int maxAvatars = 4;
    int extraCount = _currentDrivers.length > maxAvatars
        ? _currentDrivers.length - maxAvatars
        : 0;

    List<String> avatarsToShow = _currentDrivers.take(maxAvatars).toList();

    final double totalWidth =
        ((avatarsToShow.length + (extraCount > 0 ? 1 : 0)) * _overlap) +
            _radius;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Center(
              child: Text(
                '${_currentDrivers.length} drivers have seen your request...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(fontSize: 12),
              ),
            ),
          ),
          const SizedBox(width: 5),
          SizedBox(
            height: _radius * 2,
            width: totalWidth,
            child: Stack(
              children: [
                for (int i = 0; i < avatarsToShow.length; i++)
                  Positioned(
                    left: i * _overlap,
                    child: CircleAvatar(
                      radius: _radius,
                      backgroundImage: NetworkImage(avatarsToShow[i]),
                    ),
                  ),
                if (extraCount > 0)
                  Positioned(
                    left: avatarsToShow.length * _overlap,
                    child: CircleAvatar(
                      radius: _radius,
                      backgroundColor: Colors.grey[400],
                      child: Text(
                        '+$extraCount',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
