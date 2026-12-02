import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pantry.dart';
import 'form_screen.dart';
import 'detail_screen.dart';

// SCREEN 1: list of pantry items, sorted using Rule B.
class PantryHomePage extends StatefulWidget {
  const PantryHomePage({super.key});

  @override
  State<PantryHomePage> createState() => _PantryHomePageState();
}

class _PantryHomePageState extends State<PantryHomePage> {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static const String _storageKey = 'pocketpantry_items';
  List<PantryItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final saved = await _prefs.getString(_storageKey);
      final decoded = saved == null ? [] : jsonDecode(saved) as List<dynamic>;
      final loaded = decoded
          .map((value) => PantryItem.fromJson(value as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() {
        _items = loaded;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load saved items.')),
      );
    }
  }

  Future<void> _saveItems() async {
    final json = jsonEncode(_items.map((item) => item.toJson()).toList());
    await _prefs.setString(_storageKey, json);
  }

  Future<void> _addItem() async {
    final item = await Navigator.push<PantryItem>(
      context,
      MaterialPageRoute(builder: (_) => const ItemFormPage()),
    );
    if (item == null || !mounted) return;
    setState(() => _items.add(item));
    await _saveItems();
  }

  Future<void> _updateItem(PantryItem updated) async {
    setState(() {
      _items = [
        for (final item in _items) item.id == updated.id ? updated : item,
      ];
    });
    await _saveItems();
  }

  Future<void> _deleteItem(String id) async {
    setState(() => _items.removeWhere((item) => item.id == id));
    await _saveItems();
  }

  Future<void> _openDetails(PantryItem item) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ItemDetailPage(
          item: item,
          onUpdate: _updateItem,
          onDelete: _deleteItem,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ordered = sortedItems(_items);
    return Scaffold(
      appBar: AppBar(title: Text('PocketPantry (${_items.length})')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ordered.isEmpty
              ? const Center(child: Text('Your pantry is empty.'))
              : ListView.builder(
                  itemCount: ordered.length,
                  itemBuilder: (context, index) {
                    final item = ordered[index];
                    final remaining = daysLeft(item.expiryDate, DateTime.now());
                    final status = statusFor(remaining);
                    return ListTile(
                      title: Text(item.name),
                      subtitle: Text(
                          '${daysText(remaining)} · ${item.storageLocation}'),
                      trailing: Text(statusLabel(status),
                          style: TextStyle(color: statusForeground(status))),
                      onTap: () => _openDetails(item),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loading ? null : _addItem,
        tooltip: 'Add item',
        child: const Icon(Icons.add),
      ),
    );
  }
}
