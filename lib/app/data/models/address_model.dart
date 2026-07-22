class Address {
  final int id;
  final String label;
  final String? noHp;
  final String? alamat;
  final double? latitude;
  final double? longitude;
  final bool isDefault;

  Address({
    required this.id,
    required this.label,
    this.noHp,
    this.alamat,
    this.latitude,
    this.longitude,
    this.isDefault = false,
  });

  factory Address.fromMap(Map<String, dynamic> map) {
    return Address(
      id: map['id'] ?? 0,
      label: map['label'] ?? '',
      noHp: map['no_hp'],
      alamat: map['alamat'],
      latitude: map['latitude'] != null ? double.tryParse(map['latitude'].toString()) : null,
      longitude: map['longitude'] != null ? double.tryParse(map['longitude'].toString()) : null,
      isDefault: map['is_default'] ?? false,
    );
  }
}
