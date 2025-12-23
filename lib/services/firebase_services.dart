import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseServices {
  User? user = FirebaseAuth.instance.currentUser;
  CollectionReference music = FirebaseFirestore.instance.collection('music');
  CollectionReference market = FirebaseFirestore.instance.collection('market');
  CollectionReference users = FirebaseFirestore.instance.collection('users');
  CollectionReference sort = FirebaseFirestore.instance.collection('sort');
  CollectionReference check = FirebaseFirestore.instance.collection('check');
  CollectionReference data = FirebaseFirestore.instance.collection('data');
  CollectionReference sme = FirebaseFirestore.instance.collection('sme');
  CollectionReference station =
      FirebaseFirestore.instance.collection('station');
  CollectionReference messages =
      FirebaseFirestore.instance.collection('messages');
  CollectionReference post = FirebaseFirestore.instance.collection('post');
  CollectionReference verified =
      FirebaseFirestore.instance.collection('verified');
  CollectionReference complaints =
      FirebaseFirestore.instance.collection('complaints');
  CollectionReference community =
      FirebaseFirestore.instance.collection('community');
  CollectionReference comment =
      FirebaseFirestore.instance.collection('comment');
  CollectionReference version =
      FirebaseFirestore.instance.collection('version');
  CollectionReference chat = FirebaseFirestore.instance.collection('chat');

  //create users
  Future<void> createUser(Map<String, dynamic> values) async {
    String id = values['id'];
    await users.doc(id).set(values);
  }

  //create post
  Future<void> createPost(Map<String, dynamic> values) async {
    String id = values['id'];
    await post.doc(id).set(values);
  }

  Future<void> createComplaiints(Map<String, dynamic> values) async {
    await complaints.doc().set(values);
  }

  //create market
  Future<void> createMarket(Map<String, dynamic> values) async {
    String id = values['id'];
    await market.doc(id).set(values);
  }

  //create market
  Future<void> createListing(Map<String, dynamic> values) async {
    String id = values['id'];
    await market.doc(id).set(values).then((value) {
      users.doc(id).update({'merchant': true});
    });
  }

  //create comment
  Future<void> createComment(Map<String, dynamic> values) async {
    String id = values['id'];
    await comment.doc(id).set(values);
  }

  //create comment
  Future<void> createReply(Map<String, dynamic> values) async {
    String postId = values['postId'];
    String id = values['id'];
    await comment.doc(postId).collection(id).doc().set(values);
  }

  //create community
  Future<void> createCommunity(Map<String, dynamic> values) async {
    String id = values['name'];

    var communityDoc = await community.doc(id).get();
    if (communityDoc.exists) {
      throw "Community already exists!";
    }

    await community.doc(id).set(values);
  }

  //create r chat
  Future<void> createReceiverChat(Map<String, dynamic> values) async {
    String senderId = values['senderId'];
    String receiverId = values['receiverId'];
    String messageId = values['messageId'];

    await users
        .doc(receiverId)
        .collection('chats')
        .doc(senderId)
        .collection('messages')
        .doc(messageId)
        .set(values);
  }

  //create s chat
  Future<void> createSenderChat(Map<String, dynamic> values) async {
    String senderId = values['senderId'];
    String receiverId = values['receiverId'];
    String messageId = values['messageId'];

    await users
        .doc(senderId)
        .collection('chats')
        .doc(receiverId)
        .collection('messages')
        .doc(messageId)
        .set(values);
  }
}
