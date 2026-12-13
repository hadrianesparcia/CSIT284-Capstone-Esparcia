# Canteen Pre-Order System

> A Flutter mobile app that lets students pre-order canteen food and track their orders in real time, backed by Cloud Firestore.

## Project Overview

**Problem.** During breaks, school canteens get crowded. Students spend most of their break time in line, and canteen staff have no way to prepare orders ahead of time.

**Intended users.** Students who order food, and canteen staff who prepare and release orders.

**Purpose.** The app lets a student browse the menu, build a cart, and place an order using their student ID. The order is saved to the cloud, and the student can follow its status (Pending → Ready) and cancel it while it is still pending. Payment is cash on pickup.

## Project Objectives

1. Provide a searchable, category-filtered digital canteen menu.
2. Let students place, view, update the status of, and cancel orders (full CRUD).
3. Persist and synchronise order data in real time using Cloud Firestore.
4. Validate user input and handle errors gracefully.
5. Apply object-oriented design principles and recognised design patterns in a clean, layered code structure.

## Student Information

| | |
|---|---|
| **Full Name** | Hadrian Esparcia |
| **Course** | BSIT |
| **Subject** | CSIT284 – Object-Oriented Software Design (Individual Capstone) |
| **Year and Section** | 3rd Year – Section G02 |

## Features

- **Menu browsing** – 12 items across 4 categories (Meals, Snacks, Drinks, Dessert) with photos
- **Search and category filter** – live text search combined with category chips
- **Shopping cart** – add items, increase/decrease quantity, swipe-to-delete, clear cart, live running total
- **Order placement** – student ID validation (6–10 digits) before an order is accepted
- **Real-time order tracking** – orders stream from Firestore and update instantly
- **Order status** – Pending / Ready status chips
- **Order cancellation** – confirmation dialog; only pending orders can be cancelled
- **Staff simulation** – "Mark as Ready" button to demonstrate the update flow
- **Error handling** – snackbars for invalid input and failed network/database operations; graceful image fallback icons

## Technologies Used

| Category | Technology |
|---|---|
| Language | Dart |
| Framework | Flutter (Material 3) |
| Database | Cloud Firestore (NoSQL, real-time) |
| Backend services | Firebase Core |
| State management | `ChangeNotifier` + `ListenableBuilder` (built into Flutter) |
| Tools | Git, GitHub, Android Studio / VS Code, FlutterFire CLI |
| Testing | `flutter_test` |

## Software Design

### Architecture

The app follows a layered, MVVM-style structure. Views never touch Firestore directly; they talk to a single state object, which owns the data logic.

```
┌──────────────────────────────────────────────┐
│ View layer      lib/screens, lib/widgets     │
│ Menu / Cart / Orders screens, cards, chips   │
└───────────────────────┬──────────────────────┘
                        │ listens (Observer)
┌───────────────────────▼──────────────────────┐
│ State layer     lib/state/app_state.dart     │
│ AppState (Singleton + ChangeNotifier)        │
│ cart logic + Firestore CRUD                  │
└───────────────────────┬──────────────────────┘
                        │ serialises
┌───────────────────────▼──────────────────────┐
│ Model layer     lib/models                   │
│ MenuItem, CartLine, Order, OrderStatus       │
└───────────────────────┬──────────────────────┘
                        │
              ┌─────────▼─────────┐
              │ Cloud Firestore   │  collection: orders
              └───────────────────┘
```

### Project Structure

```
lib/
├── main.dart                 # Entry point, Firebase init, app theme
├── firebase_options.dart     # Generated FlutterFire configuration
├── data/dummy_data.dart      # Static menu catalogue
├── models/
│   ├── menu_item.dart        # Immutable menu item
│   └── order.dart            # CartLine, Order, OrderStatus (+ Firestore mapping)
├── state/app_state.dart      # Cart logic and order CRUD
├── screens/
│   ├── menu_screen.dart      # Browse, search, filter
│   ├── cart_screen.dart      # Cart editing and checkout
│   └── orders_screen.dart    # Order list, cancel, mark ready
└── widgets/
    ├── menu_item_card.dart   # Reusable product card
    └── status_chip.dart      # Reusable status indicator
```

### Design Patterns

| Pattern | Where it is used |
|---|---|
| **Singleton** | `AppState.instance` provides one shared source of truth for the cart and orders |
| **Observer** | `AppState extends ChangeNotifier`; screens subscribe with `ListenableBuilder` and rebuild when it changes |
| **Factory** | `Order.fromDoc()` and `CartLine.fromMap()` build objects from Firestore data |
| **Composition** | `Order` has many `CartLine`s, and each `CartLine` has a `MenuItem` |

### Object-Oriented Principles Applied

- **Encapsulation** – cart rules (merge duplicates, remove at quantity 0) and order rules (only pending orders can be cancelled) live inside `AppState`, not in the UI. Computed values such as `subtotal`, `total`, `cartCount` and `cartTotal` are getters.
- **Abstraction** – screens call `placeOrder()`, `cancelOrder()` and `markReady()` without knowing how Firestore is queried.
- **Single Responsibility** – models only describe data, `AppState` handles logic and persistence, widgets only render.
- **Reusability / Composition over inheritance** – `MenuItemCard` and `StatusChip` are reused across screens.
- **Immutability** – `MenuItem` is a `const` class with `final` fields; `OrderStatus` is an `enum` rather than raw strings.
- **Separation of concerns** – the UI layer has no database code.

### Performance Considerations

- The menu grid does not rebuild when the cart changes; only the bottom `_CartBar` listens to `AppState`.
- Images are decoded at reduced size (`cacheWidth`) and wrapped in `RepaintBoundary`.

## Installation and Setup Instructions

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK `^3.13.7`, as set in `pubspec.yaml`)
- Android Studio or VS Code with the Flutter plugin
- An Android emulator or physical device (or Chrome for web)

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/hadrianesparcia/CSIT284-Capstone-Esparcia.git
   cd CSIT284-Capstone-Esparcia
   ```
2. **Install dependencies**
   ```bash
   flutter pub get
   ```
3. **Configure the database (Firebase)**
   The repository already includes configuration for the Firebase project `esparcia-3b10a` (`lib/firebase_options.dart`, `android/app/google-services.json`), so the app works out of the box.
   To use your own Firebase project instead:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Then in the Firebase Console, enable **Cloud Firestore** (test mode is fine for a demo). Data is stored in an `orders` collection that is created automatically on the first order.
4. **Run the application**
   ```bash
   flutter run
   ```
5. **(Optional) Run the tests**
   ```bash
   flutter test
   ```

### How to Use
1. Browse or search the menu and tap **+** to add items.
2. Tap **View cart**, adjust quantities, enter a student ID (6–10 digits) and tap **Place Order**.
3. On **My Orders**, watch the status, cancel a pending order, or tap **Mark as Ready** to simulate staff.

## Screenshots
![alt text](5th.jfif) ![alt text](4th.jfif) ![alt text](3rd.jfif) ![alt text](2nd.jfif) ![alt text](first.jfif)


## Known Limitations

- **No authentication.** A student is identified only by the ID typed at checkout, which is not verified.
- **My Orders is session-based.** The order list is loaded for the student ID entered at checkout, so it is empty after restarting the app until another order is placed.
- **Staff actions are simulated.** "Mark as Ready" is a button in the student view; there is no separate staff app or admin dashboard.
- **Static menu.** Menu items are hard-coded in `dummy_data.dart`, not stored in the database.
- **No online payment.** Payment is cash on pickup.
- **Open Firestore rules.** Test-mode security rules are assumed for the demo and are not production-safe.
- **Limited automated tests.** Only a basic widget test is included.

## Future Improvements

- Student login (Firebase Authentication) and role-based access for staff
- A dedicated staff/admin app to manage incoming orders and update the menu
- Move the menu to Firestore so prices and availability can change live
- Introduce a **Repository** layer to separate Firestore access from `AppState`
- Push notifications when an order is ready
- Cashless payment (e.g., GCash) and order history/reports
- Unit tests for cart logic and order mapping, plus stricter Firestore security rules
- Compress the food images to reduce the app size

## License

Developed for academic purposes as the CSIT284 Individual Capstone Project.
