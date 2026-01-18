class SupplierModel {
  final int id;
  final String namaSupplier;
  final String? kontak;
  final String? alamat;
  final int? stockInsCount;
  final String createdAt;
  final String updatedAt;

  SupplierModel({
    required this.id,
    required this.namaSupplier,
    this.kontak,
    this.alamat,
    this.stockInsCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SupplierModel.fromJson(Map<String, dynamic> json) {
    return SupplierModel(
      id: json['id'] as int,
      namaSupplier: json['nama_supplier'] as String,
      kontak: json['kontak'] as String?,
      alamat: json['alamat'] as String?,
      stockInsCount: json['stock_ins_count'] as int?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_supplier': namaSupplier,
      'kontak': kontak,
      'alamat': alamat,
      'stock_ins_count': stockInsCount,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  SupplierModel copyWith({
    int? id,
    String? namaSupplier,
    String? kontak,
    String? alamat,
    int? stockInsCount,
    String? createdAt,
    String? updatedAt,
  }) {
    return SupplierModel(
      id: id ?? this.id,
      namaSupplier: namaSupplier ?? this.namaSupplier,
      kontak: kontak ?? this.kontak,
      alamat: alamat ?? this.alamat,
      stockInsCount: stockInsCount ?? this.stockInsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'SupplierModel(id: $id, namaSupplier: $namaSupplier, kontak: $kontak, alamat: $alamat)';
  }
}