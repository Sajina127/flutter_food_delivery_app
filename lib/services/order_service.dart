import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/cart_item.dart';

class OrderService {
  static Future<void> placeOrder({
    required Map<String, CartItem> cartItems,
    required double total,
    required String address,
    required String paymentMethod,
    String? note,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }

    String? phone;
    try {
      final profileDoc = await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(user.uid)
          .get();
      phone = profileDoc.data()?['phone'] as String?;
    } catch (_) {
      phone = null;
    }

    final items = cartItems.values
        .map(
          (item) => {
            'foodId': item.food.id,
            'name': item.food.name,
            'quantity': item.quantity,
            'price': item.food.price,
            'totalPrice': item.totalPrice,
          },
        )
        .toList();

    await FirebaseFirestore.instance.collection('orders').add({
      'userId': user.uid,
      'email': user.email,
      'phone': phone,
      'address': address,
      'note': note,
      'paymentMethod': paymentMethod,
      'total': total,
      'items': items,
      'status': 'placed',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}

