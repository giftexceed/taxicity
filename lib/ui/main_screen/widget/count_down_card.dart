import 'dart:async';
import 'package:taxicity/services/helper.dart';
import 'package:taxicity/widget/texts.dart';
import 'package:flutter/material.dart';

class CountdownCard extends StatefulWidget {
  final int totalSeconds;
  final VoidCallback? onFinished;

  const CountdownCard({super.key, this.totalSeconds = 60, this.onFinished});

  @override
  State<CountdownCard> createState() => _CountdownCardState();
}

class _CountdownCardState extends State<CountdownCard> {
  late int secondsRemaining;
  late double progress;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    secondsRemaining = widget.totalSeconds;
    progress = 1.0;
    _startCountdown();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining > 0) {
        setState(() {
          secondsRemaining--;
          progress = secondsRemaining / widget.totalSeconds;
        });
      } else {
        _timer?.cancel();
        widget.onFinished?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorInvert = Globals.getInvertedColor();

    return Card(
      color: colorInvert,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Row: label + countdown timer
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Accept an offer from a driver",
                  style: labelLarge(context),
                ),
                Text(
                  "${secondsRemaining}s",
                  style: labelLarge(
                    context,
                  ).copyWith(fontWeight: FontWeight.bold, color: Colors.red),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade300,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
