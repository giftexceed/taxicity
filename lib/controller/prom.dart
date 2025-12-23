import 'package:flutter/material.dart';

class ProminentDisclosureDialog extends StatelessWidget {
  const ProminentDisclosureDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Location Permission'),
      content: Text(
          'This app needs to access your location so that you can use the following features:\n\n* Find nearby restaurants\n* Get directions to your destination\n* Track your fitness progress\n\nWe use your location data even when the app is closed or not in use to provide these features. You can change your location permissions at any time in your device settings.'),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text('Deny'),
        ),
        TextButton(
          onPressed: () {
            // Grant the location permission.
            Navigator.of(context).pop();
          },
          child: Text('Allow'),
        ),
      ],
    );
  }
}
