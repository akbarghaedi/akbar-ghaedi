import 'package:flutter/material.dart';

import '../config.dart';
import '../order_list.dart';
import '../widgets.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData icon, Color color, String title, String sub, VoidCallback onTap) =>
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            leading: CircleAvatar(
                backgroundColor: color.withOpacity(0.15), child: Icon(icon, color: color)),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(sub),
            trailing: const Icon(Icons.chevron_left),
            onTap: onTap,
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('تماس با ما')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          tile(Icons.chat, AppColors.whatsapp, 'واتساپ فروشگاه', 'سفارش و استعلام قیمت',
              () => openWhatsApp('سلام، از طریق اپ ${AppConfig.appName} پیام می‌دهم.')),
          tile(Icons.campaign, const Color(0xFF00A79D), 'کانال بله', 'محصولات جدید را دنبال کنید',
              () => openLink(AppConfig.baleChannel)),
          tile(Icons.threesixty, AppColors.accent, 'تور مجازی فروشگاه', 'دیدن فروشگاه به‌صورت ۳۶۰ درجه',
              () => openLink(AppConfig.tourUrl)),
          tile(Icons.language, AppColors.primary, 'وب‌سایت', 'noorgnv.ir',
              () => openLink(AppConfig.siteUrl)),
        ],
      ),
    );
  }
}
