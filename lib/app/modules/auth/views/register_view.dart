import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:node_mobile/main.dart';
import '../controllers/auth_controller.dart';

class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('New Account', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kPrimary)),
                const SizedBox(height: 28),
                _field(controller.fullNameController, 'Full Name', Icons.person_outlined),
                const SizedBox(height: 14),
                _field(controller.emailController, 'Email', Icons.email_outlined),
                const SizedBox(height: 14),
                _field(controller.noHpController, 'Phone Number', Icons.phone_outlined),
                const SizedBox(height: 14),
                _field(controller.passwordController, 'Password', Icons.lock_outlined, obscure: true),
                const SizedBox(height: 24),
                Obx(() => SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value ? null : controller.register,
                    style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    child: controller.isLoading.value ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Sign Up', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                )),
                const SizedBox(height: 12),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('Already have an account?', style: TextStyle(color: kSecondary, fontSize: 13)),
                  TextButton(onPressed: Get.back, child: Text('Sign In', style: TextStyle(color: kAccent, fontWeight: FontWeight.bold, fontSize: 13))),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String l, IconData i, {bool obscure = false}) {
    return TextField(controller: c, obscureText: obscure,
      decoration: InputDecoration(labelText: l, labelStyle: TextStyle(color: kSecondary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kAccent, width: 2)),
        prefixIcon: Icon(i, color: kSecondary)),
    );
  }
}
