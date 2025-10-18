import 'package:flutter/foundation.dart';
import 'package:fishru/models/product.dart';
import 'package:fishru/services/shopfiy_service.dart';

class HomeProvider extends ChangeNotifier {
  final ShopifyService _service;
  HomeProvider({ShopifyService? service}) : _service = service ?? ShopifyService();

  bool _loading = false;
  String? _error;
  List<Product> featured = const [];
  List<Product> bestsellers = const [];
  List<Product> offers = const [];

  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadCollections({
    String featuredHandle = 'featured',
    String bestsellersHandle = 'bestsellers',
    String offersHandle = 'offers',
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final f = await _service.getProductsByCollectionHandle(featuredHandle);
      final b = await _service.getProductsByCollectionHandle(bestsellersHandle);
      final o = await _service.getProductsByCollectionHandle(offersHandle);
      featured = f;
      bestsellers = b;
      offers = o;

      // Fallback: if collections are missing or empty, populate from all products
      if (featured.isEmpty && bestsellers.isEmpty && offers.isEmpty) {
        final raw = await _service.getProducts();
        final all = raw.map((n) => Product.fromGraphNode(n)).toList();
        featured = all;
        bestsellers = List<Product>.from(all.reversed);
        offers = all;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
