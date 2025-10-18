import 'package:flutter/foundation.dart';

class ProductImage {
  final String src;
  const ProductImage({required this.src});

  factory ProductImage.fromMap(Map<String, dynamic>? map) {
    // Shopify Image currently uses 'url'; older fields may use 'src'
    final src = (map?['src'] as String?) ?? (map?['url'] as String?);
    return ProductImage(src: src ?? '');
  }
}

class ProductVariant {
  final String id;
  final double price;
  final String? title;
  final Map<String, String> selectedOptions;
  const ProductVariant({required this.id, required this.price, this.title, this.selectedOptions = const {}});

  factory ProductVariant.fromMap(Map<String, dynamic>? map) {
    final priceStr = (map?['price'] as Map<String, dynamic>?)?['amount']?.toString();
    final price = double.tryParse(priceStr ?? '') ?? 0.0;
    final title = map?['title']?.toString();
    final soList = (map?['selectedOptions'] as List?) ?? const [];
    final so = <String, String>{};
    for (final item in soList) {
      if (item is Map<String, dynamic>) {
        final name = item['name']?.toString();
        final value = item['value']?.toString();
        if (name != null && value != null) so[name] = value;
      }
    }
    return ProductVariant(id: (map?['id']?.toString() ?? ''), price: price, title: title, selectedOptions: so);
  }
}

class Product {
  final String id;
  final String title;
  final String description;
  final ProductImage? image;
  final ProductVariant? variant; // first variant for quick access
  final List<ProductVariant> variants;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    this.image,
    this.variant,
    this.variants = const [],
  });

  factory Product.fromGraphNode(Map<String, dynamic> node) {
    // images.edges[0].node.src
    final imagesEdges = (node['images']?['edges'] as List?) ?? const [];
    final firstImageNode = imagesEdges.isNotEmpty
        ? (imagesEdges.first as Map<String, dynamic>)['node'] as Map<String, dynamic>?
        : null;

    // variants.edges
    final variantEdges = (node['variants']?['edges'] as List?) ?? const [];
    final variantNodes = variantEdges
        .map<Map<String, dynamic>>((e) => (e as Map<String, dynamic>)['node'] as Map<String, dynamic>)
        .toList();
    final firstVariantNode = variantNodes.isNotEmpty ? variantNodes.first : null;

    return Product(
      id: node['id']?.toString() ?? '',
      title: node['title']?.toString() ?? '',
      description: node['description']?.toString() ?? '',
      image: firstImageNode != null ? ProductImage.fromMap(firstImageNode) : null,
      variant: firstVariantNode != null ? ProductVariant.fromMap(firstVariantNode) : null,
      variants: variantNodes.map((n) => ProductVariant.fromMap(n)).toList(),
    );
  }
}
