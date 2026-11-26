/// تنظیمات اصلی اپ — برای تغییر شماره یا آدرس‌ها فقط همین فایل را عوض کنید.
class AppConfig {
  static const String appName = 'نور گناوه';
  static const String siteUrl = 'https://noorgnv.ir';
  static const String storeApi = '$siteUrl/wp-json/wc/store/v1';

  /// شماره واتساپ فروشگاه (بدون صفر و بدون +)
  static const String whatsappNumber = '989177705457';

  static const String baleChannel = 'https://ble.ir/Noorgnv';
  static const String tourUrl = '$siteUrl/tour';

  static const int pageSize = 20;
}
