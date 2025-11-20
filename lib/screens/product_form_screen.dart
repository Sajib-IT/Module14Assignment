import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _api = ApiService();

  late TextEditingController _nameCtrl;
  late TextEditingController _codeCtrl;
  late TextEditingController _imgCtrl;
  late TextEditingController _qtyCtrl;
  late TextEditingController _unitPriceCtrl;
  late TextEditingController _totalPriceCtrl;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.productName ?? '');
    _codeCtrl = TextEditingController(text: p?.productCode?.toString() ?? '');
    _imgCtrl = TextEditingController(text: p?.img ?? '');
    _qtyCtrl = TextEditingController(text: p?.qty?.toString() ?? '');
    _unitPriceCtrl = TextEditingController(text: p?.unitPrice?.toString() ?? '');
    _totalPriceCtrl = TextEditingController(text: p?.totalPrice?.toString() ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _imgCtrl.dispose();
    _qtyCtrl.dispose();
    _unitPriceCtrl.dispose();
    _totalPriceCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final product = ProductModel(
      productName: _nameCtrl.text.trim(),
      productCode: _codeCtrl.text.isEmpty ? null : int.tryParse(_codeCtrl.text.trim()),
      img: _imgCtrl.text.trim(),
      qty: int.tryParse(_qtyCtrl.text.trim()) ?? 0,
      unitPrice: int.tryParse(_unitPriceCtrl.text.trim()) ?? 0,
      totalPrice: int.tryParse(_totalPriceCtrl.text.trim()) ?? 0,
    );

    try {
      if (widget.product == null) {
        await _api.createProduct(product);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Created')));
        Navigator.pop(context, true);
      } else {
        final id = widget.product!.id;
        if (id == null) throw Exception('Product id is null');
        await _api.updateProduct(id, product);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Updated')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Product' : 'Create Product')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Product Name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _codeCtrl,
                decoration: const InputDecoration(labelText: 'Product Code'),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _imgCtrl,
                decoration: const InputDecoration(labelText: 'Image URL'),
                keyboardType: TextInputType.url,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _qtyCtrl,
                decoration: const InputDecoration(labelText: 'Qty'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _unitPriceCtrl,
                decoration: const InputDecoration(labelText: 'Unit Price'),
                keyboardType: TextInputType.number,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _totalPriceCtrl,
                decoration: const InputDecoration(labelText: 'Total Price'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              _saving
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                onPressed: _save,
                child: Text(isEdit ? 'Update' : 'Create'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
