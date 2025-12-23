import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String? fullName;
  String? id;
  String? email;
  String? loginType;
  String? profilePic;
  String? fcmToken;
  String? countryCode;
  String? phoneNumber;
  String? reviewsCount;
  String? reviewsSum;
  String? walletAmount;
  bool? isActive;
  Timestamp? createdAt;
  dynamic longitude;
  dynamic latitude;
  String? referralId;
  String? referrerId;
  bool? emailVerified;

  UserModel({
    this.fullName,
    this.id,
    this.email,
    this.loginType,
    this.profilePic,
    this.fcmToken,
    this.emailVerified,
    this.countryCode,
    this.phoneNumber,
    this.reviewsCount,
    this.reviewsSum,
    this.walletAmount,
    this.isActive,
    this.createdAt,
    this.latitude,
    this.longitude,
    this.referralId,
    this.referrerId,
  });

  UserModel.fromJson(Map<String, dynamic> json) {
    fullName = json['fullName'] ?? '';
    id = json['id'] ?? '';
    email = json['email'] ?? '';
    loginType = json['loginType'] ?? '';
    profilePic = json['profilePic'] ?? '';
    fcmToken = json['fcmToken'] ?? '';
    countryCode = json['countryCode'] ?? '';
    phoneNumber = json['phoneNumber'] ?? '';
    reviewsCount = json['reviewsCount']?.toString() ?? '0';
    reviewsSum = json['reviewsSum']?.toString() ?? '0';
    walletAmount = json['walletAmount']?.toString() ?? '0';
    isActive = json['isActive'] ?? false;
    emailVerified = json['emailVerified'] ?? false;
    createdAt = json['createdAt'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    referralId = json['referralId'] ?? '';
    referrerId = json['referrerId'] ?? '';
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName ?? '',
      'id': id ?? '',
      'email': email ?? '',
      'loginType': loginType ?? '',
      'profilePic': profilePic ?? '',
      'fcmToken': fcmToken ?? '',
      'countryCode': countryCode ?? '',
      'phoneNumber': phoneNumber ?? '',
      'reviewsCount': reviewsCount ?? '0',
      'reviewsSum': reviewsSum ?? '0',
      'walletAmount': walletAmount ?? '0',
      'isActive': isActive ?? false,
      'emailVerified': emailVerified ?? false,
      'createdAt': createdAt,
      'latitude': latitude ?? 0.0,
      'longitude': longitude ?? 0.0,
      'referralId': referralId ?? '',
      'referrerId': referrerId ?? '',
    };
  }

  // double _parseToDouble(dynamic value) {
  //   if (value is double) return value;
  //   if (value is int) return value.toDouble();
  //   if (value is String) return double.tryParse(value) ?? 0.0;
  //   return 0.0;
  // }
}
