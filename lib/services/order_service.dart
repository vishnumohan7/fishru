import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fishru/config.dart';
import 'package:fishru/providers/checkout_provider.dart';
import 'package:fishru/providers/cart_provider.dart';

class OrderService {
  final http.Client _client;
  OrderService({http.Client? client}) : _client = client ?? http.Client();

  Future<void> createCodOrder({
    required BillingAddress address,
    required List<CartItem> items,
  }) async {
    final url = Uri.parse('$backendBaseUrl$createCodOrderPath');

    final payload = {
      'paymentMethod': 'COD',
      'billingAddress': {
        'firstName': address.firstName,
        'lastName': address.lastName,
        'address1': address.address1,
        if (address.address2 != null) 'address2': address.address2,
        'city': address.city,
        'state': address.state,
        'country': address.country,
        'zip': address.zip,
        if (address.phone != null) 'phone': address.phone,
      },
      'lineItems': items
          .map((e) => {
                'variantId': e.variant.id,
                'title': e.product.title,
                'quantity': e.quantity,
              })
          .toList(),
    };

    final resp = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('Order create failed: ${resp.statusCode} ${resp.body}');
    }
  }
}
