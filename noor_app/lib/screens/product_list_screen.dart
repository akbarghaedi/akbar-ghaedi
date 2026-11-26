import 'package:flutter/material.dart';

import '../paged.dart';
import 'product_grid.dart';

class ProductListScreen extends StatefulWidget {
  final String title;
  final int? category;
  final String? search;
  const ProductListScreen({super.key, required this.title, this.category, this.search});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late final PagedProducts paged;

  @override
  void initState() {
    super.initState();
    paged = PagedProducts(category: widget.category, search: widget.search);
    paged.addListener(() {
      if (mounted) setState(() {});
    });
    paged.refresh();
  }

  @override
  void dispose() {
    paged.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: RefreshIndicator(
        onRefresh: paged.refresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) => onScrollLoadMore(n, paged),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              ...productGridSlivers(context, paged),
            ],
          ),
        ),
      ),
    );
  }
}
