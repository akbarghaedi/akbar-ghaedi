import 'package:flutter/material.dart';

import '../paged.dart';
import '../widgets.dart';

/// اسلیورهای گرید محصولات + وضعیت بارگذاری/خطا/خالی
List<Widget> productGridSlivers(BuildContext context, PagedProducts paged) {
  if (paged.items.isEmpty && paged.error != null) {
    return [
      SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorRetry(paged.error!, paged.refresh),
      )
    ];
  }
  if (paged.isEmpty) {
    return const [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Text('محصولی پیدا نشد.')),
      )
    ];
  }
  return [
    SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      sliver: SliverGrid(
        gridDelegate: productGridDelegate(context),
        delegate: SliverChildBuilderDelegate(
          (context, i) => ProductCard(paged.items[i]),
          childCount: paged.items.length,
        ),
      ),
    ),
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: paged.loading
              ? const CircularProgressIndicator()
              : (paged.error != null
                  ? TextButton(onPressed: paged.loadMore, child: const Text('خطا — تلاش دوباره'))
                  : const SizedBox.shrink()),
        ),
      ),
    ),
  ];
}

/// اتصال اسکرول به بارگذاری صفحه بعد
bool onScrollLoadMore(ScrollNotification n, PagedProducts paged) {
  if (n.metrics.pixels > n.metrics.maxScrollExtent - 600) paged.loadMore();
  return false;
}
