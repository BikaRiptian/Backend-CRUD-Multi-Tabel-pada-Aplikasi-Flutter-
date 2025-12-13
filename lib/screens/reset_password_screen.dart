import 'package:flutter/material.dart';
import '../services/api.dart';
import '../routes.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;
  final String otp;
  const ResetPasswordScreen({super.key, required this.email, required this.otp});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_passCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password too short')));
      return;
    }
    if (_passCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await ApiService.resetPassword(widget.email, widget.otp, _passCtrl.text);
      if (!mounted) return;
      final scaffold = ScaffoldMessenger.of(context);
      scaffold.showSnackBar(SnackBar(content: Text(res['message'] ?? 'Password updated')));
      // Auto-login with new password
      final loginRes = await ApiService.login(widget.email, _passCtrl.text);
      if (loginRes.containsKey('token')) {
        await ApiService.saveToken(loginRes['token']);
        if (!mounted) return;
        final navigator = Navigator.of(context);
        navigator.pushReplacementNamed(Routes.home);
        return;
      }
      // otherwise go back to login
      if (!mounted) return;
      final navigator = Navigator.of(context);
      navigator.pushReplacementNamed(Routes.login, arguments: {'role': 'customer', 'email': widget.email});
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
        child: Column(children: [
          Container(padding: const EdgeInsets.symmetric(vertical: 28), decoration: const BoxDecoration(color: Color(0xFF173763), borderRadius: BorderRadius.only(bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28))), child: Column(children: const [SizedBox(height: 6), Text('Forgot Password', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('Please enter your number', style: TextStyle(color: Colors.white70))],),),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Column(
                children: [
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(prefixIcon: const Icon(Icons.lock_outline), hintText: 'New Password', suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure))),
                  ),
                  const Divider(),
                  TextField(controller: _confirmCtrl, obscureText: _obscure, decoration: const InputDecoration(prefixIcon: Icon(Icons.lock_outline), hintText: 'Confirm Password', border: InputBorder.none)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF36B8FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
                      child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('SUBMIT'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12), child: SizedBox(width: double.infinity, height: 48, child: OutlinedButton(onPressed: () => Navigator.of(context).pushReplacementNamed('/register'), style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)), backgroundColor: Colors.blue.shade50), child: const Text('CREATE ACCOUNT')))),
        ]),
      ),
    );
  }
}
