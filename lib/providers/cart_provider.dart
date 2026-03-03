import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/food_item.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};
  String? _userId;

  Map<String, CartItem> get items => Map.unmodifiable(_items);

  int get itemCount =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.values.fold(0, (sum, item) => sum + item.totalPrice);

  /// Attach/detach a user so the cart can be loaded and saved per user.
  Future<void> setUser(String? userId) async {
    _userId = userId;
    if (userId == null) {
      _items.clear();
      notifyListeners();
      return;
    }

    final doc = await FirebaseFirestore.instance
        .collection('user_carts')
        .doc(userId)
        .get();

    _items.clear();

    if (doc.exists) {
      final data = doc.data();
      final items = (data?['items'] as List<dynamic>? ?? []);
      for (final raw in items) {
        final item = raw as Map<String, dynamic>;
        final food = FoodItem(
          id: item['foodId'] as String,
          name: item['name'] as String? ?? '',
          description: item['description'] as String? ?? '',
          imageUrl: item['imageUrl'] as String? ?? '',
          price: (item['price'] as num?)?.toDouble() ?? 0,
          rating: (item['rating'] as num?)?.toDouble() ?? 0,
          category: item['category'] as String? ?? 'Other',
        );
        final quantity = item['quantity'] as int? ?? 1;
        _items[food.id] = CartItem(food: food, quantity: quantity);
      }
    }

    notifyListeners();
  }

  Future<void> _saveCart() async {
    if (_userId == null) return;

    final items = _items.values
        .map(
          (item) => {
            'foodId': item.food.id,
            'name': item.food.name,
            'description': item.food.description,
            'imageUrl': item.food.imageUrl,
            'price': item.food.price,
            'rating': item.food.rating,
            'category': item.food.category,
            'quantity': item.quantity,
          },
        )
        .toList();

    await FirebaseFirestore.instance
        .collection('user_carts')
        .doc(_userId)
        .set(
      {
        'items': items,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  void addToCart(FoodItem food) {
    if (_items.containsKey(food.id)) {
      _items[food.id]!.quantity++;
    } else {
      _items[food.id] = CartItem(food: food, quantity: 1);
    }
    notifyListeners();
    unawaited(_saveCart());
  }

  void removeFromCart(String foodId) {
    _items.remove(foodId);
    notifyListeners();
    unawaited(_saveCart());
  }

  void updateQuantity(String foodId, int quantity) {
    if (!_items.containsKey(foodId)) return;
    if (quantity <= 0) {
      _items.remove(foodId);
    } else {
      _items[foodId]!.quantity = quantity;
    }
    notifyListeners();
    unawaited(_saveCart());
  }

  void clear() {
    _items.clear();
    notifyListeners();
    unawaited(_saveCart());
  }
}

