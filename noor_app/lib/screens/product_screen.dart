import 'package:flutter/material.dart';

import '../models.dart';
import '../order_list.dart';
import '../paged.dart';
import '../widgets.dart';

class ProductScreen extends StatefulWidget {
  final Product product;
  const ProductScreen({super.key, required this.product});
  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  int imgIndex = 0;
  PagedProducts? related;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    if (p.categoryIds.isNotEmpty) {
      related = PagedProducts(category: p.categoryIds.first);
      related!.addListener(() {
      if (mounted) setState(() {});
    });
      related!.loadMore();
    }
  }

  @override
  void dispose() {
    related?.dispose();
    super.dispose();
  }

  void _showImage(int start) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
        body: PageView.builder(
          controller: PageController(initialPage: start),
          itemCount: widget.product.images.length,
          itemBuilder: (_, i) => InteractiveViewer(
            maxScale: 5,
            child: Center(child: NetImage(widget.product.images[i], fit: BoxFit.contain)),
          ),
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final imgs = p.images;
    final rel = (related?.items ?? []).where((x) => x.id != p.id).take(10).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (p.permalink.isNotEmpty)
            IconButton(
              tooltip: 'مشاهده در سایت',
              icon: const Icon(Icons.open_in_browser),
              onPressed: () => openLink(p.permalink),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              color: Colors.white,
              child: imgs.isEmpty
                  ? const NetImage(null)
                  : Stack(
                      children: [
                        PageView.builder(
                          itemCount: imgs.length,
                          onPageChanged: (i) => setState(() => imgIndex = i),
                          itemBuilder: (_, i) => GestureDetector(
                            onTap: () => _showImage(i),
                            child: NetImage(imgs[i], fit: BoxFit.contain),
                          ),
                        ),
                        if (imgs.length > 1)
                          Positioned(
                            bottom: 10,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                imgs.length,
                                (i) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.symmetric(horizontal: 3),
                                  width: i == imgIndex ? 18 : 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: i == imgIndex ? AppColors.accent : Colors.black26,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700, height: 1.6)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (p.code.isNotEmpty) _chip('کد: ${p.code}', strong: true),
                    ...p.brands.map((b) => _chip('برند: $b')),
                    ...p.categories.map(_chip),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => openWhatsApp(productInquiry(p)),
                  icon: const Icon(Icons.chat),
                  label: const Text('استعلام قیمت در واتساپ'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.whatsapp,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    textStyle: const TextStyle(
                        fontFamily: 'Vazirmatn', fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 10),
                AddToListButton(p),
                if (p.description.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text('توضیحات',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(p.description, style: const TextStyle(height: 1.8, color: Colors.black87)),
                ],
                if (p.tags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: p.tags.map((t) => _chip('#$t')).toList(),
                  ),
                ],
              ],
            ),
          ),
          if (rel.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text('محصولات مرتبط',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
            SizedBox(
              height: 250,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: rel.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) => SizedBox(width: 150, child: ProductCard(rel[i])),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _chip(String text, {bool strong = false}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: strong ? AppColors.accent.withOpacity(0.2) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black12),
        ),
        child: Text(text,
            style: TextStyle(
                fontSize: 12, fontWeight: strong ? FontWeight.w700 : FontWeight.w400)),
      );
}
