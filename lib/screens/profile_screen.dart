import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fishru/providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(auth.isLoggedIn ? 'Customer' : 'Guest'),
            subtitle: Text(auth.isLoggedIn ? 'Logged in' : 'Not logged in'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: const Text('Addresses'),
            subtitle: const Text('Add or manage shipping addresses'),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const _PlaceholderScreen(title: 'Addresses')));
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Orders'),
            subtitle: const Text('View your order history'),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const _PlaceholderScreen(title: 'Orders')));
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text('$title screen coming soon'),
      ),
    );
  }
}
