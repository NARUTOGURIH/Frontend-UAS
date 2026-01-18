import 'product_model.dart';
import 'supplier_model.dart';

class StockInModel {
  final int id;
  final int productId;
  final int supplierId;
  final int jumlah;
  final String tanggalMasuk;
  final ProductModel? product;
  final SupplierModel? supplier;
  final String createdAt;
  final String updatedAt;

  StockInModel({
    required this.id,
    required this.productId,
    required this.supplierId,
    required this.jumlah,
    required this.tanggalMasuk,
    this.product,
    this.supplier,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StockInModel.fromJson(Map<String, dynamic> json) {
    return StockInModel(
      id: json['id'] as int,
      productId: json['product_id'] as int,
      supplierId: json['supplier_id'] as int,
      jumlah: json['jumlah'] as int,
      tanggalMasuk: json['tanggal_masuk'] as String,
      product: json['product'] != null 
          ? ProductModel.fromJson(json['product']) 
          : null,
      supplier: json['supplier'] != null 
          ? SupplierModel.fromJson(json['supplier']) 
          : null,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'supplier_id': supplierId,
      'jumlah': jumlah,
      'tanggal_masuk': tanggalMasuk,
      'product': product?.toJson(),
      'supplier': supplier?.toJson(),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  @override
  String toString() {
    return 'StockInModel(id: $id, productId: $productId, supplierId: $supplierId, jumlah: $jumlah, tanggalMasuk: $tanggalMasuk)';
  }
}