import 'package:flutter/foundation.dart';
import 'package:fishru/services/customer_service.dart';

class CustomerProvider extends ChangeNotifier {
  final CustomerService _service;
  CustomerProvider({CustomerService? service}) : _service = service ?? CustomerService();

  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _customer;

  bool get loading => _loading;
  String? get error => _error;
  Map<String, dynamic>? get customer => _customer;
  List<Map<String, dynamic>> get addresses {
    final edges = (_customer?['addresses']?['edges'] as List?) ?? const [];
    return edges
        .map<Map<String, dynamic>>((e) => (e as Map<String, dynamic>)['node'] as Map<String, dynamic>)
        .toList();
  }

  List<Map<String, dynamic>> get orders {
    final edges = (_customer?['orders']?['edges'] as List?) ?? const [];
    return edges
        .map<Map<String, dynamic>>((e) => (e as Map<String, dynamic>)['node'] as Map<String, dynamic>)
        .toList();
  }

  Future<void> load(String accessToken) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _customer = await _service.fetchCustomerData(accessToken);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> addAddress(String accessToken, Map<String, dynamic> data) async {
    await _service.createAddress(accessToken, data);
    await load(accessToken);
  }

  Future<void> updateAddress(String accessToken, String id, Map<String, dynamic> data) async {
    await _service.updateAddress(accessToken, id, data);
    await load(accessToken);
  }

  Future<void> deleteAddress(String accessToken, String id) async {
    await _service.deleteAddress(accessToken, id);
    await load(accessToken);
  }
}
