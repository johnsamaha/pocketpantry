import 'package:flutter_test/flutter_test.dart';
import 'package:pocketpantry/pantry.dart';

void main() {
  final today = DateTime(2026, 12, 2);

  // Four boundary tests required by the exam.
  test('1: one day before today is Expired (-1)', () {
    expect(
        statusFor(daysLeft(DateTime(2026, 12, 1), today)), FoodStatus.expired);
  });

  test('2: today is Soon (0)', () {
    expect(statusFor(daysLeft(DateTime(2026, 12, 2), today)), FoodStatus.soon);
  });

  test('3: exactly the threshold (4) is Soon', () {
    expect(statusFor(daysLeft(DateTime(2026, 12, 6), today)), FoodStatus.soon);
  });

  test('4: threshold plus one (5) is OK', () {
    expect(statusFor(daysLeft(DateTime(2026, 12, 7), today)), FoodStatus.ok);
  });

  test('5: Rule B sorts earliest expiry first and ties by name A-Z', () {
    final items = [
      PantryItem(
          id: 'a',
          name: 'Yogurt',
          expiryDate: DateTime(2026, 12, 4),
          storageLocation: 'Fridge'),
      PantryItem(
          id: 'b',
          name: 'Rice',
          expiryDate: DateTime(2026, 12, 20),
          storageLocation: 'Pantry'),
      PantryItem(
          id: 'c',
          name: 'Eggs',
          expiryDate: DateTime(2026, 12, 4),
          storageLocation: 'Fridge'),
      PantryItem(
          id: 'd',
          name: 'Milk',
          expiryDate: DateTime(2026, 12, 3),
          storageLocation: 'Fridge'),
    ];
    final sorted = sortedItems(items);
    expect(sorted.map((item) => item.name).toList(),
        ['Milk', 'Eggs', 'Yogurt', 'Rice']);
    // The function does not unexpectedly change the original input order.
    expect(items.first.name, 'Yogurt');
  });

  test('6: calendar days ignore time of day', () {
    expect(
      daysLeft(DateTime(2026, 12, 3, 1), DateTime(2026, 12, 2, 23, 50)),
      1,
    );
  });

  test('7: days labels use the required wording', () {
    expect(daysText(-2), '2 days ago');
    expect(daysText(0), 'today');
    expect(daysText(3), 'in 3 days');
  });
  test('Same expiry day is sorted by name regardless of time', () {
    final items = [
      PantryItem(
        id: '1',
        name: 'Yogurt',
        expiryDate: DateTime(2026, 12, 5, 8),
        storageLocation: 'Fridge',
      ),
      PantryItem(
        id: '2',
        name: 'Eggs',
        expiryDate: DateTime(2026, 12, 5, 10),
        storageLocation: 'Fridge',
      ),
    ];

    expect(sortedItems(items).first.name, 'Eggs');
  });
}
