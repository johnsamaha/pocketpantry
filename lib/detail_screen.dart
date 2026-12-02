import 'package:flutter/material.dart';
import 'pantry.dart';
import 'form_screen.dart';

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
        padding: const EdgeInsets.all(16),
        children: [
          Text('Name: ${_item.name}'),
          Text('Expiry date: ${formatDate(_item.expiryDate)}'),
          Text('Status: ${statusLabel(status)}',
              style: TextStyle(color: statusForeground(status))),
          Text('Days: ${daysText(remaining)}'),
          Text('Storage location: ${_item.storageLocation}'),
          Text(
              'Barcode: ${_item.barcode.isEmpty ? "Not provided" : _item.barcode}'),
          ElevatedButton(onPressed: _edit, child: const Text('Edit')),
          ElevatedButton(onPressed: _delete, child: const Text('Delete')),
        ],
      ),
    );
  }
}

Color statusForeground(FoodStatus status) {
  if (status == FoodStatus.expired) return Colors.red;
  if (status == FoodStatus.soon) return Colors.orange.shade800;
  return Colors.green;
}
