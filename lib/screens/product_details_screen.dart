import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fishru/models/product.dart';
import 'package:fishru/providers/cart_provider.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Product product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.image?.src;
    return _ProductDetailsStateful(product: product, imageUrl: imageUrl);
  }
}

class _ProductDetailsStateful extends StatefulWidget {
  final Product product;
  final String? imageUrl;
  const _ProductDetailsStateful({required this.product, required this.imageUrl});

  @override
  State<_ProductDetailsStateful> createState() => _ProductDetailsStatefulState();
}

class _ProductDetailsStatefulState extends State<_ProductDetailsStateful> {
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    final variants = widget.product.variants;
    final initial = widget.product.variant;
    if (initial != null && variants.isNotEmpty) {
      // prefer selecting the id from the list if it exists
      final found = variants.firstWhere(
        (v) => v.id == initial.id,
        orElse: () => variants.first,
      );
      _selectedId = found.id;
    } else if (variants.isNotEmpty) {
      _selectedId = variants.first.id;
    } else {
      _selectedId = initial?.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final imageUrl = widget.imageUrl;
    final variants = product.variants;
    final selected = (variants.isNotEmpty)
        ? variants.firstWhere(
            (v) => v.id == _selectedId,
            orElse: () => variants.first,
          )
        : product.variant;
    final price = selected?.price ?? 0.0;
    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl != null && imageUrl.isNotEmpty)
              Center(
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  width: 240,
                  height: 240,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(product.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            // Variant dropdown (e.g., 500g, 1kg)
            if (product.variants.isNotEmpty)
              Row(
                children: [
                  const Text('Variant:'),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButton<String>(
                      value: _selectedId,
                      isExpanded: true,
                      items: product.variants.map((v) {
                        final label = v.title ?? v.selectedOptions.values.join(' ');
                        return DropdownMenuItem<String>(value: v.id, child: Text(label.isEmpty ? 'Default' : label));
                      }).toList(),
                      onChanged: (v) => setState(() => _selectedId = v),
                    ),
                  )
                ],
              ),
            const SizedBox(height: 8),
            Text('₹$price', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text(product.description),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Add to Cart'),
                onPressed: selected == null
                    ? null
                    : () {
                        context.read<CartProvider>().add(product, variant: selected);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Added to cart')),
                        );
                      },
              ),
            )
          ],
        ),
      ),
    );
  }
}
