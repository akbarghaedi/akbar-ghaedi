import 'package:flutter/foundation.dart';

import 'api.dart';
import 'models.dart';

/// بارگذاری صفحه‌به‌صفحه محصولات (اسکرول بی‌نهایت)
class PagedProducts extends ChangeNotifier {
  final int? category;
  final String? search;
  PagedProducts({this.category, this.search});

  final List<Product> items = [];
  int _page = 0;
  int _totalPages = 1;
  bool loading = false;
  String? error;

  bool get hasMore => _page < _totalPages;
  bool get isEmpty => items.isEmpty && !loading && error == null && _page > 0;

  Future<void> refresh() async {
    items.clear();
    _page = 0;
    _totalPages = 1;
    error = null;
    notifyListeners();
    await loadMore();
  }

  Future<void> loadMore() async {
    if (loading || !hasMore) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final res = await Api.products(page: _page + 1, category: category, search: search);
      _page++;
      _totalPages = res.totalPages;
      final ids = items.map((e) => e.id).toSet();
      items.addAll(res.items.where((p) => !ids.contains(p.id)));
      if (res.items.isEmpty) _totalPages = _page;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
