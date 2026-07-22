part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const SPLASH = _Paths.SPLASH;
  static const LOGIN = _Paths.LOGIN;
  static const REGISTER = _Paths.REGISTER;
  static const HOME = _Paths.HOME;
  static const DETAIL_PRODUCT = _Paths.DETAIL_PRODUCT;
  static const CART = _Paths.CART;
  static const CHECKOUT = _Paths.CHECKOUT;
  static const ORDER_CONFIRMATION = _Paths.ORDER_CONFIRMATION;
  static const ORDER_HISTORY = _Paths.ORDER_HISTORY;
  static const ORDER_DETAIL = _Paths.ORDER_DETAIL;
  static const PROFILE = _Paths.PROFILE;
}

abstract class _Paths {
  _Paths._();
  static const SPLASH = '/splash';
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const HOME = '/home';
  static const DETAIL_PRODUCT = '/detail-product';
  static const CART = '/cart';
  static const CHECKOUT = '/checkout';
  static const ORDER_CONFIRMATION = '/order-confirmation';
  static const ORDER_HISTORY = '/order-history';
  static const ORDER_DETAIL = '/order-detail';
  static const PROFILE = '/profile';
}
