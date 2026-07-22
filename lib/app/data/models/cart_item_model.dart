class CartItem {
  final int? id;
  final int productId;
  final String nama;
  final double harga;
  final String gambarUrl;
  int qty;

  CartItem({
    this.id,
    required this.productId,
    required this.nama,
    required this.harga,
    this.gambarUrl = '',
    this.qty = 1,
  });

  double get subtotal => harga * qty;
}
