class CategoryModel {
  final int id;
  final String namaKategori;
  final int? productsCount;
  final String createdAt;
  final String updatedAt;

  CategoryModel({
    required this.id,
    required this.namaKategori,
    this.productsCount,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory method untuk membuat CategoryModel dari JSON
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int,
      namaKategori: json['nama_kategori'] as String,
      productsCount: json['products_count'] as int?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  // Method untuk convert CategoryModel ke JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_kategori': namaKategori,
      'products_count': productsCount,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // Method untuk copy with (update field tertentu)
  CategoryModel copyWith({
    int? id,
    String? namaKategori,
    int? productsCount,
    String? createdAt,
    String? updatedAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      namaKategori: namaKategori ?? this.namaKategori,
      productsCount: productsCount ?? this.productsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'CategoryModel(id: $id, namaKategori: $namaKategori, productsCount: $productsCount)';
  }
}