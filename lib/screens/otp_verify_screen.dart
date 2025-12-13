import 'package:flutter/material.dart';
import '../services/api.dart';

class OtpVerifyScreen extends StatefulWidget {
  final String email;
  const OtpVerifyScreen({super.key, required this.email});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final List<TextEditingController> _ctrls = List.generate(6, (_) => TextEditingController());
  bool _loading = false;

  @override
  void dispose() {
    for (final c in _ctrls) {
      c.dispose();
    }
    super.dispose();
  }

  String get otp => _ctrls.map((c) => c.text).join();

  Future<void> _verify() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.verifyOtp(widget.email, otp);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'OK')));
      Navigator.of(context).pushReplacementNamed('/reset', arguments: {'email': widget.email, 'otp': otp});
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
          Container(padding: const EdgeInsets.symmetric(vertical: 28), decoration: const BoxDecoration(color: Color(0xFF173763), borderRadius: BorderRadius.only(bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28))), child: Column(children: const [SizedBox(height: 6), Text('OTP Verify', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('Please enter your OTP', style: TextStyle(color: Colors.white70))],),),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (i) {
                      return SizedBox(
                        width: 44,
                        height: 44,
                        child: TextField(
                          controller: _ctrls[i],
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          decoration: const InputDecoration(counterText: '', border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8)))),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _verify,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF36B8FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
                      child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('VERIFY & PROCEED'),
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
