import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fishru/providers/customer_provider.dart';
import 'package:fishru/providers/auth_provider.dart';

class AddressesScreen extends StatefulWidget {
  const AddressesScreen({super.key});

  @override
  State<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends State<AddressesScreen> {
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
    final customerProv = context.watch<CustomerProvider>();
    final loading = customerProv.loading;
    final error = customerProv.error;
    final addresses = customerProv.addresses;

    return Scaffold(
      appBar: AppBar(title: const Text('Addresses')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text('Error: $error'))
              : ListView.separated(
                  itemCount: addresses.length,
                  separatorBuilder: (_, __) => const Divider(height: 0),
                  itemBuilder: (context, index) {
                    final a = addresses[index];
                    final subtitle = [
                      a['address1'],
                      a['address2'],
                      a['city'],
                      a['province'],
                      a['country'],
                      a['zip'],
                    ].whereType<String>().where((s) => s.isNotEmpty).join(', ');
                    return ListTile(
                      title: Text('${a['firstName'] ?? ''} ${a['lastName'] ?? ''}'.trim()),
                      subtitle: Text(subtitle),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _showAddressDialog(context, initial: a),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () async {
                              final token = context.read<AuthProvider>().token;
                              if (token != null) {
                                await context.read<CustomerProvider>().deleteAddress(token, a['id'] as String);
                              }
                            },
                          )
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddressDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showAddressDialog(BuildContext context, {Map<String, dynamic>? initial}) async {
    final formKey = GlobalKey<FormState>();
    final firstName = TextEditingController(text: initial?['firstName'] ?? '');
    final lastName = TextEditingController(text: initial?['lastName'] ?? '');
    final address1 = TextEditingController(text: initial?['address1'] ?? '');
    final address2 = TextEditingController(text: initial?['address2'] ?? '');
    final city = TextEditingController(text: initial?['city'] ?? '');
    final province = TextEditingController(text: initial?['province'] ?? '');
    final country = TextEditingController(text: initial?['country'] ?? '');
    final zip = TextEditingController(text: initial?['zip'] ?? '');
    final phone = TextEditingController(text: initial?['phone'] ?? '');

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(initial == null ? 'Add address' : 'Edit address'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  Expanded(child: TextFormField(controller: firstName, decoration: const InputDecoration(labelText: 'First name'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextFormField(controller: lastName, decoration: const InputDecoration(labelText: 'Last name'))),
                ]),
                TextFormField(controller: address1, decoration: const InputDecoration(labelText: 'Address 1'), validator: (v) => (v!=null && v.isNotEmpty) ? null : 'Required'),
                TextFormField(controller: address2, decoration: const InputDecoration(labelText: 'Address 2')),
                TextFormField(controller: city, decoration: const InputDecoration(labelText: 'City')),
                TextFormField(controller: province, decoration: const InputDecoration(labelText: 'State/Province')),
                TextFormField(controller: country, decoration: const InputDecoration(labelText: 'Country')),
                TextFormField(controller: zip, decoration: const InputDecoration(labelText: 'ZIP/Postal code')),
                TextFormField(controller: phone, decoration: const InputDecoration(labelText: 'Phone')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final token = context.read<AuthProvider>().token;
              if (token == null) return;
              final data = {
                'firstName': firstName.text.trim(),
                'lastName': lastName.text.trim(),
                'address1': address1.text.trim(),
                if (address2.text.trim().isNotEmpty) 'address2': address2.text.trim(),
                'city': city.text.trim(),
                'province': province.text.trim(),
                'country': country.text.trim(),
                'zip': zip.text.trim(),
                if (phone.text.trim().isNotEmpty) 'phone': phone.text.trim(),
              };
              try {
                if (initial == null) {
                  await context.read<CustomerProvider>().addAddress(token, data);
                } else {
                  await context.read<CustomerProvider>().updateAddress(token, initial['id'] as String, data);
                }
                if (context.mounted) Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
              }
            },
            child: Text(initial == null ? 'Add' : 'Save'),
          )
        ],
      ),
    );
  }
}
