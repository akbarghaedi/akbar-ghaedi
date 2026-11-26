import 'package:flutter/material.dart';

import '../order_list.dart';
import '../widgets.dart';

class OrderScreen extends StatelessWidget {
  final VoidCallback onBrowse;
  const OrderScreen({super.key, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final list = OrderList.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('لیست سفارش'),
        actions: [
          ListenableBuilder(
            listenable: list,
            builder: (context, _) => list.count == 0
                ? const SizedBox.shrink()
                : TextButton(
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('پاک کردن لیست؟'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(c, false),
                                child: const Text('انصراف')),
                            TextButton(
                                onPressed: () => Navigator.pop(c, true),
                                child: const Text('پاک کن')),
                          ],
                        ),
                      );
                      if (ok == true) list.clear();
                    },
                    child: const Text('پاک کردن'),
                  ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: list,
        builder: (context, _) {
          if (list.count == 0) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.receipt_long, size: 64, color: Colors.black26),
                    const SizedBox(height: 12),
                    const Text('لیست سفارش خالی است',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 6),
                    const Text(
                      'محصولات موردنظر را اضافه کنید و همه را یکجا در واتساپ برای ما بفرستید.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: onBrowse, child: const Text('مشاهده محصولات')),
                  ],
                ),
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: list.items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final it = list.items[i];
                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: Colors.white, borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(width: 64, height: 64, child: NetImage(it.thumb)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(it.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500, fontSize: 13)),
                                if (it.code.isNotEmpty)
                                  Text('کد: ${it.code}',
                                      style:
                                          const TextStyle(fontSize: 11, color: Colors.black54)),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => list.setQty(it.id, it.qty + 1),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                          Text('${it.qty}',
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                          IconButton(
                            onPressed: () => list.setQty(it.id, it.qty - 1),
                            icon: Icon(it.qty <= 1
                                ? Icons.delete_outline
                                : Icons.remove_circle_outline),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: FilledButton.icon(
                    onPressed: () => openWhatsApp(list.buildMessage()),
                    icon: const Icon(Icons.send),
                    label: Text('ارسال سفارش (${list.count} قلم) در واتساپ'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.whatsapp,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      textStyle: const TextStyle(
                          fontFamily: 'Vazirmatn', fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
