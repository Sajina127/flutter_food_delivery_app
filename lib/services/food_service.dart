import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/food_item.dart';

class FoodService {
  static final CollectionReference<Map<String, dynamic>> _foodsRef =
      FirebaseFirestore.instance.collection('foods');

  static Stream<List<FoodItem>> listenToFoods() {
    return _foodsRef.snapshots().map(
      (snapshot) {
        return snapshot.docs
            .map(
              (doc) => FoodItem.fromMap(
                doc.id,
                doc.data(),
              ),
            )
            .toList();
      },
    );
  }

  static Future<List<FoodItem>> fetchFoodsOnce() async {
    final snapshot = await _foodsRef.get();
    return snapshot.docs
        .map((doc) => FoodItem.fromMap(doc.id, doc.data()))
        .toList();
  }
}

