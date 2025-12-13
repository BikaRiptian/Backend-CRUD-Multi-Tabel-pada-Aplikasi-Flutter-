import 'package:flutter/material.dart';
import '../services/api.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';
import '../routes.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<dynamic> products = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    if (!mounted) return;
    setState(() => loading = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final res = await ApiService.fetchProducts();
      if (!mounted) return;
      setState(() => products = res);
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final navigator = Navigator.of(context);
          final token = await ApiService.getToken();
          if (!mounted) return;
          if (token == null) {
            messenger.showSnackBar(const SnackBar(content: Text('Please login to add products')));
            navigator.pushNamed(Routes.login, arguments: {'role': 'customer'});
            return;
          }
          await navigator.push(MaterialPageRoute(builder: (_) => const ProductFormScreen()));
          if (!mounted) return;
          _fetch();
        },
        child: const Icon(Icons.add),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: products.length,
              itemBuilder: (ctx, i) {
                final p = products[i];
                return ListTile(
                  title: Text(p['name'] ?? ''),
                  subtitle: Text('By ${p['userName'] ?? 'Unknown'}'),
                  trailing: Text('\$${p['price']}'),
                  onTap: () async {
                    final navigator = Navigator.of(context);
                    await navigator.push(MaterialPageRoute(builder: (_) => ProductDetailScreen(id: p['id'])));
                    _fetch();
                  },
                );
              },
            ),
    );
  }
}
