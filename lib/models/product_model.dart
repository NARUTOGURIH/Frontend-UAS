import 'category_model.dart';

class ProductModel {
  final int id;
  final int categoryId;
  final String namaProduk;
  final int stok;
  final double hargaBeli;
  final double hargaJual;
  final CategoryModel? category;
  final String createdAt;
  final String updatedAt;

  ProductModel({
    required this.id,
    required this.categoryId,
    required this.namaProduk,
    required this.stok,
    required this.hargaBeli,
    required this.hargaJual,
    this.category,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int,
      categoryId: json['category_id'] as int,
      namaProduk: json['nama_produk'] as String,
      stok: json['stok'] as int,
      hargaBeli: double.parse(json['harga_beli'].toString()),
      hargaJual: double.parse(json['harga_jual'].toString()),
      category: json['category'] != null 
          ? CategoryModel.fromJson(json['category']) 
          : null,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'nama_produk': namaProduk,
      'stok': stok,
      'harga_beli': hargaBeli,
      'harga_jual': hargaJual,
      'category': category?.toJson(),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  ProductModel copyWith({
    int? id,
    int? categoryId,
    String? namaProduk,
    int? stok,
    double? hargaBeli,
    double? hargaJual,
    CategoryModel? category,
    String? createdAt,
    String? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      namaProduk: namaProduk ?? this.namaProduk,
      stok: stok ?? this.stok,
      hargaBeli: hargaBeli ?? this.hargaBeli,
      hargaJual: hargaJual ?? this.hargaJual,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'ProductModel(id: $id, namaProduk: $namaProduk, stok: $stok, hargaBeli: $hargaBeli, hargaJual: $hargaJual)';
  }
}