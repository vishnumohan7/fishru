import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fishru/providers/cart_provider.dart';
import 'package:fishru/screens/webview_screen.dart';
import 'package:fishru/services/shopfiy_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final ShopifyService _service = ShopifyService();
  Map<String, dynamic>? _paymentSettings;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPaymentSettings();
  }

  Future<void> _loadPaymentSettings() async {
    setState(() => _loading = true);
    try {
      final settings = await _service.getPaymentSettings();
      setState(() => _paymentSettings = settings);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _proceedToHostedCheckout() async {
    setState(() => _loading = true);
    try {
      final url = await context.read<CartProvider>().createCheckoutUrl();
      if (!mounted) return;
      
      // Navigate to WebViewScreen for in-app checkout
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => WebViewScreen(
            url: url,
            title: 'Checkout',
          ),
        ),
      );

      // Handle the result when returning from WebView
      if (result == true) {
        // Checkout was successful, you might want to clear the cart or show a success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Order placed successfully!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Checkout error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text('Error: $_error'),
                  ),
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return ListTile(
                        title: Text(item.product.title),
                        subtitle: Text('Qty: ${item.quantity}'),
                        trailing: Text('₹${item.total.toStringAsFixed(2)}'),
                      );
                    },
                  ),
                ),
                if (_paymentSettings != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Payment options: Cash on Delivery',
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    onPressed: cart.items.isEmpty ? null : _proceedToHostedCheckout,
                    child: const Text('Continue to Checkout'),
                  ),
                ),
              ],
            ),
    );
  }
}
