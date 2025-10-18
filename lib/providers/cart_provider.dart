import 'package:flutter/foundation.dart';
import 'package:fishru/models/product.dart';
import 'package:fishru/services/shopfiy_service.dart';

class CartItem {
  final Product product;
  final ProductVariant variant;
  int quantity;
  CartItem({required this.product, required this.variant, this.quantity = 1});
  double get total => (variant.price) * quantity;
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};
  final ShopifyService _service = ShopifyService();

  List<CartItem> get items => _items.values.toList();
  double get total => _items.values.fold(0, (p, e) => p + e.total);
  int get count => _items.values.fold(0, (p, e) => p + e.quantity);

  void add(Product product, {ProductVariant? variant}) {
    final chosen = variant ?? product.variant;
    if (chosen == null) return; // nothing to add without a variant
    final id = '${product.id}:${chosen.id}';
    if (_items.containsKey(id)) {
      _items[id]!.quantity += 1;
    } else {
      _items[id] = CartItem(product: product, variant: chosen);
    }
    notifyListeners();
  }

  void remove(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  Future<String> createCheckoutUrl() async {
    // Build Shopify CartLineInput list: [{ merchandiseId, quantity }]
    final lines = items
        .where((e) => (e.variant.id).isNotEmpty)
        .map((e) => {
              'merchandiseId': e.variant.id,
              'quantity': e.quantity,
            })
        .toList();
    return _service.createCartAndGetCheckoutUrl(lines: lines);
  }
}
