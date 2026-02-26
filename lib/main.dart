import 'package:findit/Admin/AdminHome.dart';
import 'package:findit/Admin/Report.dart';
import 'package:findit/Admin/approve.dart';
import 'package:findit/Admin/manageuser.dart';
import 'package:findit/Forget.dart';
import 'package:findit/Login.dart';
import 'package:findit/Student/Home.dart';
import 'package:findit/Student/lost.dart';
import 'package:findit/Student/view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'verifyemail.dart';

import 'Signup.dart';
import 'onboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: StLogin());
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body:
            Container() // This trailing comma makes auto-formatting nicer for build methods.
        );
  }
}
