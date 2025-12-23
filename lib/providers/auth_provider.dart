import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taxicity/services/firebase_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

class AuthenticationProvider extends ChangeNotifier {
  FirebaseServices firebaseServices = FirebaseServices();
  String? name;
  String? password;
  String? email;
  String? accountType;
  String? profileImage;
  String? error = '';

  // register users
  Future<UserCredential?> registerUser({
    String? email,
    String? password,
  }) async {
    this.email = email;
    this.password;
    notifyListeners();
    UserCredential? userCredential;
    try {
      userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email!, password: password!);
    } on FirebaseAuthException catch (e) {
      error = e.code;
      notifyListeners();

      if (e.code == 'weak-password') {
        error = 'The password provided is too weak.';
        notifyListeners();
      } else if (e.code == 'email-already-in-use') {
        error = 'The email address is already in use by another account.';
        // print('error is $error');
        notifyListeners();
      } else {
        error = 'An error occured.';
      }
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
    return userCredential;
  }

  //Login
  Future<UserCredential?> loginAccount(email, password) async {
    this.email = email;
    notifyListeners();
    UserCredential? userCredential;
    try {
      userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      error = e.code;
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
      // print(error);
    }
    return userCredential;
  }

  //Logout
  Future<void> logOut() async {
    notifyListeners();

    try {
      await FirebaseAuth.instance.signOut();

      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  //reset device
  Future<UserCredential?> resetDevice(email, password) async {
    this.email = email;
    UserCredential? userCredential;
    try {
      userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      error = e.code;
    } catch (e) {
      error = e.toString();
      // print(error);
    }
    return userCredential;
  }

  //save user to database
  saveUserDatatoDb({
    required String id,
    required String fullName,
    required String email,
    required String phoneNumber,
    required String countryCode,
    required String fcmToken,
    required String loginType,
    required double longitude,
    required double latitude,
    required bool isActive,
    required Timestamp createdAt,
    String? referralId,
    String? referrerId,
    String? profilePic,
    String reviewsCount = "0.0",
    String reviewsSum = "0.0",
    String walletAmount = "0",
  }) {
    firebaseServices.createUser({
      'id': id,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
      'fcmToken': fcmToken,
      'loginType': loginType,
      'longitude': longitude,
      'latitude': latitude,
      'isActive': isActive,
      'createdAt': createdAt,
      'profilePic': profilePic,
      'reviewsCount': reviewsCount,
      'reviewsSum': reviewsSum,
      'walletAmount': walletAmount,
      'referralId': referralId,
      'referrerId': referrerId,
    });
    notifyListeners();
  }

  //save comment to db
  saveComment({
    String? id,
    String? text,
    String? postId,
    String? profilePic,
    String? userId,
    String? username,
    String? createdAt,
  }) {
    firebaseServices.createComment({
      'id': id,
      'text': text,
      'postId': postId,
      'profilePic': profilePic,
      'userId': userId,
      'username': username,
      'createdAt': createdAt,
    });
    notifyListeners();
  }

  //save reply to db
  saveReply({
    String? id,
    String? text,
    String? postId,
    String? profilePic,
    String? userId,
    String? username,
    String? createdAt,
  }) {
    firebaseServices.createReply({
      'id': id,
      'text': text,
      'postId': postId,
      'profilePic': profilePic,
      'userId': userId,
      'username': username,
      'createdAt': createdAt,
    });
    notifyListeners();
  }

  //save r chat to db
  saveReceiverChat({
    required String text,
    required String senderImage,
    required String senderId,
    required String senderName,
    required String timeSent,
    required String receiverId,
    required String date,
    required String audio,
    // String? type,
    required String messageId,
    required bool isSeen,
    required List<dynamic> imageUrls,
  }) {
    firebaseServices.createReceiverChat({
      'text': text,
      'senderImage': senderImage,
      'senderId': senderId,
      'receiverId': receiverId,
      'senderName': senderName,
      'timeSent': timeSent,
      'date': date,
      'audio': audio,
      // 'type': type,
      'messageId': messageId,
      'isSeen': isSeen,
      'imageUrls': imageUrls,
    });
    notifyListeners();
  }

  //save s chat to db
  saveSenderChat({
    required String text,
    required String receiverImage,
    required String receiverId,
    required String senderId,
    required String date,
    required String audio,
    required String receiverName,
    required String timeSent,
    // String? type,
    required String messageId,
    required bool isSeen,
    required List<dynamic> imageUrls,
  }) {
    firebaseServices.createSenderChat({
      'text': text,
      'receiverImage': receiverImage,
      'receiverId': receiverId,
      'senderId': senderId,
      'receiverName': receiverName,
      'timeSent': timeSent,
      'date': date,
      'audio': audio,
      // 'type': type,
      'messageId': messageId,
      'isSeen': isSeen,
      'imageUrls': imageUrls,
    });
    notifyListeners();
  }
}
