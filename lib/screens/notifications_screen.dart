import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('notifications') ?? '[]';
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _items = decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } else {
        _items = [];
      }
    } catch (_) {
      _items = [];
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('notifications', jsonEncode(_items));
  }

  Future<void> _addTestNotification() async {
    final now = DateTime.now().toIso8601String();
    _items.insert(0, {'title': 'Test notification', 'body': 'This is a demo notification', 'when': now, 'read': false});
    await _save();
    if (mounted) setState(() {});
  }

  Future<void> _clearAll() async {
    _items.clear();
    await _save();
    if (mounted) setState(() {});
  }

  Future<void> _toggleRead(int index) async {
    _items[index]['read'] = !(_items[index]['read'] == true);
    await _save();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(onPressed: _addTestNotification, icon: const Icon(Icons.add)),
          IconButton(onPressed: _clearAll, icon: const Icon(Icons.delete_forever)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('No notifications yet'),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _addTestNotification, child: const Text('Add demo'))
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(8),
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (ctx, i) {
                      final it = _items[i];
                      final read = it['read'] == true;
                      return ListTile(
                        title: Text(it['title'] ?? ''),
                        subtitle: Text(it['body'] ?? ''),
                        trailing: Column(mainAxisSize: MainAxisSize.min, children: [Text(it['when']?.toString().split('T').first ?? ''), IconButton(onPressed: () => _toggleRead(i), icon: Icon(read ? Icons.mark_email_read : Icons.mark_email_unread))]),
                        onTap: () => _toggleRead(i),
                      );
                    },
                  ),
                )),
    );
  }
}
