import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fishru/providers/cart_provider.dart';
import 'package:fishru/providers/checkout_provider.dart';
import 'package:fishru/services/order_service.dart';

class OrderReviewScreen extends StatelessWidget {
  const OrderReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final checkout = context.watch<CheckoutProvider>();
    final address = checkout.billingAddress;
    final orderService = OrderService();

    return Scaffold(
      appBar: AppBar(title: const Text('Review Order')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (address != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Billing Address', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('${address.firstName} ${address.lastName}'),
                  Text(address.address1),
                  if (address.address2 != null) Text(address.address2!),
                  Text('${address.city}, ${address.state}, ${address.country} - ${address.zip}'),
                  if (address.phone != null) Text('Phone: ${address.phone}'),
                ],
              ),
            ),
          const Divider(height: 0),
          Expanded(
            child: ListView.builder(
              itemCount: cart.items.length,
              itemBuilder: (context, index) {
                final item = cart.items[index];
                final variantLabel = item.variant.title ?? item.variant.selectedOptions.values.join(' ');
                return ListTile(
                  title: Text(item.product.title),
                  subtitle: Text(variantLabel.isEmpty ? 'Default' : variantLabel),
                  trailing: Text('₹${item.total.toStringAsFixed(2)}'),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Total: ₹${cart.total.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: (address == null || cart.items.isEmpty)
                      ? null
                      : () async {
                          try {
                            await orderService.createCodOrder(address: address, items: cart.items);
                            if (context.mounted) {
                              cart.clear();
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed with COD')));
                              Navigator.of(context).popUntil((route) => route.isFirst);
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order failed: $e')));
                            }
                          }
                        },
                  child: const Text('Confirm COD Order'),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
