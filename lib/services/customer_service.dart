import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:fishru/services/shopfiy_service.dart';

class CustomerService {
  final ShopifyService _shopifyService;
  CustomerService({ShopifyService? service}) : _shopifyService = service ?? ShopifyService();

  GraphQLClient get _client => _shopifyService.getClient();

  Future<Map<String, dynamic>> fetchCustomerData(String accessToken) async {
    const query = r'''
      query getCustomer($accessToken: String!) {
        customer(customerAccessToken: $accessToken) {
          id
          firstName
          lastName
          email
          addresses(first: 20) {
            edges { node { id firstName lastName address1 address2 city province country zip phone } }
          }
          orders(first: 20, sortKey: PROCESSED_AT, reverse: true) {
            edges {
              node {
                id
                orderNumber
                processedAt
                statusUrl
                totalPriceSet { shopMoney { amount currencyCode } }
              }
            }
          }
        }
      }
    ''';
    final res = await _client.query(QueryOptions(document: gql(query), variables: {'accessToken': accessToken}));
    if (res.hasException) throw Exception(res.exception.toString());
    final customer = res.data?['customer'] as Map<String, dynamic>?;
    if (customer == null) throw Exception('Customer not found.');
    return customer;
  }

  Future<Map<String, dynamic>> createAddress(String accessToken, Map<String, dynamic> address) async {
    const mutation = r'''
      mutation addAddress($accessToken: String!, $address: MailingAddressInput!) {
        customerAddressCreate(customerAccessToken: $accessToken, address: $address) {
          customerAddress { id }
          userErrors { message field }
        }
      }
    ''';
    final res = await _client.mutate(MutationOptions(document: gql(mutation), variables: {
      'accessToken': accessToken,
      'address': address,
    }));
    if (res.hasException) throw Exception(res.exception.toString());
    final errors = (res.data?['customerAddressCreate']?['userErrors'] as List?) ?? [];
    if (errors.isNotEmpty) throw Exception(errors.first['message']);
    return (res.data?['customerAddressCreate']?['customerAddress'] as Map<String, dynamic>) ?? <String, dynamic>{};
  }

  Future<void> updateAddress(String accessToken, String id, Map<String, dynamic> address) async {
    const mutation = r'''
      mutation updateAddress($accessToken: String!, $id: ID!, $address: MailingAddressInput!) {
        customerAddressUpdate(customerAccessToken: $accessToken, id: $id, address: $address) {
          customerAddress { id }
          userErrors { message field }
        }
      }
    ''';
    final res = await _client.mutate(MutationOptions(document: gql(mutation), variables: {
      'accessToken': accessToken,
      'id': id,
      'address': address,
    }));
    if (res.hasException) throw Exception(res.exception.toString());
    final errors = (res.data?['customerAddressUpdate']?['userErrors'] as List?) ?? [];
    if (errors.isNotEmpty) throw Exception(errors.first['message']);
  }

  Future<void> deleteAddress(String accessToken, String id) async {
    const mutation = r'''
      mutation deleteAddress($accessToken: String!, $id: ID!) {
        customerAddressDelete(customerAccessToken: $accessToken, id: $id) {
          deletedCustomerAddressId
          userErrors { message field }
        }
      }
    ''';
    final res = await _client.mutate(MutationOptions(document: gql(mutation), variables: {
      'accessToken': accessToken,
      'id': id,
    }));
    if (res.hasException) throw Exception(res.exception.toString());
    final errors = (res.data?['customerAddressDelete']?['userErrors'] as List?) ?? [];
    if (errors.isNotEmpty) throw Exception(errors.first['message']);
  }
}
