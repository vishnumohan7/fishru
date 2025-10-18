import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fishru/providers/customer_provider.dart';
import 'package:fishru/providers/auth_provider.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final token = context.read<AuthProvider>().token;
      if (token != null && token.isNotEmpty) {
        await context.read<CustomerProvider>().load(token);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<CustomerProvider>();
    final orders = prov.orders;

    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: prov.loading
          ? const Center(child: CircularProgressIndicator())
          : prov.error != null
              ? Center(child: Text('Error: ${prov.error}'))
              : orders.isEmpty
                  ? const Center(child: Text('No orders yet'))
                  : ListView.separated(
                      itemCount: orders.length,
                      separatorBuilder: (_, __) => const Divider(height: 0),
                      itemBuilder: (context, index) {
                        final o = orders[index];
                        final total = o['totalPriceSet']?['shopMoney']?['amount']?.toString();
                        final currency = o['totalPriceSet']?['shopMoney']?['currencyCode']?.toString() ?? '';
                        final dtStr = o['processedAt']?.toString();
                        final dt = dtStr != null ? DateTime.tryParse(dtStr) : null;
                        final formattedDate = dt != null ? DateFormat.yMMMd().format(dt) : '';
                        return ListTile(
                          title: Text('Order #${o['orderNumber']}'),
                          subtitle: Text('Date: $formattedDate'),
                          trailing: Text('$currency $total'),
                          onTap: () {
                            // Could push details or open status URL
                            final statusUrl = o['statusUrl']?.toString();
                            if (statusUrl != null) {
                              // Prefer webview/external if desired in future
                            }
                          },
                        );
                      },
                    ),
    );
  }
}
