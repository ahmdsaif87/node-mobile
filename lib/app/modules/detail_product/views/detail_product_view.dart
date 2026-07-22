import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:node_mobile/main.dart';
import 'package:node_mobile/app/utils/currency.dart';
import 'package:node_mobile/app/widgets/snackbar.dart';
import '../controllers/detail_product_controller.dart';
import '../../../data/models/cart_item_model.dart';
import '../../cart/controllers/cart_controller.dart';

class DetailProductView extends GetView<DetailProductController> {
  const DetailProductView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = controller.product;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: Text(p.nama)),
      body: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 300, width: double.infinity, color: Colors.white,
            child: Image.network(p.gambarUrl, fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Container(color: kBg, child: const Icon(Icons.image_not_supported, color: Colors.grey, size: 50))),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.nama, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kPrimary)),
              const SizedBox(height: 4),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: kAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                child: Text(p.kategori, style: const TextStyle(fontSize: 11, color: kAccent, fontWeight: FontWeight.w500))),
              const SizedBox(height: 10),
              Text(formatRupiah(p.harga), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kAccent)),
              const SizedBox(height: 20),
              const Text('Description', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: kPrimary)),
              const SizedBox(height: 6),
              Text(p.deskripsi, style: const TextStyle(fontSize: 13, height: 1.5, color: kSecondary)),
              const SizedBox(height: 20),
              Row(children: [
                const Text('Stock: ', style: TextStyle(fontSize: 13, color: kSecondary)),
                Text('${p.stok}', style: TextStyle(fontSize: 13, color: p.stok > 0 ? kSuccess : Colors.red, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 20),
              const Text('Quantity', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: kPrimary)),
              const SizedBox(height: 8),
              Obx(() => Row(children: [
                _btn(Icons.remove, controller.decrement),
                const SizedBox(width: 16),
                Text('${controller.qty.value}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kPrimary)),
                const SizedBox(width: 16),
                _btn(Icons.add, controller.increment),
              ])),
            ]),
          ),
        ]),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: kBorder))),
        child: SafeArea(
          child: SizedBox(
            height: 48, width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final item = CartItem(productId: p.id, nama: p.nama, harga: p.harga, gambarUrl: p.gambarUrl, qty: controller.qty.value);
                if (!Get.isRegistered<CartController>()) Get.put(CartController());
                Get.find<CartController>().addItem(item);
                showSnackbar('Added', '${p.nama} added to cart');
              },
              style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: const Text('Add to Cart', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(width: 36, height: 36, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: kBorder)),
        child: Icon(icon, size: 18, color: kPrimary)),
    );
  }
}
