import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:node_mobile/main.dart';
import 'package:node_mobile/app/utils/currency.dart';
import 'package:node_mobile/app/widgets/skeletons.dart';
import '../controllers/order_detail_controller.dart';

class OrderDetailView extends GetView<OrderDetailController> {
  const OrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: Text(controller.order.value != null ? 'Order #${controller.order.value!.id}' : 'Order Detail')),
      body: Obx(() {
        if (controller.isLoading.value) return const SkeletonOrderDetail();
        final o = controller.order.value;
        if (o == null) return Center(child: Text('Order not found', style: TextStyle(color: kSecondary)));
        return ListView(padding: const EdgeInsets.all(16), children: [
          _header(o),
          const SizedBox(height: 16),
          _infoCard(o),
          const SizedBox(height: 16),
          _itemsCard(o),
          const SizedBox(height: 16),
          _receiptCard(o),
          const SizedBox(height: 24),
        ]);
      }),
    );
  }

  Widget _header(o) {
    final color = o.status == 'selesai' ? Colors.green : o.status == 'diproses' ? Colors.orange : kAccent;
    final label = o.status == 'baru' ? 'NEW' : o.status == 'diproses' ? 'PROCESSING' : 'COMPLETED';
    return Card(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: kBorder)),
      child: Padding(padding: const EdgeInsets.all(16), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Order #${o.id}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kPrimary)),
          const SizedBox(height: 2),
          Text('${o.createdAt.day}/${o.createdAt.month}/${o.createdAt.year}', style: TextStyle(fontSize: 12, color: kSecondary)),
        ]),
        Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
          child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white))),
      ])),
    );
  }

  Widget _infoCard(o) {
    return Card(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: kBorder)),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        _row(Icons.person_outline, 'Name', o.fullName),
        const SizedBox(height: 12), _row(Icons.phone_outlined, 'Phone', o.noHp),
        const SizedBox(height: 12), _row(Icons.location_on_outlined, 'Address', o.alamat),
        if (o.labelAlamat != null) ...[const SizedBox(height: 12), _row(Icons.label_outline, 'Label', o.labelAlamat!)],
        const SizedBox(height: 12), _row(Icons.local_shipping_outlined, 'Delivery', o.deliveryMethod ?? '-'),
        const SizedBox(height: 12), _row(Icons.payment_outlined, 'Payment', o.paymentMethod ?? '-'),
      ])),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 18, color: kSecondary), const SizedBox(width: 10),
      SizedBox(width: 70, child: Text(label, style: TextStyle(color: kSecondary, fontSize: 13))),
      Expanded(child: Text(value, style: const TextStyle(color: kPrimary, fontSize: 13))),
    ]);
  }

  Widget _itemsCard(o) {
    return Card(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: kBorder)),
      child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Items', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: kPrimary)),
        const SizedBox(height: 12),
        ...o.items.map((item) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
          Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.nama, style: const TextStyle(color: kPrimary)), Text(formatRupiah(item.hargaSatuan), style: TextStyle(color: kSecondary, fontSize: 12))])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(10)), child: Text('x${item.qty}', style: TextStyle(color: kSecondary, fontSize: 11))),
          const SizedBox(width: 12), Text(formatRupiah(item.subtotal), style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold)),
        ]))),
            const Divider(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Shipping', style: TextStyle(color: kSecondary)),
              Text(formatRupiah(o.shippingCost), style: TextStyle(color: kPrimary)),
            ]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kPrimary)),
              Text(formatRupiah(o.totalHarga), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kAccent)),
            ]),
      ])),
    );
  }

  Widget _receiptCard(o) {
    return Card(color: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: kBorder)),
      child: Material(color: Colors.transparent, child: InkWell(borderRadius: BorderRadius.circular(10),
        onTap: controller.downloadReceipt,
        child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
          Container(width: double.infinity, padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(8)), child: Column(children: [
            const Text('NØDE', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 4, color: kPrimary)),
            Text('Electronics Store', style: TextStyle(fontSize: 10, color: kSecondary)),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),
            _rRow('Order', '#${o.id}'),
            _rRow('Date', '${o.createdAt.day}/${o.createdAt.month}/${o.createdAt.year}'),
            const SizedBox(height: 6),
            ...o.items.take(3).map((item) => _rRow('${item.nama} x${item.qty}', formatRupiah(item.subtotal))),
            if (o.items.length > 3) Text('+${o.items.length - 3} more items', style: TextStyle(fontSize: 10, color: kSecondary)),
            const SizedBox(height: 6),
            const Divider(height: 1),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold, color: kPrimary)),
              Text(formatRupiah(o.totalHarga), style: const TextStyle(fontWeight: FontWeight.bold, color: kAccent)),
            ]),
          ])),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
            Icon(Icons.picture_as_pdf, size: 16, color: kAccent), SizedBox(width: 6),
            Text('Download / Print Receipt', style: TextStyle(color: kAccent, fontWeight: FontWeight.w600, fontSize: 13)),
          ]),
        ])),
      )),
    );
  }

  Widget _rRow(String left, String right) => Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(left, style: TextStyle(fontSize: 11, color: kSecondary)),
    Text(right, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: kPrimary)),
  ]));
}
