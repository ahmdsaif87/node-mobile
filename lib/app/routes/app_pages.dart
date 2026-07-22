import 'package:get/get.dart';

import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/auth/views/auth_view.dart';
import '../modules/auth/views/register_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/detail_product/bindings/detail_product_binding.dart';
import '../modules/detail_product/views/detail_product_view.dart';
import '../modules/cart/bindings/cart_binding.dart';
import '../modules/cart/views/cart_view.dart';
import '../modules/checkout/bindings/checkout_binding.dart';
import '../modules/checkout/views/checkout_view.dart';
import '../modules/order_confirmation/bindings/order_confirmation_binding.dart';
import '../modules/order_confirmation/views/order_confirmation_view.dart';
import '../modules/order_history/bindings/order_history_binding.dart';
import '../modules/order_history/views/order_history_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/order_detail/bindings/order_detail_binding.dart';
import '../modules/order_detail/views/order_detail_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(name: _Paths.SPLASH, page: () => SplashView(), binding: SplashBinding()),
    GetPage(name: _Paths.LOGIN, page: () => AuthView()),
    GetPage(name: _Paths.REGISTER, page: () => RegisterView()),
    GetPage(name: _Paths.HOME, page: () => HomeView(), binding: HomeBinding()),
    GetPage(name: _Paths.DETAIL_PRODUCT, page: () => DetailProductView(), binding: DetailProductBinding()),
    GetPage(name: _Paths.CART, page: () => CartView(), binding: CartBinding()),
    GetPage(name: _Paths.CHECKOUT, page: () => CheckoutView(), binding: CheckoutBinding()),
    GetPage(name: _Paths.ORDER_CONFIRMATION, page: () => OrderConfirmationView(), binding: OrderConfirmationBinding()),
    GetPage(name: _Paths.ORDER_HISTORY, page: () => OrderHistoryView(), binding: OrderHistoryBinding()),
    GetPage(name: _Paths.ORDER_DETAIL, page: () => OrderDetailView(), binding: OrderDetailBinding()),
    GetPage(name: _Paths.PROFILE, page: () => ProfileView(), binding: ProfileBinding()),
  ];
}
