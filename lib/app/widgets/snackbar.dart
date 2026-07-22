import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:node_mobile/main.dart';

void showSnackbar(String title, String message, {bool isError = false}) {
  Get.snackbar(
    title,
    message,
    backgroundColor: isError ? Colors.red.shade50 : Colors.white,
    colorText: isError ? Colors.red.shade700 : kPrimary,
    borderRadius: 8,
    margin: const EdgeInsets.all(12),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    duration: const Duration(seconds: 2),
    animationDuration: const Duration(milliseconds: 200),
    forwardAnimationCurve: Curves.easeOut,
    reverseAnimationCurve: Curves.easeIn,
    snackPosition: SnackPosition.TOP,
    borderWidth: 1,
    borderColor: isError ? Colors.red.shade200 : kBorder,
    boxShadows: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
}
