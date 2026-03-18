import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {

  UserModel? currentUser;

  // LOGIN
  Future<bool> login(String username, String password) async {

    final snapshot = await FirebaseFirestore.instance
        .collection("users")
        .where("username", isEqualTo: username)
        .where("password", isEqualTo: password)
        .get();

    if (snapshot.docs.isNotEmpty) {

      final doc = snapshot.docs.first;

      currentUser = UserModel.fromMap(
        doc.id,
        doc.data(),
      );

      notifyListeners();
      return true;
    }

    return false;
  }

  // REGISTER
  Future<bool> register(String username, String password) async {

    final checkUser = await FirebaseFirestore.instance
        .collection("users")
        .where("username", isEqualTo: username)
        .get();

    if (checkUser.docs.isNotEmpty) {
      return false;
    }

    await FirebaseFirestore.instance.collection("users").add({
      "username": username,
      "password": password,
      "role": "user"
    });

    return true;
  }

  // RESET PASSWORD
  Future<bool> resetPassword(String username, String newPassword) async {
    final snapshot = await FirebaseFirestore.instance
        .collection("users")
        .where("username", isEqualTo: username)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final docId = snapshot.docs.first.id;
      await FirebaseFirestore.instance
          .collection("users")
          .doc(docId)
          .update({"password": newPassword});
      return true;
    }

    return false;
  }

  bool get isAdmin => currentUser?.role == "admin";

  void logout() {
    currentUser = null;
    notifyListeners();
  }
}