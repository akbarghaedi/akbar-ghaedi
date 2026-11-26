import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'models.dart';
import 'order_list.dart';
import 'screens/product_screen.dart';

class AppColors {
  static const primary = Color(0xFF14213D);
  static const accent = Color(0xFFFCA311);
  static const whatsapp = Color(0xFF25D366);
  static const bg = Color(0xFFF5F6F8);
}

class NetImage extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  const NetImage(this.url, {super.key, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    if (url == null) return const _ImgPlaceholder();
    return CachedNetworkImage(
      imageUrl: url!,
      fit: fit,
      placeholder: (_, __) => Container(color: const Color(0xFFECEEF2)),
      errorWidget: (_, __, ___) => const _ImgPlaceholder(),
    );
  }
}

class _ImgPlaceholder extends StatelessWidget {
  const _ImgPlaceholder();
  @override
  Widget build(BuildContext context) => Container(
        color: const Color(0xFFECEEF2),
        alignment: Alignment.center,
        child: const Icon(Icons.lightbulb_outline, color: Colors.black26, size: 36),
      );
}

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard(this.product, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = product;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => ProductScreen(product: p))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(aspectRatio: 1, child: NetImage(p.thumb)),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
              child: Text(
                p.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, height: 1.5),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 10, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      p.code.isNotEmpty ? 'کد: ${p.code}' : '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                  ),
                  AddToListButton(p, compact: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddToListButton extends StatelessWidget {
  final Product product;
  final bool compact;
  const AddToListButton(this.product, {super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: OrderList.instance,
      builder: (context, _) {
        final inList = OrderList.instance.contains(product.id);
        void onTap() {
          OrderList.instance.add(product);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: Text(inList ? 'تعداد در لیست سفارش زیاد شد' : 'به لیست سفارش اضافه شد'),
              duration: const Duration(seconds: 1),
            ));
        }

        if (compact) {
          return IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'افزودن به لیست سفارش',
            onPressed: onTap,
            icon: Icon(inList ? Icons.playlist_add_check : Icons.playlist_add,
                color: inList ? AppColors.whatsapp : AppColors.primary),
          );
        }
        return OutlinedButton.icon(
          onPressed: onTap,
          icon: Icon(inList ? Icons.playlist_add_check : Icons.playlist_add),
          label: Text(inList ? 'در لیست سفارش (+۱)' : 'افزودن به لیست سفارش'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      },
    );
  }
}

class ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorRetry(this.message, this.onRetry, {super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 48, color: Colors.black38),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: onRetry, child: const Text('تلاش دوباره')),
            ],
          ),
        ),
      );
}

SliverGridDelegate productGridDelegate(BuildContext context) {
  final w = MediaQuery.of(context).size.width;
  final cols = w > 900 ? 4 : (w > 600 ? 3 : 2);
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: cols,
    mainAxisSpacing: 10,
    crossAxisSpacing: 10,
    childAspectRatio: 0.62,
  );
}
