import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../routes/app_pages.dart';
import 'package:node_mobile/app/widgets/snackbar.dart';

class AuthController extends GetxController {
  var emailController = TextEditingController();
  var passwordController = TextEditingController();
  var fullNameController = TextEditingController();
  var noHpController = TextEditingController();
  var isLoading = false.obs;

  final isLoggedIn = ApiService.isLoggedIn.obs;
  final currentUserName = (ApiService.userName ?? '').obs;
  final currentUserEmail = (ApiService.userEmail ?? '').obs;

  @override
  void onInit() {
    super.onInit();
    isLoggedIn.value = ApiService.isLoggedIn;
    currentUserName.value = ApiService.userName ?? '';
    currentUserEmail.value = ApiService.userEmail ?? '';
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final pass = passwordController.text;

    if (email.isEmpty || !email.contains('@')) {
      showSnackbar('Validation', 'Enter a valid email address', isError: true);
      return;
    }
    if (pass.isEmpty || pass.length < 6) {
      showSnackbar('Validation', 'Password must be at least 6 characters', isError: true);
      return;
    }

    isLoading.value = true;
    try {
      final response = await ApiService.post('/login', body: {
        'email': emailController.text.trim(),
        'password': passwordController.text,
      });

      await ApiService.saveSession(response['user'], response['token']);
      isLoggedIn.value = true;
      currentUserName.value = ApiService.userName ?? '';
      currentUserEmail.value = ApiService.userEmail ?? '';

      emailController.clear();
      passwordController.clear();
      Get.offAllNamed(Routes.HOME);
    } on ApiException catch (e) {
      showSnackbar('Login Failed', e.message, isError: true);
    } catch (e) {
      showSnackbar('Error', '$e', isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    final email = emailController.text.trim();
    final pass = passwordController.text;
    final name = fullNameController.text.trim();

    if (name.isEmpty) {
      showSnackbar('Validation', 'Full name is required', isError: true);
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      showSnackbar('Validation', 'Enter a valid email address', isError: true);
      return;
    }
    if (pass.isEmpty || pass.length < 6) {
      showSnackbar('Validation', 'Password must be at least 6 characters', isError: true);
      return;
    }

    isLoading.value = true;
    try {
      final response = await ApiService.post('/register', body: {
        'full_name': fullNameController.text.trim(),
        'email': emailController.text.trim(),
        'password': passwordController.text,
        'no_hp': noHpController.text.trim(),
      });

      await ApiService.saveSession(response['user'], response['token']);
      isLoggedIn.value = true;
      Get.offAllNamed(Routes.HOME);
    } on ApiException catch (e) {
      showSnackbar('Registration Failed', e.message, isError: true);
    } catch (e) {
      showSnackbar('Error', '$e', isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  void loginAsGuest() {
    isLoggedIn.value = false;
    currentUserName.value = '';
    currentUserEmail.value = '';
    Get.offAllNamed(Routes.HOME);
  }

  Future<void> logout() async {
    try {
      await ApiService.post('/logout');
    } catch (_) {}
    await ApiService.clearSession();
    isLoggedIn.value = false;
    Get.offAllNamed(Routes.LOGIN);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    fullNameController.dispose();
    noHpController.dispose();
    super.onClose();
  }
}
