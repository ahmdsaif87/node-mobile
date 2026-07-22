import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:node_mobile/main.dart';
import 'package:node_mobile/app/utils/currency.dart';
import '../controllers/order_confirmation_controller.dart';
import '../../../routes/app_pages.dart';

class OrderConfirmationView extends GetView<OrderConfirmationController> {
  const OrderConfirmationView({super.key});

  @override
  Widget build(BuildContext context) {
    final o = controller.order;
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 80, height: 80, decoration: BoxDecoration(color: kSuccess.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, size: 48, color: kSuccess)),
              const SizedBox(height: 20),
              const Text('Order Placed!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kPrimary)),
              const SizedBox(height: 8),
              Text('Order #${o.id}', style: TextStyle(fontSize: 15, color: kSecondary)),
              const SizedBox(height: 6),
              Text(formatRupiah(o.totalHarga), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: kAccent)),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity, height: 48,
                child: ElevatedButton(
                  onPressed: () => Get.offNamed(Routes.ORDER_HISTORY),
                  style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  child: const Text('View My Orders', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(onPressed: () => Get.offNamed(Routes.HOME), child: const Text('Back to Home', style: TextStyle(color: kAccent))),
            ],
          ),
        ),
      ),
    );
  }
}
