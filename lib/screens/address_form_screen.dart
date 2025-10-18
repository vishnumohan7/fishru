import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fishru/providers/checkout_provider.dart';

class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _address1 = TextEditingController();
  final _address2 = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _country = TextEditingController(text: 'India');
  final _zip = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _address1.dispose();
    _address2.dispose();
    _city.dispose();
    _state.dispose();
    _country.dispose();
    _zip.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final address = BillingAddress(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      address1: _address1.text.trim(),
      address2: _address2.text.trim().isEmpty ? null : _address2.text.trim(),
      city: _city.text.trim(),
      state: _state.text.trim(),
      country: _country.text.trim(),
      zip: _zip.text.trim(),
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
    );
    context.read<CheckoutProvider>().setBillingAddress(address);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Billing Address')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Row(children: [
                Expanded(child: TextFormField(controller: _firstName, decoration: const InputDecoration(labelText: 'First name'), validator: _req)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _lastName, decoration: const InputDecoration(labelText: 'Last name'), validator: _req)),
              ]),
              TextFormField(controller: _address1, decoration: const InputDecoration(labelText: 'Address line 1'), validator: _req),
              TextFormField(controller: _address2, decoration: const InputDecoration(labelText: 'Address line 2')),
              Row(children: [
                Expanded(child: TextFormField(controller: _city, decoration: const InputDecoration(labelText: 'City'), validator: _req)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _state, decoration: const InputDecoration(labelText: 'State'), validator: _req)),
              ]),
              Row(children: [
                Expanded(child: TextFormField(controller: _country, decoration: const InputDecoration(labelText: 'Country'), validator: _req)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _zip, decoration: const InputDecoration(labelText: 'ZIP/Postal code'), validator: _req)),
              ]),
              TextFormField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone')),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _save, child: const Text('Save address')),
            ],
          ),
        ),
      ),
    );
  }

  String? _req(String? v) => (v != null && v.trim().isNotEmpty) ? null : 'Required';
}
