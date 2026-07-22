import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:node_mobile/main.dart';
import 'package:node_mobile/app/utils/currency.dart';
import 'package:node_mobile/app/routes/app_pages.dart';
import 'package:node_mobile/app/widgets/skeletons.dart';
import 'package:intl/intl.dart';
import '../controllers/order_history_controller.dart';
import '../../../data/models/order_model.dart';

class OrderHistoryView extends GetView<OrderHistoryController> {
  OrderHistoryView({super.key});

  final Map<String, Color> statusColors = {'baru': kAccent, 'diproses': const Color(0xFFF0AD4E), 'selesai': kSuccess};
  final Map<String, String> statusLabels = {'baru': 'New', 'diproses': 'Processing', 'selesai': 'Completed'};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('My Orders')),
      body: Obx(() {
        if (controller.isLoading.value) return const SkeletonOrders();
        if (controller.orders.isEmpty) {
          return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text('No orders yet', style: TextStyle(color: kSecondary)),
          ]));
        }
        return RefreshIndicator(
          onRefresh: () async => controller.fetchOrders(),
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: controller.orders.length,
            itemBuilder: (_, i) => _buildCard(controller.orders[i]),
          ),
        );
      }),
    );
  }

  Widget _buildCard(Order order) {
    final date = DateFormat('dd MMM yyyy').format(order.createdAt);
    return Card(
      color: Colors.white, margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: kBorder)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => Get.toNamed(Routes.ORDER_DETAIL, arguments: order.id),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('#${order.id}', style: const TextStyle(fontWeight: FontWeight.bold, color: kPrimary)),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: (statusColors[order.status] ?? Colors.grey).withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                child: Text(statusLabels[order.status] ?? order.status, style: TextStyle(color: statusColors[order.status] ?? Colors.grey, fontWeight: FontWeight.bold, fontSize: 10))),
            ]),
            const SizedBox(height: 6),
            Text('$date | ${order.items.length} items', style: TextStyle(color: kSecondary, fontSize: 11)),
            const Divider(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(formatRupiah(order.totalHarga), style: const TextStyle(fontWeight: FontWeight.bold, color: kAccent)),
            ]),
          ]),
        ),
      ),
    );
  }
}
