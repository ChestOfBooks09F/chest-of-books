import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'models.dart';

class StoreApi {
  StoreApi({String? baseUrl})
      : baseUrl = (baseUrl ?? _defaultBaseUrl()).replaceFirst(RegExp(r'/$'), '');
  final String baseUrl;

  // Android emulators reach the host machine through 10.0.2.2; every other
  // platform (Windows, macOS, Linux, iOS simulator, web) uses localhost.
  // Override at build time with --dart-define=API_BASE_URL=https://api.example.com/api
  static String _defaultBaseUrl() {
    const env = String.fromEnvironment('API_BASE_URL');
    if (env.isNotEmpty) return env;
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:4000/api'
        : 'http://127.0.0.1:4000/api';
  }
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'chestofbooks_session_token';
  String? _token;
  String? get token => _token;

  Future<void> initialize() async {
    _token = await _storage.read(key: _tokenKey);
  }

  Future<void> saveToken(String? value) async {
    final token =
        (value == null || value.isEmpty || value == 'null') ? null : value;
    _token = token;
    if (token == null) {
      await _storage.delete(key: _tokenKey);
    } else {
      await _storage.write(key: _tokenKey, value: token);
    }
  }

  Future<Map<String, dynamic>> request(String path,
      {String method = 'GET',
      Map<String, dynamic>? body,
      bool auth = false,
      String? idempotencyKey}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (auth && _token != null) headers['Authorization'] = 'Bearer $_token';
    if (idempotencyKey != null && idempotencyKey.isNotEmpty)
      headers['Idempotency-Key'] = idempotencyKey;
    http.Response response;
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      response = await http.Response.fromStream(
          await request.send().timeout(const Duration(seconds: 15)));
    } catch (_) {
      throw const ApiException(
          'Could not reach the ChestOfBooks server. Check your connection and API address.');
    }
    Map<String, dynamic> decoded;
    try {
      decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : (jsonDecode(response.body) as Map).cast<String, dynamic>();
    } catch (_) {
      throw const ApiException('The server returned an unreadable response.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300)
      throw ApiException(
          '${decoded['message'] ?? 'Request failed (${response.statusCode}).'}');
    return decoded;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final result = await request('/auth/login',
        method: 'POST', body: {'email': email, 'password': password});
    await saveToken(result['token'] as String?);
    return result;
  }

  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final result = await request('/auth/register',
        method: 'POST',
        body: {'name': name, 'email': email, 'password': password});
    await saveToken(result['token'] as String?);
    return result;
  }

  Future<void> logout() async {
    try {
      await request('/auth/logout', method: 'POST', auth: true);
    } finally {
      await saveToken(null);
    }
  }

  Future<Map<String, dynamic>> me() => request('/auth/me', auth: true);
  Future<Map<String, dynamic>> profileUpdate(Map<String, dynamic> body) =>
      request('/users/profile', method: 'PATCH', body: body, auth: true);
  Future<List<Book>> books(
      {String query = '',
      String category = '',
      String author = '',
      String sort = 'popular'}) async {
    final params = <String, String>{'sort': sort, 'limit': '100'};
    if (query.isNotEmpty) params['q'] = query;
    if (category.isNotEmpty) params['category'] = category;
    if (author.isNotEmpty) params['author'] = author;
    final data = await request('/books?${Uri(queryParameters: params).query}');
    return (data['books'] as List)
        .map((item) => Book.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<List<String>> categories() async {
    final data = await request('/categories');
    return (data['categories'] as List)
        .map((item) => '${(item as Map)['name']}')
        .toList();
  }

  Future<List<String>> authors() async {
    final data = await request('/authors');
    return (data['authors'] as List).map((item) => '$item').toList();
  }

  Future<Map<String, dynamic>> book(String id) => request('/books/$id');
  Future<List<Review>> reviews(String id, String? userId) async {
    final data = await request('/books/$id/reviews');
    return (data['reviews'] as List)
        .map((item) =>
            Review.fromJson((item as Map).cast<String, dynamic>(), userId))
        .toList();
  }

  Future<void> addReview(String id, int rating, String body) async {
    await request('/books/$id/reviews',
        method: 'POST', auth: true, body: {'rating': rating, 'body': body});
  }

  Future<void> likeReview(String id) async {
    await request('/reviews/$id/like', method: 'POST', auth: true);
  }

  Future<Map<String, dynamic>> cart() => request('/cart', auth: true);
  Future<Map<String, dynamic>> addCart(String bookId, [int quantity = 1]) =>
      request('/cart/items',
          method: 'POST',
          auth: true,
          body: {'bookId': bookId, 'quantity': quantity});
  Future<Map<String, dynamic>> changeCart(String itemId, int quantity) =>
      request('/cart/items/$itemId',
          method: 'PATCH', auth: true, body: {'quantity': quantity});
  Future<Map<String, dynamic>> removeCart(String itemId) =>
      request('/cart/items/$itemId', method: 'DELETE', auth: true);
  Future<List<Book>> wishlist() async {
    final data = await request('/wishlist', auth: true);
    return (data['books'] as List)
        .map((item) => Book.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<void> wish(String id) async {
    await request('/wishlist/$id', method: 'POST', auth: true);
  }

  Future<void> unwish(String id) async {
    await request('/wishlist/$id', method: 'DELETE', auth: true);
  }

  Future<List<Address>> addresses() async {
    final data = await request('/users/addresses', auth: true);
    return (data['addresses'] as List)
        .map((item) => Address.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<List<Address>> addAddress(Address address) async {
    final data = await request('/users/addresses',
        method: 'POST', auth: true, body: address.toJson());
    return (data['addresses'] as List)
        .map((item) => Address.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<List<Address>> updateAddress(Address address) async {
    final data = await request('/users/addresses/${address.id}',
        method: 'PATCH', auth: true, body: address.toJson());
    return (data['addresses'] as List)
        .map((item) => Address.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<List<Address>> deleteAddress(String id) async {
    final data =
        await request('/users/addresses/$id', method: 'DELETE', auth: true);
    return (data['addresses'] as List)
        .map((item) => Address.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<List<StoreOrder>> orders() async {
    final data = await request('/orders/my', auth: true);
    return (data['orders'] as List)
        .map((item) =>
            StoreOrder.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<StoreOrder> checkout(String addressId,
      {String? idempotencyKey}) async {
    final data = await request('/orders',
        method: 'POST',
        auth: true,
        idempotencyKey: idempotencyKey,
        body: {'addressId': addressId, 'paymentMethod': 'Cash on Delivery'});
    return StoreOrder.fromJson((data['order'] as Map).cast<String, dynamic>());
  }
}

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
