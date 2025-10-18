import 'package:fishru/models/product.dart';
import 'package:fishru/services/shopfiy_service.dart';

class ProductRepository {
  final ShopifyService _service;
  ProductRepository({ShopifyService? service}) : _service = service ?? ShopifyService();

  Future<List<Product>> fetchProducts() async {
    final raw = await _service.getProducts();
    return raw.map((node) => Product.fromGraphNode(node)).toList();
  }
}
