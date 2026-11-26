String decodeHtml(String input) {
  var s = input.replaceAll(RegExp(r'<[^>]*>'), ' ');
  s = s.replaceAllMapped(RegExp(r'&#(\d+);'),
      (m) => String.fromCharCode(int.parse(m.group(1)!)));
  s = s.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'),
      (m) => String.fromCharCode(int.parse(m.group(1)!, radix: 16)));
  const map = {
    '&amp;': '&',
    '&quot;': '"',
    '&#039;': "'",
    '&apos;': "'",
    '&lt;': '<',
    '&gt;': '>',
    '&nbsp;': ' ',
    '&zwnj;': '‌',
    '&hellip;': '…',
    '&ndash;': '–',
    '&mdash;': '—',
  };
  map.forEach((k, v) => s = s.replaceAll(k, v));
  return s.replaceAll(RegExp(r'[ \t]+'), ' ').replaceAll(RegExp(r'\n\s*\n+'), '\n\n').trim();
}

class Category {
  final int id;
  final String name;
  final int parent;
  final int count;
  final String? image;

  Category({
    required this.id,
    required this.name,
    required this.parent,
    required this.count,
    this.image,
  });

  factory Category.fromJson(Map<String, dynamic> j) {
    String? img;
    final im = j['image'];
    if (im is Map) img = (im['thumbnail'] ?? im['src'])?.toString();
    return Category(
      id: (j['id'] as num).toInt(),
      name: decodeHtml((j['name'] ?? '').toString()),
      parent: ((j['parent'] ?? 0) as num).toInt(),
      count: ((j['count'] ?? 0) as num).toInt(),
      image: (img != null && img.isNotEmpty) ? img : null,
    );
  }
}

class Product {
  final int id;
  final String name;
  final String sku;
  final String permalink;
  final String description;
  final List<String> images;
  final List<String> thumbs;
  final List<String> categories;
  final List<int> categoryIds;
  final List<String> brands;
  final List<String> tags;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.permalink,
    required this.description,
    required this.images,
    required this.thumbs,
    required this.categories,
    required this.categoryIds,
    required this.brands,
    required this.tags,
  });

  /// کد محصول: SKU، یا اگر خالی بود از روی نام (الگوی «کد XXX»)
  String get code {
    if (sku.trim().isNotEmpty) return sku.trim();
    final m = RegExp(r'کد\s*[:：]?\s*([A-Za-z0-9\-_]+)').firstMatch(name);
    return m?.group(1) ?? '';
  }

  String? get thumb => thumbs.isNotEmpty ? thumbs.first : (images.isNotEmpty ? images.first : null);

  static List<String> _names(dynamic list) => list is List
      ? list.map((e) => decodeHtml((e['name'] ?? '').toString())).where((s) => s.isNotEmpty).toList()
      : <String>[];

  factory Product.fromJson(Map<String, dynamic> j) {
    final imgs = (j['images'] is List) ? j['images'] as List : const [];
    final desc = decodeHtml((j['description'] ?? '').toString());
    final short = decodeHtml((j['short_description'] ?? '').toString());
    return Product(
      id: (j['id'] as num).toInt(),
      name: decodeHtml((j['name'] ?? '').toString()),
      sku: (j['sku'] ?? '').toString(),
      permalink: (j['permalink'] ?? '').toString(),
      description: desc.isNotEmpty ? desc : short,
      images: imgs.map((e) => (e['src'] ?? '').toString()).where((s) => s.isNotEmpty).toList(),
      thumbs: imgs
          .map((e) => (e['thumbnail'] ?? e['src'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toList(),
      categories: _names(j['categories']),
      categoryIds: (j['categories'] is List)
          ? (j['categories'] as List).map((e) => (e['id'] as num).toInt()).toList()
          : <int>[],
      brands: _names(j['brands']),
      tags: _names(j['tags']),
    );
  }

  /// نسخه سبک برای ذخیره در لیست سفارش
  Map<String, dynamic> toLite() => {
        'id': id,
        'name': name,
        'sku': code,
        'permalink': permalink,
        'thumb': thumb,
      };
}

class OrderItem {
  final int id;
  final String name;
  final String code;
  final String permalink;
  final String? thumb;
  int qty;

  OrderItem({
    required this.id,
    required this.name,
    required this.code,
    required this.permalink,
    this.thumb,
    this.qty = 1,
  });

  factory OrderItem.fromProduct(Product p) => OrderItem(
        id: p.id,
        name: p.name,
        code: p.code,
        permalink: p.permalink,
        thumb: p.thumb,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'permalink': permalink,
        'thumb': thumb,
        'qty': qty,
      };

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        id: (j['id'] as num).toInt(),
        name: (j['name'] ?? '').toString(),
        code: (j['code'] ?? '').toString(),
        permalink: (j['permalink'] ?? '').toString(),
        thumb: j['thumb']?.toString(),
        qty: ((j['qty'] ?? 1) as num).toInt(),
      );
}
