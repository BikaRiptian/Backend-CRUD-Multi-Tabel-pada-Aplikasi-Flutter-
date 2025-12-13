import 'package:flutter/material.dart';
import '../services/api.dart';
import '../routes.dart';

class ProductFormScreen extends StatefulWidget {
  final int? id;
  const ProductFormScreen({super.key, this.id});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => loading = true);
    try {
      final p = await ApiService.fetchProduct(widget.id!);
      if (!mounted) return;
      _nameCtrl.text = p['name'] ?? '';
      _descCtrl.text = p['description'] ?? '';
      _priceCtrl.text = p['price']?.toString() ?? '';
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => loading = true);
    final token = await ApiService.getToken();
    if (token == null) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please login to submit products')));
      Navigator.of(context).pushNamed(Routes.login, arguments: {'role': 'customer'});
      return;
    }
    try {
      if (widget.id == null) {
        await ApiService.createProduct(_nameCtrl.text, _descCtrl.text, _priceCtrl.text);
      } else {
        await ApiService.updateProduct(widget.id!, _nameCtrl.text, _descCtrl.text, _priceCtrl.text);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.id == null ? 'Add product' : 'Edit product')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Name'), validator: (v) => v != null && v.isNotEmpty ? null : 'Required'),
            TextFormField(controller: _descCtrl, decoration: const InputDecoration(labelText: 'Description')),
            TextFormField(controller: _priceCtrl, decoration: const InputDecoration(labelText: 'Price'), validator: (v) => v != null && v.isNotEmpty ? null : 'Required'),
            const SizedBox(height: 12),
            loading ? const CircularProgressIndicator() : SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _submit, child: const Text('Submit')))
          ]),
        ),
      ),
    );
  }
}
