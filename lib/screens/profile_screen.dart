import 'package:flutter/material.dart';
import '../services/api.dart';
import '../routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _loading = true);
    try {
      final p = await ApiService.getProfile();
      _nameCtrl.text = p['name'] ?? '';
      _emailCtrl.text = p['email'] ?? '';
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text('Failed to load profile: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _loading = true);
    try {
      final res = await ApiService.updateProfile(_nameCtrl.text.trim(), _emailCtrl.text.trim(), _passCtrl.text.trim());
      if (!mounted) return;
      if (res.containsKey('message')) {
        messenger.showSnackBar(SnackBar(content: Text('Failed: ${res['message']}')));
      } else {
        messenger.showSnackBar(const SnackBar(content: Text('Profile updated')));
        navigator.pop();
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deleteAccount() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Delete account'),
      content: const Text('Are you sure you want to delete your account? This action cannot be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), style: ElevatedButton.styleFrom(backgroundColor: Colors.red), child: const Text('Delete'))
      ],
    ));
    if (confirm != true) return;
    setState(() => _loading = true);
    try {
      final res = await ApiService.deleteProfile();
      if (res.containsKey('message') && res['message'] == 'Deleted') {
        await ApiService.clearToken();
        if (!mounted) return;
        navigator.pushNamedAndRemoveUntil(Routes.login, (r) => false, arguments: {'role': 'customer'});
      } else {
        final msg = res['message'] ?? 'Failed to delete account';
        messenger.showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Name'), validator: (v) => v != null && v.isNotEmpty ? null : 'Required'),
            TextFormField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email'), validator: (v) => v != null && v.contains('@') ? null : 'Invalid Email'),
            TextFormField(controller: _passCtrl, decoration: const InputDecoration(labelText: 'Password (leave blank to keep)'), obscureText: true),
            const SizedBox(height: 12),
            _loading ? const CircularProgressIndicator() : Column(children: [
              SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _save, child: const Text('Save'))),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: OutlinedButton(style: OutlinedButton.styleFrom(foregroundColor: Colors.red), onPressed: _loading ? null : _deleteAccount, child: const Text('Delete account'))),
            ])
          ]),
        ),
      ),
    );
  }
}
