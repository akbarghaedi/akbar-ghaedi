import 'package:flutter/material.dart';

import '../api.dart';
import '../config.dart';
import '../models.dart';
import '../order_list.dart';
import '../paged.dart';
import '../widgets.dart';
import 'product_grid.dart';
import 'product_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenCategories;
  const HomeScreen({super.key, required this.onOpenCategories});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final paged = PagedProducts();
  List<Category>? cats;

  @override
  void initState() {
    super.initState();
    paged.addListener(() {
      if (mounted) setState(() {});
    });
    _load();
  }

  Future<void> _load() async {
    Api.categories(refresh: true).then((c) {
      if (mounted) setState(() => cats = c);
    }).catchError((_) {});
    await paged.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final topCats = (cats ?? []).where((c) => c.parent == 0).toList()
      ..sort((a, b) => b.count.compareTo(a.count));
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _load,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) => onScrollLoadMore(n, paged),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset('assets/icon.png', width: 40, height: 40),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(AppConfig.appName,
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary)),
                            Text('عمده‌فروشی روشنایی و گجت',
                                style: TextStyle(fontSize: 12, color: Colors.black54)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: TextField(
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'جستجوی نام یا کد محصول…',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    ),
                    onSubmitted: (q) {
                      if (q.trim().isEmpty) return;
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => ProductListScreen(title: 'جستجو: $q', search: q)));
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _TourBanner()),
              if (topCats.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: _SectionTitle('دسته‌بندی‌ها', action: 'همه', onAction: widget.onOpenCategories),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 112,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: topCats.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => _CatChip(topCats[i]),
                    ),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: _SectionTitle('جدیدترین محصولات')),
              ...productGridSlivers(context, paged),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const _SectionTitle(this.title, {this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
            if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
          ],
        ),
      );
}

class _CatChip extends StatelessWidget {
  final Category c;
  const _CatChip(this.c);

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ProductListScreen(title: c.name, category: c.id))),
        child: SizedBox(
          width: 76,
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(width: 68, height: 68, child: NetImage(c.image)),
              ),
              const SizedBox(height: 6),
              Text(c.name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, height: 1.3)),
            ],
          ),
        ),
      );
}

class _TourBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Material(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => openLink(AppConfig.tourUrl),
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(Icons.threesixty, color: AppColors.accent, size: 40),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('تور مجازی فروشگاه',
                            style: TextStyle(
                                color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                        SizedBox(height: 4),
                        Text('قبل از آمدن، فروشگاه را ۳۶۰ درجه ببینید',
                            style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_left, color: Colors.white70),
                ],
              ),
            ),
          ),
        ),
      );
}
