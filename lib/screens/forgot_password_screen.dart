import 'package:flutter/material.dart';
import '../services/api.dart';
// routes not needed here; navigation uses string routes

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.sendOtp(_emailCtrl.text.trim());
      final otp = res['otp'];
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'OTP sent')));
      // For development: show otp in snackbar
      if (otp != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Debug OTP: $otp')));
      // Navigate to OTP verify screen
      Navigator.of(context).pushNamed('/otp', arguments: {'email': _emailCtrl.text.trim()});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF173763),
      body: SafeArea(
        child: Column(
          children: [
            Container(padding: const EdgeInsets.symmetric(vertical: 28), decoration: const BoxDecoration(color: Color(0xFF173763), borderRadius: BorderRadius.only(bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28))), child: Column(children: const [Icon(Icons.lock_outline, size: 72, color: Color(0xFF79C3F0)), SizedBox(height: 6), Text('Forgot Password', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('Please enter your number', style: TextStyle(color: Colors.white70))],),),
            const SizedBox(height: 18),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Column(children: [TextFormField(controller: _emailCtrl, decoration: const InputDecoration(prefixIcon: Icon(Icons.phone), hintText: 'Enter Your Mobile Number', border: InputBorder.none)), const Divider(), const SizedBox(height: 8), SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _loading ? null : _send, style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)), backgroundColor: const Color(0xFF36B8FF)), child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('SEND OTP')))]),),),
            const Spacer(),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12), child: SizedBox(width: double.infinity, height: 48, child: OutlinedButton(onPressed: () => Navigator.of(context).pushReplacementNamed('/register'), style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)), backgroundColor: Colors.blue.shade50), child: const Text('CREATE ACCOUNT')))),
          ],
        ),
      ),
    );
  }
}
