import 'package:flutter/material.dart';
import '../widgets/image_or_icon.dart';
import '../routes.dart';

class ContinueAsScreen extends StatelessWidget {
  const ContinueAsScreen({super.key});

  Widget _roleCard(BuildContext context, String title, String subtitle, IconData icon, String asset, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          // debug log
          debugPrint('ContinueAs: tapped $title');
          onTap();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: const [
              BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.02), blurRadius: 10, offset: Offset(0, 6)),
            ],
          ),
          child: Row(
            children: [
              // use asset icons if present
              ImageOrIcon(assetPath: asset, fallbackIcon: icon, size: 40),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E3B5A))),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.restaurant_menu, size: 72, color: Color(0xFF3498DB)),
                      SizedBox(height: 8),
                      Text('Foodia', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2E3B5A))),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text('Continue as', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Color(0xFF2E3B5A))),
                const SizedBox(height: 8),
                Text('Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor', style: TextStyle(color: Colors.grey.shade600)),
                const SizedBox(height: 24),
                _roleCard(context, 'CUSTOMER', 'Finding food here easier.', Icons.person, 'assets/images/man.png', () async {
                  final messenger = ScaffoldMessenger.of(context);
                  messenger.showSnackBar(const SnackBar(content: Text('Tapped CUSTOMER — navigating...')));
                  // Navigate using named route to pass arguments consistently
                  await Navigator.of(context).pushNamed(Routes.login, arguments: {'role': 'customer'});
                }),
                const SizedBox(height: 12),
                _roleCard(context, 'RESTAURANT', 'Great food faster here.', Icons.storefront, 'assets/images/waiter.png', () async {
                  final messenger = ScaffoldMessenger.of(context);
                  messenger.showSnackBar(const SnackBar(content: Text('Tapped RESTAURANT — navigating...')));
                  await Navigator.of(context).pushNamed(Routes.login, arguments: {'role': 'restaurant'});
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
