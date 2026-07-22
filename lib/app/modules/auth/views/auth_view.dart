import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:node_mobile/main.dart';
import '../controllers/auth_controller.dart';

class AuthView extends GetView<AuthController> {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('NØDE', textAlign: TextAlign.center, style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: kPrimary, letterSpacing: 4)),
                const SizedBox(height: 4),
                Text('Sign in to continue', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: kSecondary)),
                const SizedBox(height: 40),
                TextField(controller: controller.emailController, keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: 'Email', labelStyle: TextStyle(color: kSecondary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kAccent, width: 2)),
                    prefixIcon: Icon(Icons.email_outlined, color: kSecondary)),
                ),
                const SizedBox(height: 14),
                TextField(controller: controller.passwordController, obscureText: true,
                  decoration: InputDecoration(labelText: 'Password', labelStyle: TextStyle(color: kSecondary),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kAccent, width: 2)),
                    prefixIcon: Icon(Icons.lock_outlined, color: kSecondary)),
                ),
                const SizedBox(height: 20),
                Obx(() => SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value ? null : controller.login,
                    style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    child: controller.isLoading.value ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Sign In', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                )),
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: controller.loginAsGuest,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kSecondary,
                      side: BorderSide(color: kBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Continue as Guest', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                ),
                const SizedBox(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text("Don't have an account?", style: TextStyle(color: kSecondary, fontSize: 13)),
                  TextButton(onPressed: () => Get.toNamed('/register'), child: Text('Sign Up', style: TextStyle(color: kAccent, fontWeight: FontWeight.bold, fontSize: 13))),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
