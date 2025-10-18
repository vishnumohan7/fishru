import 'package:flutter/foundation.dart';
import 'package:fishru/models/product.dart';
import 'package:fishru/repositories/product_repository.dart';

class ProductProvider extends ChangeNotifier {
  final ProductRepository _repo;
  ProductProvider({ProductRepository? repository}) : _repo = repository ?? ProductRepository();

  bool _loading = false;
  String? _error;
  List<Product> _products = const [];

  bool get loading => _loading;
  String? get error => _error;
  List<Product> get products => _products;

  Future<void> loadProducts() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _products = await _repo.fetchProducts();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
