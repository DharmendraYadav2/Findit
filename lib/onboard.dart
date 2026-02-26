import 'package:findit/Login.dart';
import 'package:findit/Signup.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class OnboardingPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: IntroductionScreen(
        pages: [
          PageViewModel(
            title: "Post your lost item",
            body: "Easily share details and pictures of lost items.",
            image: Center(
              child: Lottie.asset('assets/images/Uploading.json',
                  height: screenHeight * 0.35, width: screenWidth * 0.8),
            ),
          ),
          PageViewModel(
            title: "Search found items",
            body: "Browse reported found items nearby.",
            image: Center(
              child: Lottie.asset('assets/images/found.json',
                  height: screenHeight * 0.35, width: screenWidth * 0.8),
            ),
          ),
          PageViewModel(
            title: "Get notified",
            body: "Receive alerts as soon as your item is found.",
            image: Center(
              child: Lottie.asset('assets/images/notifi.json',
                  height: screenHeight * 0.35, width: screenWidth * 0.8),
            ),
          ),
        ],
        showSkipButton: true,
        skip: const Text("Skip"),
        next: const Icon(Icons.arrow_forward),
        done: const Text("Done", style: TextStyle(fontWeight: FontWeight.bold)),
        onDone: () {
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (context) => StLogin()));
        },
        dotsDecorator: const DotsDecorator(
          size: Size(8, 8),
          color: Colors.grey,
          activeSize: Size(16, 8),
          activeShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(25))),
        ),
      ),
    );
  }
}
