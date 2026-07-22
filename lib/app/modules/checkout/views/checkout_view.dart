import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:node_mobile/main.dart';
import 'package:node_mobile/app/utils/currency.dart';
import '../controllers/checkout_controller.dart';
import '../../cart/controllers/cart_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('Checkout')),
      body: Obx(() {
        if (cart.items.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12), Text('Cart is empty', style: TextStyle(color: kSecondary)),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: () => Get.back(), style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white), child: const Text('Back to Cart')),
        ]));
        return ListView(padding: const EdgeInsets.all(16), children: [
          _sectionTitle('Shipping Address'),
          Obx(() => controller.showAddressPicker.value ? _addressPicker() : _addressForm()),
          const SizedBox(height: 24),
          _sectionTitle('Delivery Method'),
          _deliverySection(),
          const SizedBox(height: 24),
          _sectionTitle('Payment Method'),
          _paymentSection(),
          const SizedBox(height: 24),
          _sectionTitle('Order Summary'),
          _orderSummary(cart),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity, height: 48,
            child: ElevatedButton(
              onPressed: controller.isLoading.value ? null : controller.placeOrder,
              style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: controller.isLoading.value ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Place Order', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 24),
        ]);
      }),
    );
  }

  Widget _sectionTitle(String t) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: kPrimary)));

  Widget _input(TextEditingController c, String l, {TextInputType? t, int lines = 1}) => TextField(controller: c, maxLines: lines, keyboardType: t, style: const TextStyle(color: kPrimary, fontSize: 14),
    decoration: InputDecoration(labelText: l, labelStyle: TextStyle(color: kSecondary), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kAccent, width: 2)), isDense: true),
  );

  Widget _addressPicker() {
    return Card(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: kBorder)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Choose Address', style: TextStyle(fontWeight: FontWeight.bold, color: kPrimary)),
          IconButton(icon: const Icon(Icons.close, size: 18, color: kSecondary), onPressed: () => controller.showAddressPicker.value = false),
        ])),
        Obx(() {
          if (controller.addresses.isEmpty) return Padding(padding: const EdgeInsets.all(16), child: Text('No saved addresses', style: TextStyle(color: kSecondary)));
          return ListView.separated(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: controller.addresses.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final a = controller.addresses[i];
              return ListTile(onTap: () => controller.selectAddress(a), dense: true,
                leading: Icon(a.isDefault ? Icons.location_on : Icons.location_on_outlined, color: a.isDefault ? kAccent : kSecondary, size: 20),
                title: Text(a.label, style: const TextStyle(fontWeight: FontWeight.bold, color: kPrimary, fontSize: 13)),
                subtitle: Text(a.alamat ?? '', style: TextStyle(color: kSecondary, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
              );
            },
          );
        }),
        Padding(padding: const EdgeInsets.all(12), child: SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => controller.showAddressPicker.value = false,
          style: OutlinedButton.styleFrom(side: BorderSide(color: kBorder)), child: Text('Enter manually', style: TextStyle(color: kSecondary, fontSize: 12)))),
        ),
      ]),
    );
  }

  Widget _addressForm() {
    return Card(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: kBorder)),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        if (controller.addresses.isNotEmpty)
          TextButton(onPressed: () => controller.showAddressPicker.value = true, child: Text('Choose from saved addresses', style: TextStyle(color: kAccent, fontSize: 12))),
        _input(controller.namaController, 'Full Name'),
        const SizedBox(height: 10),
        _input(controller.noHpController, 'Phone Number', t: TextInputType.phone),
        const SizedBox(height: 10),
        _input(controller.alamatController, 'Address', lines: 3),
        const SizedBox(height: 10),
        Obx(() => Text(controller.latitude.value == 0.0 ? 'GPS not set' : '${controller.latitude.value.toStringAsFixed(4)}, ${controller.longitude.value.toStringAsFixed(4)}', style: TextStyle(color: kSecondary, fontSize: 11))),
        const SizedBox(height: 6),
        SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: controller.getCurrentLocation, icon: const Icon(Icons.my_location, size: 16, color: kAccent),
          label: Text('Get My Location', style: TextStyle(color: kAccent, fontSize: 12)), style: OutlinedButton.styleFrom(side: const BorderSide(color: kAccent))),
        ),
      ])),
    );
  }

  Widget _deliverySection() {
    return Card(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: kBorder)),
      child: Obx(() => Column(children: [
        RadioListTile(title: const Text('Standard (2-3 days)', style: TextStyle(color: kPrimary, fontSize: 13)), subtitle: Text('Rp 10,000', style: TextStyle(color: kSecondary, fontSize: 11)),
          value: 'Reguler (2-3 hari)', groupValue: controller.selectedDeliveryMethod.value, activeColor: kAccent, dense: true,
          onChanged: (v) => controller.selectedDeliveryMethod.value = v.toString()),
        RadioListTile(title: const Text('Express (1 day)', style: TextStyle(color: kPrimary, fontSize: 13)), subtitle: Text('Rp 25,000', style: TextStyle(color: kSecondary, fontSize: 11)),
          value: 'Express (1 hari)', groupValue: controller.selectedDeliveryMethod.value, activeColor: kAccent, dense: true,
          onChanged: (v) => controller.selectedDeliveryMethod.value = v.toString()),
      ])),
    );
  }

  Widget _paymentSection() {
    return Card(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: kBorder)),
      child: Obx(() => Column(children: [
        RadioListTile(title: const Text('Bank Transfer', style: TextStyle(color: kPrimary, fontSize: 13)), value: 'Transfer Bank', groupValue: controller.selectedPaymentMethod.value, activeColor: kAccent, dense: true,
          onChanged: (v) => controller.selectedPaymentMethod.value = v.toString()),
        RadioListTile(title: const Text('Cash on Delivery', style: TextStyle(color: kPrimary, fontSize: 13)), value: 'Cash On Delivery (COD)', groupValue: controller.selectedPaymentMethod.value, activeColor: kAccent, dense: true,
          onChanged: (v) => controller.selectedPaymentMethod.value = v.toString()),
      ])),
    );
  }

  Widget _orderSummary(CartController c) {
    return Card(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: kBorder)),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Subtotal (${c.totalItems} items)', style: TextStyle(color: kSecondary)),
          Text(formatRupiah(c.subtotal)),
        ]),
        const SizedBox(height: 6),
        Obx(() => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Shipping', style: TextStyle(color: kSecondary)),
          Text(formatRupiah(controller.shippingCost)),
        ])),
        Divider(color: kBorder, height: 20),
        Obx(() => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kPrimary)),
          Text(formatRupiah(c.subtotal + controller.shippingCost), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kAccent)),
        ])),
      ])),
    );
  }
}
