import 'package:get/get.dart';
import 'package:node_mobile/app/widgets/snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../../../data/models/order_model.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/models/address_model.dart';
import '../../../services/api_service.dart';
import '../../../services/geocode_service.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../../routes/app_pages.dart';

class CheckoutController extends GetxController {
  final CartController cartController = Get.find<CartController>();

  // Form fields
  var namaController = TextEditingController();
  var noHpController = TextEditingController();
  var alamatController = TextEditingController();
  var latitude = 0.0.obs;
  var longitude = 0.0.obs;
  var isLoading = false.obs;
  var locationLabel = ''.obs;

  // Address list
  var addresses = <Address>[].obs;
  var isLoadingAddresses = false.obs;
  var showAddressPicker = false.obs;

  var selectedDeliveryMethod = 'Reguler (2-3 hari)'.obs;
  var selectedPaymentMethod = 'Transfer Bank'.obs;

  double get shippingCost {
    if (selectedDeliveryMethod.value == 'Express (1 hari)') return 25000;
    return 10000;
  }

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    fetchAddresses();
  }

  void _loadUserData() {
    namaController.text = ApiService.userName ?? '';
    noHpController.text = ApiService.userNoHp ?? '';
  }

  void fetchAddresses() async {
    if (!ApiService.isLoggedIn) return;
    isLoadingAddresses.value = true;
    try {
      final response = await ApiService.get('/addresses');
      final list = response['data'];
      if (list != null && list is List) {
        addresses.value = list.map((e) => Address.fromMap(e)).toList();
      }
    } catch (e) {
      print('Error fetching addresses: $e');
    } finally {
      isLoadingAddresses.value = false;
    }
  }

  void selectAddress(Address addr) {
    namaController.text = ApiService.userName ?? '';
    noHpController.text = addr.noHp ?? ApiService.userNoHp ?? '';
    alamatController.text = addr.alamat ?? '';
    latitude.value = addr.latitude ?? 0.0;
    longitude.value = addr.longitude ?? 0.0;
    showAddressPicker.value = false;
  }

  Future<void> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        showSnackbar('Error', 'Location service is disabled.', isError: true);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          showSnackbar('Error', 'Location permission denied.', isError: true);
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        showSnackbar('Error', 'Location permission permanently denied.', isError: true);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      latitude.value = position.latitude;
      longitude.value = position.longitude;

      await _reverseGeocode();
      showSnackbar('Success', 'Location captured');
    } on MissingPluginException {
      showSnackbar('Info', 'Location not available on this platform. Please enter address manually.');
    } catch (e) {
      showSnackbar('Error', 'Failed to get location: $e', isError: true);
    }
  }

  Future<void> _reverseGeocode() async {
    try {
      final address = await GeocodeService.reverseGeocode(latitude.value, longitude.value);
      if (address != null) alamatController.text = address;
    } catch (e) {
      print('Reverse geocode error: $e');
    }
  }

  Future<void> placeOrder() async {
    if (cartController.items.isEmpty) {
      showSnackbar('Error', 'Cart is empty!', isError: true);
      return;
    }

    if (namaController.text.isEmpty || noHpController.text.isEmpty || alamatController.text.isEmpty) {
      showSnackbar('Error', 'Please fill in your details and address.', isError: true);
      return;
    }

    if (!ApiService.isLoggedIn) {
      showSnackbar('Error', 'You must be logged in to place an order.', isError: true);
      return;
    }

    isLoading.value = true;
    try {
      final itemsPayload = cartController.items.map((item) => {
        'product_id': item.productId,
        'qty': item.qty,
      }).toList();

      final response = await ApiService.post('/orders', body: {
        'full_name': namaController.text,
        'no_hp': noHpController.text,
        'alamat': alamatController.text,
        'latitude': latitude.value != 0.0 ? latitude.value : null,
        'longitude': longitude.value != 0.0 ? longitude.value : null,
        'delivery_method': selectedDeliveryMethod.value,
        'payment_method': selectedPaymentMethod.value,
        'shipping_cost': shippingCost,
        'items': itemsPayload,
      });

      final newOrder = Order.fromMap(response['data'] ?? response);
      cartController.clear();
      Get.offNamed(Routes.ORDER_CONFIRMATION, arguments: newOrder);
    } on ApiException catch (e) {
      showSnackbar('Error', e.message, isError: true);
    } catch (e) {
      showSnackbar('Error', 'Failed to place order: $e', isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    namaController.dispose();
    noHpController.dispose();
    alamatController.dispose();
    super.onClose();
  }
}
