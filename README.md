# PocketPantry — GIN528 Final Exam Part 1

**Student:** John Jean Samaha  
**Student ID:** 202400347  
**Course:** GIN528 Mobile Programming — Fall 2026/2027  
**Framework:** Flutter (Dart)

## My three personal rules (calculated from student ID)

1. **Rule A — Soon threshold: 4 calendar days.** My last student-ID digit is **7**. According to the exam table, 2 or 7 means **4 days**. If `daysLeft < 0` the label is **Expired**, if `0 <= daysLeft <= 4` it is **Soon**, and if `daysLeft > 4` it is **OK**.
2. **Rule B — Sort by expiry date.** My second-to-last digit is **4**, which is even. Items with the closest expiry date appear first. Items with the **same expiry** are sorted by **name A–Z**.
3. **Rule C — Storage location.** Digits in 202400347 add to **22**. `22 % 3 = 1`, meaning my extra field is **Storage location**. It is required and is selected from **Fridge, Freezer, Pantry**.

**IMPORTANT:** The exam portal is the final authority for personal rules. If its signed-in result is different, update the app, tests, and README and inform the instructor.

## What the app does

PocketPantry is a small offline-first food inventory app for people who want to avoid wasting food. Users add food items and an expiry date, choose a storage location, and optionally look up a product name by barcode. The home screen displays items in expiry order with a colored status, days text, and storage location. Tapping an item opens a details screen with Edit and Delete. Deletion requires confirmation. Items are stored locally and restored at next launch.

## Why Flutter?

Flutter allows an Android app to be built quickly from one Dart codebase. I used it because it is the framework studied in mobile programming and because its built-in forms, date picker, navigation, and widgets keep the project easy to maintain and explain.

## Setup on Windows

Requires: Flutter SDK installed, VS Code, Android Studio emulator or Android phone, and internet for downloading packages / barcode lookup.

1. Extract the project ZIP. In VS Code, use **File > Open Folder** and open the `pocketpantry` folder (the one containing `pubspec.yaml`).
2. Open VS Code's terminal (PowerShell).
3. Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\SETUP_WINDOWS.ps1
```

The setup script creates the standard Android platform folder, adds the mandatory INTERNET permission to the **release** Android manifest, installs packages, and runs tests. If Android Studio has not been configured for Flutter, run `flutter doctor` and fix its warnings first.

4. Connect your phone with USB debugging enabled, or launch an Android emulator. Then:

```powershell
flutter devices
flutter run
```

**Manual setup if you do not want to run the script:**

```powershell
flutter create --platforms=android .
flutter pub get
flutter test
flutter run
```

Before building an APK, make sure `android/app/src/main/AndroidManifest.xml` has `<uses-permission android:name="android.permission.INTERNET" />` **directly inside the `<manifest>` tag and outside `<application>`**. The script handles this automatically.

## Run automated tests

```powershell
flutter test
```

Eight automated tests check the status boundaries, sort order and name tie-break, calendar-day arithmetic, text labels, and JSON round-trip.

## Build the release APK

```powershell
flutter build apk --release
```

Result: `build/app/outputs/flutter-apk/app-release.apk`. Test the **release APK** on your phone, especially the barcode lookup, before uploading it to Google Drive.

## Screens and screenshots

**Capture and commit actual screenshots before submission**, then save these files in `screenshots/` (the placeholders below will display automatically once files exist):

### List screen
![List screen](screenshots/list.png)

### Add screen
![Add screen](screenshots/add.png)

### Edit screen
![Edit screen](screenshots/edit.png)

### Details screen
![Details screen](screenshots/details.png)

Bonus screenshots (optional): `screenshots/validation.png` and `screenshots/barcode.png`.

## Manual testing checklist

- [ ] Empty list says **Your pantry is empty.**
- [ ] Title shows **PocketPantry (N)**.
- [ ] Add with blank fields shows name, date, and storage validation errors.
- [ ] Add date picker disallows past dates.
- [ ] Storage choices are exactly Fridge, Freezer, Pantry.
- [ ] Barcode `3017624010701` fills the product name when the Open Food Facts service is reachable.
- [ ] A non-existing barcode shows **Product not found**.
- [ ] Offline lookup shows **No connection, try again.**
- [ ] Loading spinner displays and Look up is disabled during a request.
- [ ] Items are sorted earliest expiry first, same-date items A–Z.
- [ ] Status is correct at -1, 0, 4, and 5 days.
- [ ] Expired=red; Soon=orange; OK=green; days and storage show in each row.
- [ ] Details show name, expiry, status, days, location, and optional barcode.
- [ ] Edit changes an item; Delete asks **Delete <name>?**, and Cancel leaves the item unchanged.
- [ ] Closing and reopening the app keeps the saved items.
- [ ] All automated tests pass with `flutter test`.

**How to demonstrate an Expired item:** Adding a past date is prohibited. Add a new item with today's/future date, open its **Details > Edit**, and change its expiry to yesterday. The edit screen intentionally allows older dates, so all three statuses can be shown without violating the rule for adding.

## Source file map

- `lib/pantry.dart` — item model, personal threshold, status, days text, sort order, and JSON conversion.
- `lib/main.dart` — application, list screen, add/edit form, barcode API call, detail screen, delete dialog, and local storage.
- `test/pantry_test.dart` — status and sorting tests.
- `test/widget_test.dart` — model / JSON persistence test.
- `STUDY_GUIDE.md` — explanation and Part 2 practice (study *before* the in-class exam).

## One improvement I would make

Add automatic notifications for foods expiring soon, so users do not have to open the app to discover them.

## Submission

1. Publish the code in a **public GitHub repository** with **at least five real, meaningful commits spread across the available project time**.
2. Upload an **under-three-minute demonstration recording** showing validation, found and not-found barcode, all statuses, sorting, editing, deleting with dialog, and persistence after restart. Share with anyone with the link.
3. Upload the **release APK** to Google Drive or OneDrive; share with anyone with the link.
4. Before **2026-12-03 09:30 Beirut time**, sign into the official submission portal, provide the three links, choose Flutter, and submit. Do not push commits after the deadline.

**Academic note:** AI tools are permitted for Part 1 by the exam instructions. Before submitting, I must personally review, adapt, test, and understand every line I submit. AI, outside notes, outside websites, and pasting outside code are not permitted in Part 2.
