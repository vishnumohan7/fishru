import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:fishru/services/shopfiy_service.dart';

class AuthService {
  final ShopifyService _shopifyService;
  AuthService({ShopifyService? service}) : _shopifyService = service ?? ShopifyService();

  GraphQLClient get _client => _shopifyService.getClient();

  Future<String> signup({required String email, required String password, String? firstName, String? lastName}) async {
    const mutation = r'''
      mutation customerCreate($input: CustomerCreateInput!) {
        customerCreate(input: $input) {
          customer { id }
          userErrors { field message }
        }
      }
    ''';
    final res = await _client.mutate(MutationOptions(
      document: gql(mutation),
      variables: {
        'input': {
          'email': email,
          'password': password,
          if (firstName != null) 'firstName': firstName,
          if (lastName != null) 'lastName': lastName,
          'acceptsMarketing': true,
        }
      },
    ));
    if (res.hasException) throw Exception(res.exception.toString());
    final errors = (res.data?['customerCreate']?['userErrors'] as List?) ?? [];
    if (errors.isNotEmpty) throw Exception(errors.first['message']);
    // After creating, log in to get token
    return login(email: email, password: password);
  }

  Future<String> login({required String email, required String password}) async {
    const mutation = r'''
      mutation customerAccessTokenCreate($input: CustomerAccessTokenCreateInput!) {
        customerAccessTokenCreate(input: $input) {
          customerAccessToken { accessToken expiresAt }
          userErrors { field message }
        }
      }
    ''';
    final res = await _client.mutate(MutationOptions(
      document: gql(mutation),
      variables: {
        'input': {
          'email': email,
          'password': password,
        }
      },
    ));
    if (res.hasException) throw Exception(res.exception.toString());
    final errors = (res.data?['customerAccessTokenCreate']?['userErrors'] as List?) ?? [];
    if (errors.isNotEmpty) throw Exception(errors.first['message']);
    final token = res.data?['customerAccessTokenCreate']?['customerAccessToken']?['accessToken'] as String?;
    if (token == null) throw Exception('Login failed');
    return token;
  }

  Future<void> forgotPassword(String email) async {
    const mutation = r'''
      mutation customerRecover($email: String!) {
        customerRecover(email: $email) {
          userErrors { field message }
        }
      }
    ''';
    final res = await _client.mutate(MutationOptions(
      document: gql(mutation),
      variables: {'email': email},
    ));
    if (res.hasException) throw Exception(res.exception.toString());
    final errors = (res.data?['customerRecover']?['userErrors'] as List?) ?? [];
    if (errors.isNotEmpty) throw Exception(errors.first['message']);
  }
}
