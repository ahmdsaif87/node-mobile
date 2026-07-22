import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../data/models/product_model.dart';
import '../../../data/providers/product_provider.dart';
import '../../auth/controllers/auth_controller.dart';
import 'package:node_mobile/app/widgets/snackbar.dart';

class HomeController extends GetxController {
  final products = <Product>[].obs;
  final filteredProducts = <Product>[].obs;
  final categories = <String>[].obs;
  final selectedCategory = ''.obs;
  final isLoading = true.obs;
  final searchQuery = ''.obs;
  final searchController = TextEditingController();
  final displayName = 'Guest'.obs;
  final isGuest = true.obs;
  final isLoggedIn = false.obs;
  final userEmail = ''.obs;

  final ProductProvider _productProvider = ProductProvider();

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
    _bindAuthState();
    ever(searchQuery, (_) => applyFilter());
    ever(selectedCategory, (_) => applyFilter());
  }

  void _bindAuthState() {
    try {
      final auth = Get.find<AuthController>();
      isLoggedIn.value = auth.isLoggedIn.value;
      userEmail.value = auth.currentUserEmail.value;
      displayName.value = auth.currentUserName.value.isNotEmpty
          ? auth.currentUserName.value
          : 'Guest';
      isGuest.value = !auth.isLoggedIn.value;

      ever(auth.isLoggedIn, (val) {
        isLoggedIn.value = val;
        isGuest.value = !val;
        userEmail.value = auth.currentUserEmail.value;
        displayName.value = auth.currentUserName.value.isNotEmpty
            ? auth.currentUserName.value
            : 'Guest';
      });
      ever(auth.currentUserName, (val) {
        displayName.value = val.isNotEmpty ? val : 'Guest';
      });
      ever(auth.currentUserEmail, (val) {
        userEmail.value = val;
      });
    } catch (_) {}
  }

  void fetchProducts() async {
    isLoading.value = true;
    try {
      final result = await _productProvider.getProducts();
      products.assignAll(result);
      categories.assignAll(result.map((p) => p.kategori).toSet().toList()..sort());
      applyFilter();
    } catch (e) {
      showSnackbar('Error', 'Failed to load products', isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  void applyFilter() {
    var list = products.toList();
    if (selectedCategory.value.isNotEmpty) {
      list = list.where((p) => p.kategori == selectedCategory.value).toList();
    }
    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      list = list.where((p) =>
        p.nama.toLowerCase().contains(q) ||
        p.deskripsi.toLowerCase().contains(q)).toList();
    }
    filteredProducts.assignAll(list);
  }

  void logout() {
    Get.find<AuthController>().logout();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
