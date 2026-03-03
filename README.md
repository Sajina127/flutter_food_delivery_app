## Food Delivery Flutter App

This is a responsive Flutter food delivery app with Firebase backend.

It includes:
- **Authentication**: email/password login & signup using Firebase Auth
- **Home**: food listing from Firestore with images, category, rating, and search-like UX
- **Food details**: full description and add-to-cart from detail view
- **Cart**: view items, change quantity, remove, and see total price
- **Checkout**: delivery address form and simulated payment confirmation

### 1. Requirements

- Flutter SDK installed
- A Firebase project (Web, Android, and/or iOS configured)
- FlutterFire CLI installed (`dart pub global activate flutterfire_cli`)

### 2. Install dependencies

In the project root:

```bash
flutter pub get
```

### 3. Connect Firebase (very important)

1. Log into Firebase and create a new project.
2. Add an app for each platform you want (Android, iOS, Web) and follow the steps.
3. From the project root run:

```bash
flutterfire configure
```

4. Select your Firebase project and platforms.
5. This generates `lib/firebase_options.dart`. The app expects this file (see `lib/services/firebase_initializer.dart`).

### 4. Enable Firebase services

In Firebase Console:

- **Authentication → Sign-in method**: enable **Email/Password**.
- **Firestore Database**: create a database in test mode (or your own rules).

Create a collection named **`foods`** with documents that have at least these fields:

- `name` (string)
- `description` (string)
- `imageUrl` (string, can be any image URL)
- `price` (number)
- `rating` (number, e.g. 4.5)
- `category` (string, e.g. "Burger", "Pizza")

Example document:

```json
{
  "name": "Cheese Burger",
  "description": "Juicy grilled beef patty with melted cheese and fresh veggies.",
  "imageUrl": "https://images.pexels.com/photos/1639562/pexels-photo-1639562.jpeg",
  "price": 7.99,
  "rating": 4.6,
  "category": "Burger"
}
```

### 5. Run the app

```bash
flutter run
```

### 6. Main screens

- `SplashScreen`: waits for Firebase auth state and routes to login or home.
- `LoginScreen` / `SignupScreen`: email/password authentication.
- `HomeScreen`: hero banner + list/grid of foods from Firestore, add to cart, and go to detail.
- `FoodDetailScreen`: big image, full description, price, rating, category, and add-to-cart.
- `CartScreen`: item list with quantity control and total.
- `CheckoutScreen`: address form and **simulated** payment with success dialog.

You can later replace the simulated payment in `CheckoutScreen` with a real gateway (e.g., Stripe) using the included `flutter_stripe` dependency.

