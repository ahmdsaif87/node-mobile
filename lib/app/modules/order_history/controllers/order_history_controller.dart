import 'package:get/get.dart';
import '../../../data/models/order_model.dart';
import '../../../services/api_service.dart';

class OrderHistoryController extends GetxController {
  final orders = <Order>[].obs;
  final isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrders();
  }

  void fetchOrders() async {
    isLoading.value = true;
    try {
      if (!ApiService.isLoggedIn) {
        isLoading.value = false;
        return;
      }
      final response = await ApiService.get('/orders');
      final List data = response['data'] ?? response.values.first;
      orders.assignAll(data.map((e) => Order.fromMap(e)));
    } catch (e) {
      print('Error fetching orders: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
