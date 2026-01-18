class TransactionModel {
  final int id;
  final int userId;
  final double totalHarga;
  final DateTime tanggalTransaksi;
  final String? userName;
  final List<TransactionDetailModel>? details;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.totalHarga,
    required this.tanggalTransaksi,
    this.userName,
    this.details,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      userId: json['user_id'],
      totalHarga: double.parse(json['total_harga'].toString()),
      // PERBAIKAN: Gunakan created_at jika tanggal_transaksi tidak ada
      tanggalTransaksi: json['tanggal_transaksi'] != null 
          ? DateTime.parse(json['tanggal_transaksi'])
          : DateTime.parse(json['created_at']),
      userName: json['user']?['name'],
      details: json['transaction_details'] != null
          ? (json['transaction_details'] as List)
              .map((detail) => TransactionDetailModel.fromJson(detail))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'total_harga': totalHarga,
      'tanggal_transaksi': tanggalTransaksi.toIso8601String(),
    };
  }
}

class TransactionDetailModel {
  final int id;
  final int transactionId;
  final int productId;
  final int jumlah;
  final double harga;
  final double subtotal;
  final String? productName;

  TransactionDetailModel({
    required this.id,
    required this.transactionId,
    required this.productId,
    required this.jumlah,
    required this.harga,
    required this.subtotal,
    this.productName,
  });

  factory TransactionDetailModel.fromJson(Map<String, dynamic> json) {
    return TransactionDetailModel(
      id: json['id'],
      transactionId: json['transaction_id'],
      productId: json['product_id'],
      jumlah: json['jumlah'],
      harga: double.parse(json['harga']?.toString() ?? '0'),
      subtotal: double.parse(json['subtotal'].toString()),
      productName: json['product']?['nama_produk'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'product_id': productId,
      'jumlah': jumlah,
      'harga': harga,
      'subtotal': subtotal,
    };
  }
}