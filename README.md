# PocketPantry

**Student:** John Jean Samaha  
**Student ID:** 202400347  
**Course:** GIN528 - Mobile Programming  
**Semester:** Fall 2026/2027

## Personal Rules

### Rule A - Soon Threshold

The last digit of my student ID is 7, so my Soon threshold is 4 days.

- Expired: daysLeft < 0
- Soon: 0 <= daysLeft <= 4
- OK: daysLeft > 4

### Rule B - Sort Order

The second-to-last digit of my student ID is 4, which is even.

Items are sorted by expiry date, from the fewest days remaining to the most. If two items expire on the same day, they are sorted alphabetically by name.

### Rule C - Extra Field

Sum of the digits of my student ID:

2 + 0 + 2 + 4 + 0 + 0 + 3 + 4 + 7 = 22

22 % 3 = 1

Therefore, my extra field is Storage Location.

The available locations are:

- Fridge
- Freezer
- Pantry

## Project Description

PocketPantry is a mobile application that helps users keep track of their food and expiry dates to reduce food waste.

## Features

- Display food items with their expiry status and remaining days.
- Sort items by expiry date and name.
- Add and edit food items with form validation.
- Select a storage location.
- Look up product names using barcodes.
- View item details.
- Delete items with a confirmation dialog.
- Save items locally so they remain available after restarting the application.

## Framework

The application is developed using Flutter and Dart.

I chose Flutter because it provides built-in widgets for lists, forms, buttons, navigation and date pickers. It also allows me to develop and test the application directly on my Android phone.

The interface uses standard Material widgets to keep the application simple and easy to use.

## Dependencies

- http: Used to send requests to the Open Food Facts API.
- shared_preferences: Used to save and retrieve food items locally.

## Project Structure

| File               | Description                              |
| ------------------ | ---------------------------------------- |
| main.dart          | Starts the application                   |
| pantry.dart        | Data model, personal rules and sorting   |
| home_screen.dart   | Food list and local storage              |
| form_screen.dart   | Add, edit, validation and barcode lookup |
| detail_screen.dart | Item details and delete confirmation     |
| pantry_test.dart   | Tests for the application rules          |
| json_test.dart     | Tests for JSON conversion                |

## How to Run

Requirements:

- Flutter SDK
- Android Studio or Android SDK
- Android phone or emulator

Clone the repository:

```bash
git clone https://github.com/johnsamaha/pocketpantry.git
cd pocketpantry
```

Install the dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

## Automated Tests

To run the tests:

```bash
flutter test
```

The application contains 9 passing automated tests covering status boundaries, calendar day calculations, sorting, alphabetical tie-breaking, days text and JSON conversion.

## Screenshots

### List and Add Screens

| List Screen                                  | Add Screen                                  |
| -------------------------------------------- | ------------------------------------------- |
| <img src="screenshots/list.png" width="250"> | <img src="screenshots/add.png" width="250"> |

### Detail and Edit Screens

| Detail Screen                                   | Edit Screen                                  |
| ----------------------------------------------- | -------------------------------------------- |
| <img src="screenshots/details.png" width="250"> | <img src="screenshots/edit.png" width="250"> |

## Future Improvement

I would add notifications to remind users when food items are about to expire, without requiring them to open the application every day.
