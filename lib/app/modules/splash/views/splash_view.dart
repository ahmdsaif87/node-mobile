import 'package:flutter/material.dart';
import 'package:node_mobile/main.dart';
import 'package:get/get.dart';
import '../controllers/splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('NØDE', style: TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: kPrimary, letterSpacing: 6)),
            SizedBox(height: 8),
            Text('Electronics Store', style: TextStyle(fontSize: 13, color: kSecondary, letterSpacing: 3)),
          ],
        ),
      ),
    );
  }
}
