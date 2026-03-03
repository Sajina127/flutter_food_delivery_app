import 'package:esewa_flutter/esewa_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../../services/order_service.dart';
import '../../widgets/contact_footer.dart';
import '../home/home_screen.dart';

class CheckoutScreen extends StatefulWidget {
  static const routeName = '/checkout';

  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

enum PaymentMethod { esewa, cod }

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _noteController = TextEditingController();
  bool _processingPayment = false;
  PaymentMethod _paymentMethod = PaymentMethod.esewa;

  @override
  void dispose() {
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _completeOrder(double total, String paymentMethod) async {
    if (!mounted) return;
    final cart = context.read<CartProvider>();

    await OrderService.placeOrder(
      cartItems: cart.items,
      total: total,
      address: _addressController.text.trim(),
      paymentMethod: paymentMethod,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    cart.clear();

    setState(() => _processingPayment = false);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Payment Successful'),
        content: Text(
          'Your order of Rs ${total.toStringAsFixed(2)} has been placed!\n\n'
          'Delivery to: ${_addressController.text}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).popUntil(
                (route) => route.settings.name == HomeScreen.routeName,
              );
            },
            child: const Text('Back to Home'),
          ),
        ],
      ),
    );
  }

  Future<void> _payWithEsewa(double total) async {
    final result = await Esewa.i.init(
      context: context,
      eSewaConfig: ESewaConfig.dev(
        amt: total,
        su: 'https://developer.esewa.com.np/success',
        fu: 'https://developer.esewa.com.np/failure',
        pid: 'EPAYTEST',
      ),
    );

    if (!mounted) return;

    if (result.hasData) {
      await _completeOrder(total, 'esewa');
    } else {
      throw Exception(result.error ?? 'eSewa payment failed or cancelled');
    }
  }

  Future<void> _onPayPressed() async {
    if (!_formKey.currentState!.validate()) return;
    final cart = context.read<CartProvider>();
    if (cart.items.isEmpty) return;

    setState(() => _processingPayment = true);
    final total = cart.totalPrice;

    try {
      switch (_paymentMethod) {
        case PaymentMethod.esewa:
          await _payWithEsewa(total);
          break;
        case PaymentMethod.cod:
          await Future.delayed(const Duration(seconds: 1));
          await _completeOrder(total, 'cod');
          break;
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _processingPayment = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 800;

          final orderSummary = Expanded(
            flex: 4,
            child: Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Summary',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.builder(
                        itemCount: cart.items.length,
                        itemBuilder: (context, index) {
                          final item =
                              cart.items.values.toList(growable: false)[index];
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.food.name),
                            subtitle: Text(
                              '${item.quantity} x Rs ${item.food.price.toStringAsFixed(2)}',
                            ),
                            trailing: Text(
                              'Rs ${item.totalPrice.toStringAsFixed(2)}',
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total'),
                        Text(
                          'Rs ${cart.totalPrice.toStringAsFixed(2)}',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );

          final addressForm = Expanded(
            flex: 5,
            child: Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Delivery Details',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _addressController,
                            decoration: const InputDecoration(
                              labelText: 'Delivery Address',
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                            maxLines: 2,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter your address';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _noteController,
                            decoration: const InputDecoration(
                              labelText: 'Note to restaurant (optional)',
                              prefixIcon: Icon(Icons.note_alt_outlined),
                            ),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 24),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Payment Method',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 8),
                          RadioListTile<PaymentMethod>(
                            title: const Text('eSewa'),
                            value: PaymentMethod.esewa,
                            groupValue: _paymentMethod,
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _paymentMethod = value);
                            },
                          ),
                          RadioListTile<PaymentMethod>(
                            title: const Text('Cash on Delivery'),
                            value: PaymentMethod.cod,
                            groupValue: _paymentMethod,
                            onChanged: (value) {
                              if (value == null) return;
                              setState(() => _paymentMethod = value);
                            },
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        onPressed:
                            _processingPayment || cart.items.isEmpty
                                ? null
                                : _onPayPressed,
                        child: _processingPayment
                            ? const CircularProgressIndicator()
                            : const Text('Pay Now'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );

          final content = isWide
              ? Row(
                  children: [
                    orderSummary,
                    addressForm,
                  ],
                )
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      orderSummary,
                      addressForm,
                    ],
                  ),
                );

          return Column(
            children: [
              Expanded(child: content),
              ContactFooter(),
            ],
          );
        },
      ),
    );
  }
}

