import 'package:flutter/material.dart';
import '../services/api.dart';
import '../routes.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final int id;
  const ProductDetailScreen({super.key, required this.id});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Map<String, dynamic>? product;
  bool loading = true;
  bool isOwner = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    if (!mounted) return;
    setState(() => loading = true);
    try {
      final res = await ApiService.fetchProduct(widget.id);
      if (!mounted) return;
      setState(() => product = res);
      // determine ownership (best effort): get current profile and compare ids
      try {
        final profile = await ApiService.getProfile();
        if (!mounted) return;
        final pid = profile['id'] ?? -1;
        final role = profile['role'] as String? ?? 'customer';
        final ownerId = (res['userId'] ?? -1);
        setState(() => isOwner = (pid == ownerId) || role == 'admin' || role == 'manager');
      } catch (err) {
        // ignore if not logged in or profile unavailable
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product detail')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(product?['name'] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(product?['description'] ?? ''),
                const SizedBox(height: 8),
                Text('\$${product?['price'] ?? ''}'),
                const SizedBox(height: 12),
                Row(children: [
                  if (isOwner) ElevatedButton(onPressed: () { Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductFormScreen(id: widget.id))); }, child: const Text('Edit')),
                  if (isOwner) const SizedBox(width: 8),
                  if (isOwner) OutlinedButton(onPressed: () async { 
                    // try delete with locally-captured result then update UI once
                    final token = await ApiService.getToken();
                    if (token == null) {
                      if (!mounted) return;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please login to delete product')));
                        Navigator.of(context).pushNamed(Routes.login, arguments: {'role': 'customer'});
                      });
                      return;
                    }
                    String? error;
                    try {
                      await ApiService.deleteProduct(widget.id);
                    } catch (e) {
                      error = 'Error deleting: $e';
                    }
                    if (!mounted) return;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      if (error == null) {
                        Navigator.of(context).pop();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
                      }
                    });
                  }, child: const Text('Delete'))
                ])
              ]),
            ),
    );
  }
}
