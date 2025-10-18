import 'package:flutter/foundation.dart';

class BillingAddress {
  String firstName;
  String lastName;
  String address1;
  String? address2;
  String city;
  String state;
  String country;
  String zip;
  String? phone;

  BillingAddress({
    required this.firstName,
    required this.lastName,
    required this.address1,
    this.address2,
    required this.city,
    required this.state,
    required this.country,
    required this.zip,
    this.phone,
  });
}

enum PaymentMethod { cod }

class CheckoutProvider extends ChangeNotifier {
  BillingAddress? _billingAddress;
  PaymentMethod _payment = PaymentMethod.cod;

  BillingAddress? get billingAddress => _billingAddress;
  PaymentMethod get payment => _payment;

  void setBillingAddress(BillingAddress address) {
    _billingAddress = address;
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    _payment = method;
    notifyListeners();
  }

  void reset() {
    _billingAddress = null;
    _payment = PaymentMethod.cod;
    notifyListeners();
  }
}
