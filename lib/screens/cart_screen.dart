import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fishru/providers/cart_provider.dart';
import 'package:fishru/screens/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cart.items.length,
              itemBuilder: (context, index) {
                final item = cart.items[index];
                return ListTile(
                  title: Text(item.product.title),
                  subtitle: Text('Qty: ${item.quantity}  •  ₹${item.total.toStringAsFixed(2)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => cart.remove(item.product.id),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total: ₹${cart.total.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium),
                ElevatedButton(
                  onPressed: cart.items.isEmpty
                      ? null
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                          ),
                  child: const Text('Checkout'),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
