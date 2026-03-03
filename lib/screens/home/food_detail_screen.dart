import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/food_item.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/food_image.dart';

class FoodDetailScreen extends StatelessWidget {
  final FoodItem food;

  const FoodDetailScreen({
    super.key,
    required this.food,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(food.name),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 800;

          final image = Expanded(
            flex: 4,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: FoodImage(
                imageUrl: food.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
          );

          final details = Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star,
                          size: 20, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(food.rating.toStringAsFixed(1)),
                      const SizedBox(width: 16),
                      Chip(
                        label: Text(food.category),
                        side: BorderSide.none,
                        backgroundColor: Colors.orange[50],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    food.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Price',
                              style: TextStyle(color: Colors.grey)),
                          Text(
                            'Rs ${food.price.toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      FilledButton.icon(
                        icon: const Icon(Icons.add_shopping_cart_outlined),
                        label: const Text('Add to cart'),
                        onPressed: () {
                          context.read<CartProvider>().addToCart(food);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${food.name} added to cart'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );

          if (isWide) {
            return Row(
              children: [
                image,
                details,
              ],
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                image,
                details,
              ],
            ),
          );
        },
      ),
    );
  }
}

