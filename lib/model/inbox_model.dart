import 'package:cloud_firestore/cloud_firestore.dart';

class InboxModel {
  String? taxicityId;
  String? taxicityName;
  String? taxicityProfileImage;
  String? lastMessage;
  String? orderId;
  String? driverId;
  String? driverName;
  String? driverProfileImage;
  String? lastSenderId;
  Timestamp? createdAt;

  InboxModel({
    this.taxicityId,
    this.taxicityName,
    this.taxicityProfileImage,
    this.lastMessage,
    this.orderId,
    this.driverId,
    this.driverName,
    this.driverProfileImage,
    this.lastSenderId,
    this.createdAt,
  });

  factory InboxModel.fromJson(Map<String, dynamic> parsedJson) {
    return InboxModel(
      taxicityId: parsedJson['taxicityId'] ?? '',
      taxicityName: parsedJson['taxicityName'] ?? '',
      taxicityProfileImage: parsedJson['taxicityProfileImage'] ?? '',
      lastMessage: parsedJson['lastMessage'],
      orderId: parsedJson['orderId'],
      driverId: parsedJson['driverId'] ?? '',
      driverName: parsedJson['driverName'] ?? '',
      driverProfileImage: parsedJson['driverProfileImage'] ?? '',
      lastSenderId: parsedJson['lastSenderId'] ?? '',
      createdAt: parsedJson['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'taxicityId': taxicityId,
      'taxicityName': taxicityName,
      'taxicityProfileImage': taxicityProfileImage,
      'lastMessage': lastMessage,
      'orderId': orderId,
      'driverId': driverId,
      'driverName': driverName,
      'driverProfileImage': driverProfileImage,
      'lastSenderId': lastSenderId,
      'createdAt': createdAt,
    };
  }
}
