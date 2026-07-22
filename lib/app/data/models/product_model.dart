class Product {
  final int id;
  final String nama;
  final double harga;
  final String deskripsi;
  final String gambarUrl;
  final String kategori;
  final int stok;

  Product({
    required this.id,
    required this.nama,
    required this.harga,
    this.deskripsi = '',
    this.gambarUrl = '',
    this.kategori = '',
    this.stok = 0,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] ?? 0,
      nama: map['nama'] ?? '',
      harga: double.tryParse(map['harga'].toString()) ?? 0,
      deskripsi: map['deskripsi'] ?? '',
      gambarUrl: map['gambar_url'] ?? '',
      kategori: map['kategori'] ?? '',
      stok: map['stok'] ?? 0,
    );
  }
}
