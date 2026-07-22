import 'package:get/get.dart';
import 'package:node_mobile/app/widgets/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../data/models/product_model.dart';
import '../../../data/models/cart_item_model.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../../routes/app_pages.dart';
import '../../../services/api_service.dart';

class DetailProductController extends GetxController {
  late Product product;
  final qty = 1.obs;
  final selectedSize = ''.obs;

  @override
  void onInit() {
    super.onInit();
    product = Get.arguments as Product;
  }

  void increment() => qty.value++;
  void decrement() => qty.value = qty.value > 1 ? qty.value - 1 : 1;
  void selectSize(String size) => selectedSize.value = size;

  void addToCart() {
    final item = CartItem(
      productId: product.id,
      nama: product.nama,
      harga: product.harga,
      gambarUrl: product.gambarUrl,
      qty: qty.value,
    );
    Get.find<CartController>().addItem(item);
    showSnackbar('Ditambahkan', '${product.nama} ditambahkan ke keranjang');
  }
}
