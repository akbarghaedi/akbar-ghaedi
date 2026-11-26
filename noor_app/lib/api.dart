import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'config.dart';
import 'models.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class ProductPage {
  final List<Product> items;
  final int totalPages;
  ProductPage(this.items, this.totalPages);
}

class Api {
  static final http.Client _client = http.Client();
  static List<Category>? _categoryCache;

  static Future<http.Response> _get(String path, [Map<String, String>? query]) async {
    final uri = Uri.parse('${AppConfig.storeApi}$path').replace(queryParameters: query);
    try {
      final res = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 25));
      if (res.statusCode != 200) {
        throw ApiException('خطای سرور (${res.statusCode}). کمی بعد دوباره امتحان کنید.');
      }
      return res;
    } on SocketException {
      throw ApiException('اتصال اینترنت برقرار نیست.');
    } on TimeoutException {
      throw ApiException('پاسخ سایت طول کشید. دوباره امتحان کنید.');
    } on http.ClientException {
      throw ApiException('اتصال به سایت برقرار نشد.');
    }
  }

  static List<dynamic> _decodeList(http.Response res) {
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    if (body is List) return body;
    throw ApiException('پاسخ نامعتبر از سایت.');
  }

  static Future<List<Category>> categories({bool refresh = false}) async {
    if (_categoryCache != null && !refresh) return _categoryCache!;
    final all = <Category>[];
    var page = 1;
    while (true) {
      final res = await _get('/products/categories', {'per_page': '100', 'page': '$page'});
      final list = _decodeList(res);
      all.addAll(list.map((e) => Category.fromJson(e as Map<String, dynamic>)));
      final pages = int.tryParse(res.headers['x-wp-totalpages'] ?? '1') ?? 1;
      if (page >= pages || list.isEmpty) break;
      page++;
    }
    all.removeWhere((c) => c.count == 0 || c.name == 'Uncategorized' || c.name == 'دسته‌بندی نشده');
    _categoryCache = all;
    return all;
  }

  static Future<ProductPage> products({
    int page = 1,
    int? category,
    String? search,
    int perPage = AppConfig.pageSize,
  }) async {
    final q = <String, String>{
      'per_page': '$perPage',
      'page': '$page',
      'orderby': 'date',
      'order': 'desc',
    };
    if (category != null) q['category'] = '$category';
    if (search != null && search.trim().isNotEmpty) q['search'] = search.trim();
    final res = await _get('/products', q);
    final list = _decodeList(res);
    final pages = int.tryParse(res.headers['x-wp-totalpages'] ?? '1') ?? 1;
    return ProductPage(
      list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList(),
      pages,
    );
  }

  static Future<Product> product(int id) async {
    final res = await _get('/products/$id');
    return Product.fromJson(jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
  }
}
