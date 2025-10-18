import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:fishru/models/product.dart';

class ShopifyService {
  final String storeDomain = "fishru.com";
  final String accessToken = "1ede899f8b2f224df8e386ccd3eb8f95";

  GraphQLClient getClient() {
    final httpLink = HttpLink(
      'https://$storeDomain/api/2024-07/graphql.json',
      defaultHeaders: {'X-Shopify-Storefront-Access-Token': accessToken},
    );

    return GraphQLClient(link: httpLink, cache: GraphQLCache());
  }

  Future<List<Map<String, dynamic>>> getProducts() async {
    const query = r'''
      query {
        products(first: 10) {
          edges {
            node {
              id
              title
              description
              images(first: 1) {
                edges {
                  node {
                    url
                  }
                }
              }
              variants(first: 10) {
                edges {
                  node {
                    id
                    title
                    selectedOptions { name value }
                    price {
                      amount
                    }
                  }
                }
              }
            }
          }
        }
      }
    ''';

    final client = getClient();
    final result = await client.query(QueryOptions(document: gql(query)));

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    // Ensure the edges list is typed and the mapper returns Map<String, dynamic>
    final List<dynamic> edges =
        (result.data?['products']?['edges'] as List?) ?? <dynamic>[];
    return edges
        .map<Map<String, dynamic>>((e) =>
            (e as Map<String, dynamic>)['node'] as Map<String, dynamic>)
        .toList();
  }

  Future<Map<String, dynamic>> getPaymentSettings() async {
    const query = r'''
      query ShopPaymentSettings {
        shop {
          paymentSettings {
            acceptedCardBrands
            countryCode
            currencyCode
            enabledPresentmentCurrencies
          }
        }
      }
    ''';
    final client = getClient();
    final result = await client.query(QueryOptions(document: gql(query)));
    if (result.hasException) {
      throw Exception(result.exception.toString());
    }
    return (result.data?['shop']?['paymentSettings'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  }

  Future<String> createCartAndGetCheckoutUrl({required List<Map<String, dynamic>> lines}) async {
    final client = getClient();

    // 1) Create cart
    const createCartMutation = r'''
      mutation CreateCart {
        cartCreate {
          cart { id checkoutUrl }
          userErrors { field message }
        }
      }
    ''';
    final createRes = await client.mutate(MutationOptions(document: gql(createCartMutation)));
    if (createRes.hasException) {
      throw Exception(createRes.exception.toString());
    }
    final cart = createRes.data?['cartCreate']?['cart'] as Map<String, dynamic>?;
    if (cart == null) {
      throw Exception('Failed to create cart');
    }
    final String cartId = cart['id'] as String;

    if (lines.isNotEmpty) {
      // 2) Add lines
      const addLinesMutation = r'''
        mutation AddLines($cartId: ID!, $lines: [CartLineInput!]!) {
          cartLinesAdd(cartId: $cartId, lines: $lines) {
            cart { id }
            userErrors { field message }
          }
        }
      ''';
      final addRes = await client.mutate(MutationOptions(
        document: gql(addLinesMutation),
        variables: {'cartId': cartId, 'lines': lines},
      ));
      if (addRes.hasException) {
        throw Exception(addRes.exception.toString());
      }
    }

    return cart['checkoutUrl'] as String;
  }

  Future<List<Product>> getProductsByCollectionHandle(String handle) async {
    const query = r'''
      query ProductsByCollection($handle: String!) {
        collectionByHandle(handle: $handle) {
          products(first: 10) {
            edges {
              node {
                id
                title
                description
                images(first: 1) { edges { node { url } } }
                variants(first: 10) { edges { node { id title selectedOptions { name value } price { amount } } } }
              }
            }
          }
        }
      }
    ''';
    final client = getClient();
    final result = await client.query(QueryOptions(
      document: gql(query),
      variables: {'handle': handle},
    ));
    if (result.hasException) {
      throw Exception(result.exception.toString());
    }
    final List<dynamic> edges = (result.data?['collectionByHandle']?['products']?['edges'] as List?) ?? <dynamic>[];
    final nodes = edges
        .map<Map<String, dynamic>>((e) => (e as Map<String, dynamic>)['node'] as Map<String, dynamic>)
        .toList();
    return nodes.map((n) => Product.fromGraphNode(n)).toList();
  }
}
