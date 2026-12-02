// This file contains the model and the personal rules.
// Keeping it separate makes these rules easy to test and explain.

// Student ID 202400347: last digit 7 -> threshold of 4 days.
const int soonThreshold = 4;

enum FoodStatus { expired, soon, ok }

class PantryItem {
  final String id;
  final String name;
  final DateTime expiryDate;
  final String storageLocation;
  final String barcode;

  const PantryItem({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.storageLocation,
    this.barcode = '',
  });

  // Convert an item to data that can be saved as JSON.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiryDate': formatDate(expiryDate),
        'storageLocation': storageLocation,
        'barcode': barcode,
      };

  // Rebuild a PantryItem from the saved JSON.
  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        expiryDate: DateTime.parse(json['expiryDate'] as String),
        storageLocation: json['storageLocation'] as String,
        barcode: (json['barcode'] as String?) ?? '',
      );
}

// Compare calendar dates, not hours or minutes. UTC midnight removes DST issues.
int daysLeft(DateTime expiryDate, DateTime today) {
  final expiry =
      DateTime.utc(expiryDate.year, expiryDate.month, expiryDate.day);
  final current = DateTime.utc(today.year, today.month, today.day);
  return expiry.difference(current).inDays;
}

// Rule A: negative = Expired; 0..4 = Soon; 5+ = OK.
FoodStatus statusFor(int remainingDays) {
  if (remainingDays < 0) return FoodStatus.expired;
  if (remainingDays <= soonThreshold) return FoodStatus.soon;
  return FoodStatus.ok;
}

String statusLabel(FoodStatus status) {
  switch (status) {
    case FoodStatus.expired:
      return 'Expired';
    case FoodStatus.soon:
      return 'Soon';
    case FoodStatus.ok:
      return 'OK';
  }
}

String daysText(int remainingDays) {
  if (remainingDays == 0) return 'today';
  if (remainingDays == 1) return 'in 1 day';
  if (remainingDays > 1) return 'in $remainingDays days';
  if (remainingDays == -1) return '1 day ago';
  return '${-remainingDays} days ago';
}

// Rule B: earliest expiry first; if dates match, name A-Z.
List<PantryItem> sortedItems(List<PantryItem> items) {
  final copy = List<PantryItem>.from(items);
  copy.sort((a, b) {
    final byExpiry = daysLeft(a.expiryDate, b.expiryDate);
    if (byExpiry != 0) return byExpiry;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return copy;
}

// Show yyyy-MM-dd, such as 2026-12-03, without needing another package.
String formatDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
