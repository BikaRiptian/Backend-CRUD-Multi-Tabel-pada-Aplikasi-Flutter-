import 'package:flutter/material.dart';
import '../services/api.dart';
import 'register_screen.dart';
import '../routes.dart';

class LoginScreen extends StatefulWidget {
  final String role;
  final String? email;
  const LoginScreen({super.key, required this.role, this.email});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscure = true;
  bool _keepSignIn = true;
  bool _loading = false;
  late final TextEditingController _emailCtrl;
  final _passCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    debugPrint('LoginScreen initState role=${widget.role}');
    _emailCtrl = TextEditingController(text: widget.email ?? '');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF173763),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 36),
              decoration: const BoxDecoration(
                color: Color(0xFF173763),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28)),
              ),
              child: Column(
                children: const [
                  Icon(Icons.restaurant_menu, size: 72, color: Color(0xFF79C3F0)),
                  SizedBox(height: 8),
                  Text('Foodia', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width >= 600 ? 600 : double.infinity),
                  child: Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    const SizedBox(height: 8),
                    const Text('Welcome back', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2E3B5A))),
                    const SizedBox(height: 8),
                    Text('Lorem ipsum dolor sit amet, consectetur adipisicing elit, sed do eiusmod tempor', style: TextStyle(color: Colors.grey.shade600)),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(prefixIcon: const Icon(Icons.email_outlined), hintText: 'Email', border: InputBorder.none),
                    ),
                    const Divider(),
                    TextField(
                      controller: _passCtrl,
                      obscureText: _obscure,
                      decoration: InputDecoration(prefixIcon: const Icon(Icons.lock_outline), hintText: 'Password', border: InputBorder.none, suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure))),
                    ),
                    const Divider(),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _loading
                            ? null
                            : () async {
                                setState(() => _loading = true);
                                // Capture these before awaiting to avoid build-context async issues
                                final scaffold = ScaffoldMessenger.of(context);
                                final navigator = Navigator.of(context);
                                try {
                                  debugPrint('Login attempt: email=${_emailCtrl.text}');
                                  final res = await ApiService.login(_emailCtrl.text.trim(), _passCtrl.text);
                                  debugPrint('Login response: $res');
                                  bool success = res.containsKey('token');
                                  String? message = success ? null : (res['message'] ?? 'Login failed');
                                  if (success) await ApiService.saveToken(res['token']);
                                  if (!mounted) return; // ensure widget still mounted
                                  if (success) {
                                    // Pass user role to Home screen (from response.user.role)
                                    final userRole = (res['user'] != null && res['user']['role'] != null) ? res['user']['role'] as String : widget.role;
                                    navigator.pushReplacementNamed(Routes.home, arguments: {'role': userRole});
                                  } else {
                                    scaffold.showSnackBar(SnackBar(content: Text('Login failed: ${message!} (status ${res['statusCode'] ?? ''})')));
                                  }
                                } catch (e) {
                                  if (!mounted) return;
                                  scaffold.showSnackBar(SnackBar(content: Text('Network error: $e')));
                                } finally {
                                  if (mounted) setState(() => _loading = false);
                                }
                              },
                        style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)), backgroundColor: Colors.lightBlue),
                        child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('SIGN IN'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(value: _keepSignIn, onChanged: (v) => setState(() => _keepSignIn = v ?? true)),
                            const Text('Keep Sign In')
                          ],
                        ),
                        TextButton(onPressed: () => Navigator.of(context).pushNamed('/forgot'), child: const Text('Forgot password?'))
                      ],
                    ),
                    const SizedBox(height: 12),
                    Center(child: TextButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())), child: const Text("Don't have an account?"))),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
                        onPressed: () {},
                        child: const Text('CREATE AN ACCOUNT'),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ), // end inner Column
              ), // end SingleChildScrollView
                    ), // end Container
                ),
              ),
            ), // end Expanded
        ],
      ), // end outer Column
    ), // end SafeArea
    );
  }
}
