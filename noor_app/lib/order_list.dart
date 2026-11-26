import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'config.dart';
import 'models.dart';

/// لیست سفارش: محصولات انتخاب‌شده که یکجا در واتساپ برای فروشگاه ارسال می‌شوند.
class OrderList extends ChangeNotifier {
  OrderList._();
  static final OrderList instance = OrderList._();
  static const _key = 'order_list_v1';

  final List<OrderItem> items = [];

  int get count => items.length;
  bool contains(int id) => items.any((e) => e.id == id);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List;
      items
        ..clear()
        ..addAll(list.map((e) => OrderItem.fromJson(e as Map<String, dynamic>)));
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  void add(Product p) {
    final existing = items.where((e) => e.id == p.id);
    if (existing.isNotEmpty) {
      existing.first.qty++;
    } else {
      items.add(OrderItem.fromProduct(p));
    }
    notifyListeners();
    _save();
  }

  void setQty(int id, int qty) {
    final i = items.indexWhere((e) => e.id == id);
    if (i < 0) return;
    if (qty <= 0) {
      items.removeAt(i);
    } else {
      items[i].qty = qty;
    }
    notifyListeners();
    _save();
  }

  void clear() {
    items.clear();
    notifyListeners();
    _save();
  }

  String buildMessage() {
    final b = StringBuffer('سلام، از اپ ${AppConfig.appName} این محصولات را می‌خواهم:\n\n');
    for (var i = 0; i < items.length; i++) {
      final it = items[i];
      b.write('${i + 1}. ${it.name}');
      if (it.code.isNotEmpty) b.write(' — کد ${it.code}');
      b.write(' — تعداد: ${it.qty}\n');
    }
    b.write('\nلطفاً قیمت و موجودی را اعلام کنید.');
    return b.toString();
  }
}

Future<bool> openWhatsApp(String text) {
  final uri = Uri.parse(
      'https://wa.me/${AppConfig.whatsappNumber}?text=${Uri.encodeComponent(text)}');
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<bool> openLink(String url) =>
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

String productInquiry(Product p) {
  final b = StringBuffer('سلام، قیمت و موجودی این محصول را می‌خواستم:\n${p.name}');
  if (p.code.isNotEmpty) b.write('\nکد: ${p.code}');
  if (p.permalink.isNotEmpty) b.write('\n${p.permalink}');
  return b.toString();
}
