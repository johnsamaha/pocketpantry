// This file intentionally replaces Flutter's generated counter-app example test.
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketpantry/pantry.dart';

void main() {
  test('8: saved item restores all fields from JSON', () {
    final original = PantryItem(
      id: '1',
      name: 'Bread',
      expiryDate: DateTime(2026, 12, 7),
      storageLocation: 'Pantry',
      barcode: '3017624010701',
    );
    final restored = PantryItem.fromJson(original.toJson());
    expect(restored.id, '1');
    expect(restored.name, 'Bread');
    expect(formatDate(restored.expiryDate), '2026-12-07');
    expect(restored.storageLocation, 'Pantry');
    expect(restored.barcode, '3017624010701');
  });
}
