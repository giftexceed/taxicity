import 'package:flutter/material.dart';

class TripHistoryPage extends StatelessWidget {
  const TripHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF6F1A),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.close, color: Colors.black),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Trip History',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            // Body container
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    children: [
                      // Filter Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'History',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1C1C1C),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: const Row(
                              children: [
                                Text(
                                  'This Month',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Icon(Icons.keyboard_arrow_down_rounded,
                                    color: Colors.white),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Trip Items
                      const TripCard(
                        from: 'State Park',
                        to: 'Home',
                        startTime: '7:34 AM',
                        endTime: '7:48 AM',
                        name: 'Michael Bracewell',
                        price: '800',
                      ),
                      const SizedBox(height: 12),
                      const TripCard(
                        from: 'Home',
                        to: 'Office',
                        startTime: '6.30 AM',
                        endTime: '6.47 AM',
                        name: 'David Willey',
                        price: '2000',
                      ),
                      const SizedBox(height: 12),
                      const TripCard(
                        from: 'OM University',
                        to: 'Home',
                        startTime: '11:24 AM',
                        endTime: '11:52 AM',
                        name: 'Wayne Parnell',
                        price: '3000',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TripCard extends StatelessWidget {
  final String from, to, startTime, endTime, name, price;

  const TripCard({
    super.key,
    required this.from,
    required this.to,
    required this.startTime,
    required this.endTime,
    required this.name,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          // Top route section
          Padding(
            padding:
                const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    const Icon(Icons.circle_outlined,
                        color: Color(0xFFFF6F1A), size: 20),
                    Container(
                      width: 2,
                      height: 16,
                      color: Colors.grey.shade300,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                    ),
                    const Icon(Icons.location_on,
                        color: Color(0xFFFF3F74), size: 20),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(from,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: Colors.black)),
                          Text(startTime,
                              style: TextStyle(
                                  color: Colors.grey.shade600, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(to,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: Colors.black)),
                          Text(endTime,
                              style: TextStyle(
                                  color: Colors.grey.shade600, fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          // Bottom driver info section
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 12),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 20,
                  backgroundColor: Color(0xFFD9D9D9),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1C1C1C))),
                      const SizedBox(height: 2),
                      const Row(
                        children: [
                          Icon(Icons.star, color: Color(0xFFFFC107), size: 16),
                          SizedBox(width: 4),
                          Text('4.9',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),
                const Text('Price',
                    style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(width: 4),
                Text(price,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
              ],
            ),
          )
        ],
      ),
    );
  }
}
