import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/stock_in_model.dart';
import '../models/product_model.dart';
import '../models/supplier_model.dart';
import '../services/stock_in_service.dart';
import '../services/product_service.dart';
import '../services/supplier_service.dart';

class StockInFormScreen extends StatefulWidget {
  final StockInModel? stockIn; // null jika tambah baru, ada value jika edit

  const StockInFormScreen({
    super.key,
    this.stockIn,
  });

  @override
  State<StockInFormScreen> createState() => _StockInFormScreenState();
}

class _StockInFormScreenState extends State<StockInFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _jumlahController = TextEditingController();
  final _tanggalMasukController = TextEditingController();
  
  final _stockInService = StockInService();
  final _productService = ProductService();
  final _supplierService = SupplierService();
  
  bool _isLoading = false;
  bool _isLoadingData = true;
  bool _isEditMode = false;
  
  List<ProductModel> _products = [];
  List<SupplierModel> _suppliers = [];
  int? _selectedProductId;
  int? _selectedSupplierId;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.stockIn != null;
    
    _loadData();
    
    // Set tanggal hari ini
    _tanggalMasukController.text = DateFormat('dd/MM/yyyy').format(_selectedDate);
    
    // Jika edit mode, isi form dengan data yang ada
    if (_isEditMode) {
      _selectedProductId = widget.stockIn!.productId;
      _selectedSupplierId = widget.stockIn!.supplierId;
      _jumlahController.text = widget.stockIn!.jumlah.toString();
      _selectedDate = DateTime.parse(widget.stockIn!.tanggalMasuk);
      _tanggalMasukController.text = DateFormat('dd/MM/yyyy').format(_selectedDate);
    }
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _tanggalMasukController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoadingData = true;
    });

    // Load products dan suppliers secara paralel
    final results = await Future.wait([
      _productService.getProducts(),
      _supplierService.getSuppliers(),
    ]);

    if (mounted) {
      bool hasError = false;
      String errorMessage = '';

      if (results[0]['success']) {
        _products = results[0]['data'];
      } else {
        hasError = true;
        errorMessage = results[0]['message'];
      }

      if (results[1]['success']) {
        _suppliers = results[1]['data'];
      } else {
        hasError = true;
        errorMessage = results[1]['message'];
      }

      setState(() {
        _isLoadingData = false;
      });

      if (hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.green.shade400,
              onPrimary: Colors.white,
              onSurface: Colors.blueGrey.shade800,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _tanggalMasukController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _handleSave() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedProductId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Silakan pilih produk'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      if (_selectedSupplierId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Silakan pilih supplier'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        Map<String, dynamic> result;

        final tanggalMasuk = DateFormat('yyyy-MM-dd').format(_selectedDate);

        if (_isEditMode) {
          // Update stock in
          result = await _stockInService.updateStockIn(
            id: widget.stockIn!.id,
            productId: _selectedProductId!,
            supplierId: _selectedSupplierId!,
            jumlah: int.parse(_jumlahController.text),
            tanggalMasuk: tanggalMasuk,
          );
        } else {
          // Tambah stock in baru
          result = await _stockInService.createStockIn(
            productId: _selectedProductId!,
            supplierId: _selectedSupplierId!,
            jumlah: int.parse(_jumlahController.text),
            tanggalMasuk: tanggalMasuk,
          );
        }

        if (!mounted) return;

        if (result['success']) {
          // Berhasil
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message']),
              backgroundColor: Colors.teal,
              behavior: SnackBarBehavior.floating,
            ),
          );

          // Kembali ke halaman sebelumnya dengan status success
          Navigator.pop(context, true);
        } else {
          // Gagal
          String errorMessage = result['message'];
          
          // Tampilkan error detail jika ada
          if (result['errors'] != null) {
            Map<String, dynamic> errors = result['errors'];
            errorMessage = errors.values.first[0];
          }
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Stok Masuk' : 'Tambah Stok Masuk'),
        elevation: 0,
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Icon Header
                    Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_box,
                        size: 50,
                        color: Colors.green.shade400,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Card Form
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey.shade200),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Informasi Stok Masuk',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.blueGrey[800],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Produk Dropdown
                            DropdownButtonFormField<int>(
                              value: _selectedProductId,
                              decoration: InputDecoration(
                                labelText: 'Produk *',
                                hintText: 'Pilih produk',
                                prefixIcon: Icon(
                                  Icons.inventory_2_outlined,
                                  color: Colors.green.shade400,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.green.shade400,
                                    width: 2,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.red),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.red,
                                    width: 2,
                                  ),
                                ),
                              ),
                              items: _products.map((product) {
                                return DropdownMenuItem<int>(
                                  value: product.id,
                                  child: Text(
                                    product.namaProduk,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedProductId = value;
                                });
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Silakan pilih produk';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Supplier Dropdown
                            DropdownButtonFormField<int>(
                              value: _selectedSupplierId,
                              decoration: InputDecoration(
                                labelText: 'Supplier *',
                                hintText: 'Pilih supplier',
                                prefixIcon: Icon(
                                  Icons.local_shipping_outlined,
                                  color: Colors.green.shade400,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.green.shade400,
                                    width: 2,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.red),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.red,
                                    width: 2,
                                  ),
                                ),
                              ),
                              items: _suppliers.map((supplier) {
                                return DropdownMenuItem<int>(
                                  value: supplier.id,
                                  child: Text(
                                    supplier.namaSupplier,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedSupplierId = value;
                                });
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Silakan pilih supplier';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Jumlah Field
                            TextFormField(
                              controller: _jumlahController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                labelText: 'Jumlah *',
                                hintText: 'Masukkan jumlah stok masuk',
                                prefixIcon: Icon(
                                  Icons.add_circle_outline,
                                  color: Colors.green.shade400,
                                ),
                                suffixText: 'unit',
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.green.shade400,
                                    width: 2,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.red),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.red,
                                    width: 2,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Jumlah tidak boleh kosong';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Jumlah harus berupa angka';
                                }
                                if (int.parse(value) < 1) {
                                  return 'Jumlah minimal 1';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Tanggal Masuk Field
                            TextFormField(
                              controller: _tanggalMasukController,
                              readOnly: true,
                              onTap: _selectDate,
                              decoration: InputDecoration(
                                labelText: 'Tanggal Masuk *',
                                hintText: 'Pilih tanggal',
                                prefixIcon: Icon(
                                  Icons.calendar_today,
                                  color: Colors.green.shade400,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    Icons.arrow_drop_down,
                                    color: Colors.green.shade400,
                                  ),
                                  onPressed: _selectDate,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.grey.shade200),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.green.shade400,
                                    width: 2,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Colors.red),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.red,
                                    width: 2,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Tanggal masuk tidak boleh kosong';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Info Text
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue.shade700,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Informasi',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue.shade900,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '* Semua field wajib diisi\nStok produk akan otomatis bertambah sesuai jumlah yang diinput',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue.shade800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Save Button
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade400,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              _isEditMode ? 'Update Stok Masuk' : 'Simpan Stok Masuk',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                    const SizedBox(height: 12),

                    // Cancel Button
                    OutlinedButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.grey.shade300, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}