import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ApiService _api = ApiService();
  ProductModel? _product;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await _api.fetchProductById(widget.productId);
      setState(() => _product = p);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  void _edit() async {
    if (_product == null) return;
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: _product)),
    );
    if (updated == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Detail'),
        actions: [
          IconButton(onPressed: _edit, icon: const Icon(Icons.edit)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text('Error: $_error'))
          : _product == null
          ? const Center(child: Text('No data'))
          : Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_product!.img != null && _product!.img!.isNotEmpty)
              Center(
                child: Image.network(
                  _product!.img!,
                  height: 180,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 80),
                ),
              ),
            const SizedBox(height: 12),
            Text('Name: ${_product!.productName ?? '-'}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text('Code: ${_product!.productCode ?? '-'}'),
            const SizedBox(height: 8),
            Text('Qty: ${_product!.qty ?? 0}'),
            const SizedBox(height: 8),
            Text('UnitPrice: ${_product!.unitPrice ?? 0}'),
            const SizedBox(height: 8),
            Text('TotalPrice: ${_product!.totalPrice ?? 0}'),
          ],
        ),
      ),
    );
  }
}
