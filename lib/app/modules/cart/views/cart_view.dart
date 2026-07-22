import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:node_mobile/main.dart';
import 'package:node_mobile/app/utils/currency.dart';
import 'package:node_mobile/app/widgets/skeletons.dart';
import 'package:node_mobile/app/routes/app_pages.dart';
import '../controllers/cart_controller.dart';

class CartView extends GetView<CartController> {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('Cart'), centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.red.shade300, size: 20),
            onPressed: controller.items.isNotEmpty ? () => controller.clear() : null,
            tooltip: 'Clear',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.items.isEmpty) return _emptyState();
        return RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 300));
            controller.refreshCart();
          },
          child: Column(children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: controller.items.length,
                itemBuilder: (_, i) => _cartItem(controller.items[i]),
              ),
            ),
            _summary(),
          ]),
        );
      }),
    );
  }

  Widget _emptyState() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey.shade300),
      const SizedBox(height: 12),
      Text('Cart is empty', style: TextStyle(fontSize: 15, color: kSecondary)),
    ]));
  }

  Widget _cartItem(item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: kBorder)),
      child: Row(children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(8)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(item.gambarUrl, width: 52, height: 52, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined, color: Colors.grey, size: 24)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.nama, style: const TextStyle(fontWeight: FontWeight.w600, color: kPrimary, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
          Text(formatRupiah(item.harga), style: TextStyle(color: kAccent, fontSize: 12)),
        ])),
        Row(children: [
          _qtyBtn(Icons.remove, () { if (item.qty > 1) { item.qty--; controller.items.refresh(); } }),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Text('${item.qty}', style: const TextStyle(fontWeight: FontWeight.bold, color: kPrimary))),
          _qtyBtn(Icons.add, () { item.qty++; controller.items.refresh(); }),
        ]),
        const SizedBox(width: 4),
        IconButton(icon: Icon(Icons.delete_outline, color: Colors.red.shade300, size: 18), onPressed: () => controller.removeItem(item), padding: EdgeInsets.zero),
      ]),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(width: 26, height: 26, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kBorder)), child: Icon(icon, size: 14, color: kPrimary)),
    );
  }

  Widget _summary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: kBorder))),
      child: SafeArea(
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Subtotal', style: TextStyle(color: kSecondary)),
            Text(formatRupiah(controller.subtotal)),
          ]),
          const SizedBox(height: 6),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Shipping', style: TextStyle(color: kSecondary)),
            Text(formatRupiah(controller.ongkir)),
          ]),
          const Divider(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kPrimary)),
            Text(formatRupiah(controller.total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kAccent)),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity, height: 48,
            child: ElevatedButton(
              onPressed: () => Get.toNamed(Routes.CHECKOUT),
              style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      ),
    );
  }
}
