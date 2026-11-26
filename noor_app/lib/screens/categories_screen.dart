import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';
import '../widgets.dart';
import 'product_list_screen.dart';

class CategoriesScreen extends StatefulWidget {
  final Category? parent;
  const CategoriesScreen({super.key, this.parent});
  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  List<Category>? all;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool refresh = false}) async {
    setState(() => error = null);
    try {
      final c = await Api.categories(refresh: refresh);
      if (mounted) setState(() => all = c);
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  void _open(Category c) {
    final hasChildren = (all ?? []).any((x) => x.parent == c.id);
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => hasChildren
          ? CategoriesScreen(parent: c)
          : ProductListScreen(title: c.name, category: c.id),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final parentId = widget.parent?.id ?? 0;
    final list = (all ?? []).where((c) => c.parent == parentId).toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    Widget body;
    if (error != null && all == null) {
      body = ErrorRetry(error!, () => _load(refresh: true));
    } else if (all == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = RefreshIndicator(
        onRefresh: () => _load(refresh: true),
        child: GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 180,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.85,
          ),
          itemCount: list.length + (widget.parent != null ? 1 : 0),
          itemBuilder: (context, i) {
            if (widget.parent != null && i == 0) {
              final p = widget.parent!;
              return _Tile(
                name: 'همه ${p.name}',
                count: p.count,
                image: p.image,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ProductListScreen(title: p.name, category: p.id))),
              );
            }
            final c = list[i - (widget.parent != null ? 1 : 0)];
            return _Tile(name: c.name, count: c.count, image: c.image, onTap: () => _open(c));
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.parent?.name ?? 'دسته‌بندی‌ها')),
      body: body,
    );
  }
}

class _Tile extends StatelessWidget {
  final String name;
  final int count;
  final String? image;
  final VoidCallback onTap;
  const _Tile({required this.name, required this.count, this.image, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: NetImage(image)),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 2),
                child: Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('$count محصول',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11, color: Colors.black54)),
              ),
            ],
          ),
        ),
      );
}
