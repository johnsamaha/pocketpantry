import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'pantry.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PocketPantryApp());
}

class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PocketPantry',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        scaffoldBackgroundColor: const Color(0xFFF7FAF9),
      ),
      home: const PantryHomePage(),
    );
  }
}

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
      appBar: AppBar(
        title: Text('PocketPantry (${_items.length})'),
        centerTitle: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ordered.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.kitchen_outlined, size: 64, color: Colors.teal),
                      SizedBox(height: 16),
                      Text('Your pantry is empty.'),
                      SizedBox(height: 8),
                      Text('Tap Add item to get started.'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
                  itemCount: ordered.length,
                  itemBuilder: (context, index) {
                    final item = ordered[index];
                    final remaining = daysLeft(item.expiryDate, DateTime.now());
                    final status = statusFor(remaining);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        title: Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${daysText(remaining)}  ·  ${item.storageLocation}',
                        ),
                        trailing: Chip(
                          label: Text(
                            statusLabel(status),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: statusForeground(status),
                            ),
                          ),
                          backgroundColor: statusBackground(status),
                          side: BorderSide.none,
                        ),
                        onTap: () => _openDetails(item),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }
}

// Colors are cosmetic; status calculations are in pantry.dart.
Color statusForeground(FoodStatus status) {
  switch (status) {
    case FoodStatus.expired:
      return Colors.red.shade900;
    case FoodStatus.soon:
      return Colors.orange.shade900;
    case FoodStatus.ok:
      return Colors.green.shade900;
  }
}

Color statusBackground(FoodStatus status) {
  switch (status) {
    case FoodStatus.expired:
      return Colors.red.shade100;
    case FoodStatus.soon:
      return Colors.orange.shade100;
    case FoodStatus.ok:
      return Colors.green.shade100;
  }
}

// SCREEN 2: same form for adding and editing (less duplicated code).
class ItemFormPage extends StatefulWidget {
  final PantryItem? item; // null means Add; non-null means Edit.

  const ItemFormPage({super.key, this.item});

  @override
  State<ItemFormPage> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends State<ItemFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _barcodeController = TextEditingController();
  DateTime? _expiryDate;
  String? _storage;
  String? _dateError;
  String? _barcodeMessage;
  bool _lookupLoading = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _nameController.text = item.name;
      _barcodeController.text = item.barcode;
      _expiryDate = item.expiryDate;
      _storage = item.storageLocation;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final isEditing = widget.item != null;
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? today,
      // Cannot choose past expiry when ADDING; editing can change it.
      firstDate: isEditing ? DateTime(2000) : DateTime(today.year, today.month, today.day),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _expiryDate = picked;
      _dateError = null;
    });
  }

  Future<void> _lookUpBarcode() async {
    final barcode = _barcodeController.text.trim();
    if (barcode.isEmpty) {
      setState(() => _barcodeMessage = 'Enter a barcode.');
      return;
    }
    if (!RegExp(r'^\d+$').hasMatch(barcode)) {
      setState(() => _barcodeMessage = 'Use digits only.');
      return;
    }

    setState(() {
      _lookupLoading = true;
      _barcodeMessage = null;
    });

    try {
      final uri = Uri.https(
        'world.openfoodfacts.org',
        '/api/v2/product/$barcode.json',
        {'fields': 'product_name'},
      );
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'PocketPantry-StudentProject/1.0'},
      ).timeout(const Duration(seconds: 12));

      if (!mounted) return;
      if (response.statusCode == 404) {
        setState(() => _barcodeMessage = 'Product not found');
      } else if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final product = data['product'];
        final productName = product is Map ? product['product_name'] : null;
        if (data['status'] == 0 ||
            productName is! String ||
            productName.trim().isEmpty) {
          setState(() => _barcodeMessage = 'Product not found');
        } else {
          final name = productName.trim();
          _nameController.text = name.length > 40 ? name.substring(0, 40) : name;
          setState(() => _barcodeMessage = name.length > 40
              ? 'Name filled (shortened to 40 characters).'
              : 'Product name filled.');
        }
      } else {
        setState(() => _barcodeMessage = 'No connection, try again.');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _barcodeMessage = 'No connection, try again.');
    } finally {
      if (mounted) setState(() => _lookupLoading = false);
    }
  }

  void _save() {
    final fieldsValid = _formKey.currentState!.validate();
    String? error;
    if (_expiryDate == null) {
      error = 'Choose an expiry date.';
    } else if (widget.item == null && daysLeft(_expiryDate!, DateTime.now()) < 0) {
      error = 'Expiry date cannot be in the past.';
    }
    setState(() => _dateError = error);
    if (!fieldsValid || error != null) return;

    final result = PantryItem(
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      expiryDate: _expiryDate!,
      storageLocation: _storage!,
      barcode: _barcodeController.text.trim(),
    );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.item != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit item' : 'Add item')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameController,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Name *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a name.';
                }
                if (value.trim().length > 40) {
                  return 'Name must be at most 40 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            const Text('Expiry date *'),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(_expiryDate == null
                  ? 'Choose expiry date'
                  : formatDate(_expiryDate!)),
            ),
            if (_dateError != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _dateError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _storage,
              decoration: const InputDecoration(
                labelText: 'Storage location *',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'Fridge', child: Text('Fridge')),
                DropdownMenuItem(value: 'Freezer', child: Text('Freezer')),
                DropdownMenuItem(value: 'Pantry', child: Text('Pantry')),
              ],
              onChanged: (value) => setState(() => _storage = value),
              validator: (value) => value == null
                  ? 'Choose a storage location.'
                  : null,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _barcodeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Barcode (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonalIcon(
                onPressed: _lookupLoading ? null : _lookUpBarcode,
                icon: _lookupLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
                label: const Text('Look up'),
              ),
            ),
            if (_barcodeMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_barcodeMessage!),
              ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(isEditing ? 'Save changes' : 'Save item'),
            ),
          ],
        ),
      ),
    );
  }
}

// SCREEN 3: details, edit navigation, and confirmation dialog.
class ItemDetailPage extends StatefulWidget {
  final PantryItem item;
  final Future<void> Function(PantryItem) onUpdate;
  final Future<void> Function(String) onDelete;

  const ItemDetailPage({
    super.key,
    required this.item,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  late PantryItem _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  Future<void> _edit() async {
    final updated = await Navigator.push<PantryItem>(
      context,
      MaterialPageRoute(builder: (_) => ItemFormPage(item: _item)),
    );
    if (updated == null || !mounted) return;
    await widget.onUpdate(updated);
    if (!mounted) return;
    setState(() => _item = updated);
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${_item.name}?'),
        content: const Text('This item will be removed from your pantry.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await widget.onDelete(_item.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final remaining = daysLeft(_item.expiryDate, DateTime.now());
    final status = statusFor(remaining);
    return Scaffold(
      appBar: AppBar(title: const Text('Item details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(_item.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(title: const Text('Expiry date'), subtitle: Text(formatDate(_item.expiryDate))),
                const Divider(height: 1),
                ListTile(title: const Text('Status'), subtitle: Text(statusLabel(status), style: TextStyle(color: statusForeground(status), fontWeight: FontWeight.bold))),
                const Divider(height: 1),
                ListTile(title: const Text('Days'), subtitle: Text(daysText(remaining))),
                const Divider(height: 1),
                ListTile(title: const Text('Storage location'), subtitle: Text(_item.storageLocation)),
                const Divider(height: 1),
                ListTile(title: const Text('Barcode'), subtitle: Text(_item.barcode.isEmpty ? 'Not provided' : _item.barcode)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _edit,
            icon: const Icon(Icons.edit),
            label: const Text('Edit'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
