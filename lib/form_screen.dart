import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'pantry.dart';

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
      firstDate: isEditing
          ? DateTime(2000)
          : DateTime(today.year, today.month, today.day),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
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
          _nameController.text =
              name.length > 40 ? name.substring(0, 40) : name;
          setState(() => _barcodeMessage = name.length > 40
              ? 'Name filled (shortened to 40 characters).'
              : 'Product name filled.');
        }
      } else {
        setState(() => _barcodeMessage = 'No connection, try again');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _barcodeMessage = 'No connection, try again');
    } finally {
      if (mounted) setState(() => _lookupLoading = false);
    }
  }

  void _save() {
    final fieldsValid = _formKey.currentState!.validate();
    String? error;
    if (_expiryDate == null) {
      error = 'Choose an expiry date.';
    } else if (widget.item == null &&
        daysLeft(_expiryDate!, DateTime.now()) < 0) {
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _storage,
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
                validator: (value) =>
                    value == null ? 'Choose a storage location.' : null,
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
                child: ElevatedButton(
                  onPressed: _lookupLoading ? null : _lookUpBarcode,
                  child: _lookupLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Look up'),
                ),
              ),
              if (_barcodeMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(_barcodeMessage!),
                ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _save,
                child: Text(isEditing ? 'Save changes' : 'Save item'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
