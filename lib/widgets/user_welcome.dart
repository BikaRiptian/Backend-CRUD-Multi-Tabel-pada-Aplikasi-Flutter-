import 'package:flutter/material.dart';
import '../services/api.dart';

class UserWelcome extends StatefulWidget {
  const UserWelcome({super.key});

  @override
  State<UserWelcome> createState() => _UserWelcomeState();
}

class _UserWelcomeState extends State<UserWelcome> {
  String? name;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await ApiService.getProfile();
      setState(() {
        name = profile['name'] as String? ?? 'User';
      });
    } catch (_) {
      setState(() => name = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Good Morning', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        const SizedBox(height: 6),
        Text(
          '${name ?? 'Guest'} 👋',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2E3B5A)),
        ),
      ],
    );
  }
}
