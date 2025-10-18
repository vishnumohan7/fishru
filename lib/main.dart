import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fishru/providers/product_provider.dart';
import 'package:fishru/providers/cart_provider.dart';
import 'package:fishru/providers/auth_provider.dart';
import 'package:fishru/providers/home_provider.dart';
import 'package:fishru/providers/customer_provider.dart';
import 'package:fishru/providers/checkout_provider.dart';
import 'package:fishru/screens/home_screen.dart';
import 'package:fishru/screens/login_screen.dart';
import 'package:fishru/screens/signup_screen.dart';
import 'package:fishru/screens/forgot_password_screen.dart';
import 'package:fishru/screens/cart_screen.dart';
import 'package:fishru/screens/checkout_screen.dart';
import 'package:fishru/screens/product_list_screen.dart';
import 'package:fishru/screens/profile_screen.dart';
import 'package:fishru/screens/shell_bottom_nav.dart';
import 'package:fishru/screens/addresses_screen.dart';
import 'package:fishru/screens/orders_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()..load()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(create: (_) => CheckoutProvider()),
      ],
      child: MaterialApp(
        title: 'Shopify Flutter App',
        theme: ThemeData(primarySwatch: Colors.blue),
        initialRoute: '/',
        routes: {
          '/': (context) => const _RootDecider(),
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/forgot': (context) => const ForgotPasswordScreen(),
          '/home': (context) => const BottomNavShell(),
          '/cart': (context) => const CartScreen(),
          '/checkout': (context) => const CheckoutScreen(),
          '/products': (context) => const ProductListScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/addresses': (context) => const AddressesScreen(),
          '/orders': (context) => const OrdersScreen(),
        },
      ),
    );
  }
}

class _RootDecider extends StatelessWidget {
  const _RootDecider();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.token == null) {
      // waiting for load() to complete briefly
      return const LoginScreen();
    }
    return auth.isLoggedIn ? const BottomNavShell() : const LoginScreen();
  }
}

