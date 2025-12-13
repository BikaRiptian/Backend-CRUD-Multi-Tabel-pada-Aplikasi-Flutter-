import 'package:flutter/material.dart';
import '../services/api.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _acceptedTerms = false;
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please accept terms and conditions')));
      return;
    }
    setState(() => _loading = true);
    try {
      await ApiService.register(_nameCtrl.text, _emailCtrl.text, _passCtrl.text);
      // The backend returns user object. We will navigate back to login.
      if (!mounted) return; // guard after async call
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registration successful. Please login.')));
      // Navigate to login, passing email to prefill
      Navigator.of(context).pushReplacementNamed('/login', arguments: {'role': 'customer', 'email': _emailCtrl.text});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FA),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32),
              decoration: const BoxDecoration(
                color: Color(0xFF173763),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28)),
              ),
              child: Column(
                children: const [
                  Icon(Icons.restaurant_menu, size: 72, color: Color(0xFF79C3F0)),
                  SizedBox(height: 4),
                  Text('Foodia', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text('Restaurant App', style: TextStyle(color: Color(0xFFE0F0FF), fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: size.width >= 600 ? 540 : size.width * 0.94),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [const BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.05), blurRadius: 18, offset: Offset(0, 8))]),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Create your account', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Text('Lorem ipsum dolor sit amet', style: TextStyle(color: Colors.grey.shade600)),
                                const SizedBox(height: 14),
                                TextFormField(controller: _nameCtrl, decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline), hintText: 'Name', border: InputBorder.none), validator: (v) => v != null && v.isNotEmpty ? null : 'Fill name'),
                                const Divider(),
                                TextFormField(controller: _emailCtrl, decoration: const InputDecoration(prefixIcon: Icon(Icons.email_outlined), hintText: 'Email', border: InputBorder.none), validator: (v) => v != null && v.contains('@') ? null : 'Invalid'),
                                const Divider(),
                                TextFormField(controller: _passCtrl, decoration: InputDecoration(prefixIcon: const Icon(Icons.lock_outline), hintText: 'Password', suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure))), obscureText: _obscure, validator: (v) => v != null && v.length >= 6 ? null : 'At least 6 chars'),
                                const SizedBox(height: 18),
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)), backgroundColor: const Color(0xFF36B8FF)),
                                    onPressed: _loading ? null : _register,
                                    child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('SIGN UP'),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(children: [
                                  Checkbox(value: _acceptedTerms, onChanged: (v) => setState(() => _acceptedTerms = v ?? false)),
                                  const Expanded(child: Text('By tapping "Sign Up" you accept our terms and Condition', style: TextStyle(fontSize: 12))),
                                ]),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Center(child: TextButton(onPressed: () => Navigator.of(context).pushReplacementNamed('/login', arguments: {'role': 'customer'}), child: const Text('Already have account?'))),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: size.width >= 600 ? 360 : double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: null, // disabled
                            style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)), backgroundColor: Colors.grey.shade200, foregroundColor: Colors.grey),
                            child: const Text('SIGN IN'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
