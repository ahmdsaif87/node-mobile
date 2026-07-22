class OrderItem {
  final int? id;
  final int? productId;
  final String nama;
  final int qty;
  final double hargaSatuan;
  final double subtotal;

  OrderItem({
    this.id, this.productId,
    required this.nama,
    required this.qty,
    required this.hargaSatuan,
    double? subtotal,
  }) : subtotal = subtotal ?? (hargaSatuan * qty);

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
    id: map['id'], productId: map['product_id'],
    nama: map['nama'] ?? '', qty: map['qty'] ?? 0,
    hargaSatuan: double.tryParse(map['harga_satuan'].toString()) ?? 0,
    subtotal: double.tryParse(map['subtotal'].toString()) ?? 0,
  );

  Map<String, dynamic> toMap() => {'product_id': productId, 'qty': qty};
}

class Order {
  final int id;
  final int userId;
  final String fullName;
  final String noHp;
  final String alamat;
  final double? latitude;
  final double? longitude;
  final String? labelAlamat;
  final List<OrderItem> items;
  final double totalHarga;
  final double shippingCost;
  final String status;
  final String? deliveryMethod;
  final String? paymentMethod;
  final DateTime createdAt;

  Order({
    required this.id, required this.userId, required this.fullName,
    required this.noHp, required this.alamat,
    this.latitude, this.longitude, this.labelAlamat,
    this.items = const [], required this.totalHarga,
    this.shippingCost = 10000, required this.status,
    this.deliveryMethod, this.paymentMethod, required this.createdAt,
  });

  factory Order.fromMap(Map<String, dynamic> map) => Order(
    id: map['id'] ?? 0, userId: map['user_id'] ?? 0,
    fullName: map['full_name'] ?? '', noHp: map['no_hp'] ?? '',
    alamat: map['alamat'] ?? '',
    latitude: map['latitude'] != null ? double.tryParse(map['latitude'].toString()) : null,
    longitude: map['longitude'] != null ? double.tryParse(map['longitude'].toString()) : null,
    labelAlamat: map['label_alamat'],
    items: (map['items'] as List<dynamic>?)?.map((e) => OrderItem.fromMap(e as Map<String, dynamic>)).toList() ?? [],
    totalHarga: double.tryParse(map['total_harga'].toString()) ?? 0,
    shippingCost: double.tryParse(map['shipping_cost']?.toString() ?? '10000') ?? 10000,
    status: map['status'] ?? 'baru',
    deliveryMethod: map['delivery_method'], paymentMethod: map['payment_method'],
    createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
  );
}
