import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Services {
  static Future<String?> sendOtp(String userEmail) async {
    final url = Uri.parse('https://cruooze-otp.onrender.com/otp/send');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'email': userEmail}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('OTP sent successfully: ${response.body}');

        final json = jsonDecode(response.body);
        final otp = json['otp'] as String?;

        if (otp != null) {
          return otp;
        } else {
          debugPrint('OTP not found in response.');
          return null;
        }
      } else {
        debugPrint(
            'Failed to send OTP: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Error sending OTP: $e');
      return null;
    }
  }
}
