import 'package:get/get.dart';
import 'package:node_mobile/app/data/models/cart_item_model.dart';
import 'package:node_mobile/app/helpers/database_helper.dart';

class CartController extends GetxController {
  final items = <CartItem>[].obs;
  int _nextId = 1000; // fallback for web

  double get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);
  double get ongkir => 10000.0;
  double get total => subtotal + ongkir;
  int get totalItems => items.fold(0, (sum, item) => sum + item.qty);

  @override
  void onInit() {
    super.onInit();
    _loadCart();
  }

  void _loadCart() async {
    if (!DatabaseHelper.instance.isAvailable) return;
    try {
      final rows = await DatabaseHelper.instance.getCartItems();
      items.value = rows.map((r) => CartItem(
        id: r['id'] as int?,
        productId: r['product_id'] as int,
        nama: r['nama'] as String,
        harga: r['harga'] as double,
        gambarUrl: r['gambar_url'] as String,
        qty: r['qty'] as int,
      )).toList();
    } catch (e) {
      print('Error loading cart: $e');
    }
  }

  void addItem(CartItem item) async {
    final existing = items.where((i) => i.productId == item.productId).firstOrNull;
    if (existing != null) {
      existing.qty += item.qty;
      items.refresh();
      if (DatabaseHelper.instance.isAvailable && existing.id != null) {
        await DatabaseHelper.instance.updateCartItem(existing.id!, existing.qty);
      }
    } else {
      int? dbId;
      if (DatabaseHelper.instance.isAvailable) {
        dbId = await DatabaseHelper.instance.insertCartItem({
          'product_id': item.productId,
          'nama': item.nama,
          'harga': item.harga,
          'qty': item.qty,
          'gambar_url': item.gambarUrl,
        });
      } else {
        dbId = _nextId++;
      }
      items.add(CartItem(id: dbId, productId: item.productId, nama: item.nama, harga: item.harga, gambarUrl: item.gambarUrl, qty: item.qty));
    }
  }

  void removeItem(CartItem item) async {
    items.remove(item);
    if (item.id != null && DatabaseHelper.instance.isAvailable) {
      await DatabaseHelper.instance.deleteCartItem(item.id!);
    }
  }

  void clear() async {
    items.clear();
    if (DatabaseHelper.instance.isAvailable) {
      await DatabaseHelper.instance.clearCart();
    }
  }

  void refreshCart() => _loadCart();
}
