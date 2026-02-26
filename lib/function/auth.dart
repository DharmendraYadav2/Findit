import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:findit/Admin/AdminHome.dart';
import 'package:findit/Student/Home.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

void showSnackbar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
    ),
  );
}

sign_up(BuildContext context, String username, String email,
    String password) async {
  try {
    final credential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await FirebaseFirestore.instance
        .collection("users")
        .doc(credential.user!.uid)
        .set({
      "Username": username,
      "email": email,
      "Role": "student",
      "date": Timestamp.now()
    });

    showSnackbar(context, "Signup successfully");
  } on FirebaseAuthException catch (e) {
    if (e.code == 'weak-password') {
      showSnackbar(context, 'The password provided is too weak.');
    } else if (e.code == 'email-already-in-use') {
      showSnackbar(context, 'Email already registered.');
    }
  } catch (e) {
    print(e);
  }
}

log_in(BuildContext context, String email, String password) async {
  try {
    final credential = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);
    final uid = credential.user?.uid;
    if (uid != null) {
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data();
        final role = data?['Role'].toString().trim();
        final Username = data?['Username'].toString().trim();
        if (role == 'student') {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .update({'lastLogin': FieldValue.serverTimestamp()});

          showSnackbar(context, 'Login successfully');

          Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => St_Home(username: Username),
              ));
        } else {
          showSnackbar(context, 'Access Denied: You are not a student');
        }
      }
    }
  } on FirebaseAuthException catch (e) {
    if (e.code == 'user-not-found') {
      showSnackbar(context, 'No user found for that email.');
    } else if (e.code == 'wrong-password') {
      showSnackbar(context, 'Wrong password provided for that user.');
    } else if (e.code == 'invalid-credential') {
      showSnackbar(context, 'invalid Email');
    } else {
      showSnackbar(context, 'Login failed:');
    }
  }
}

Adminlog_in(BuildContext context, String email, String password) async {
  try {
    final credential = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);
    final uid = credential.user?.uid;
    if (uid != null) {
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data();
        final role = data?['Role'].toString().trim();
        final Username = data?['Username'].toString().trim();

        if (role == 'admin') {
          showSnackbar(context, 'Login successfully');

          Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => Admin_home(
                  username: Username,
                ),
              ));
        } else {
          showSnackbar(context, 'Access Denied: You are not a admin');
          return;
        }
      }
    }
  } on FirebaseAuthException catch (e) {
    if (e.code == 'user-not-found') {
      showSnackbar(context, 'No user found for that email.');
    } else if (e.code == 'wrong-password') {
      showSnackbar(context, 'Wrong password provided for that user.');
    } else if (e.code == 'invalid-credential') {
      showSnackbar(context, 'invalid Email');
    } else if (e.code == 'invalid-email') {
      showSnackbar(context, 'The email address is not valid.');
    } else {
      showSnackbar(context, 'Login failed:');
    }
  }
}
