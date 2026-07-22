import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/routes/app_pages.dart';
import 'app/services/api_service.dart';
import 'app/modules/cart/controllers/cart_controller.dart';
import 'app/modules/auth/controllers/auth_controller.dart';

const kBg = Color(0xFFF8FAFC);
const kPrimary = Color(0xFF0F172A);
const kSecondary = Color(0xFF475569);
const kBorder = Color(0xFFCBD5E1);
const kAccent = Color(0xFF2563EB);
const kAccentDark = Color(0xFF1D4ED8);
const kSuccess = Color(0xFF16A34A);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiService.init();
  Get.put(CartController(), permanent: true);
  Get.put(AuthController(), permanent: true);
  runApp(
    GetMaterialApp(
      title: "NØDE",
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: kPrimary,
        scaffoldBackgroundColor: kBg,
        colorScheme: const ColorScheme.light(
          primary: kPrimary,
          secondary: kAccent,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: kPrimary,
          elevation: 0,
          centerTitle: true,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: kPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
          iconTheme: IconThemeData(color: kPrimary),
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            side: BorderSide(color: kBorder),
          ),
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: Colors.white,
        ),
      ),
    ),
  );
}
