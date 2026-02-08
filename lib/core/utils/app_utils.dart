import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';

class AppUtils {
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static String normalizePhone(String phone) {
    // 1. Remove all non-numeric characters
    String cleaned = phone.replaceAll(RegExp(r'\D'), '');

    // 2. Saudi Arabia Logic (Default for this project)
    // If it starts with 05 (10 digits total), change to 9665
    if (cleaned.startsWith('05') && cleaned.length == 10) {
      cleaned = '966${cleaned.substring(1)}';
    }
    // If it starts with 5 (9 digits total), add 966
    else if (cleaned.startsWith('5') && cleaned.length == 9) {
      cleaned = '966$cleaned';
    }
    // If it starts with 00966, change to 966
    else if (cleaned.startsWith('00966')) {
      cleaned = cleaned.substring(2);
    }

    return cleaned;
  }

  static Future<void> shareToWhatsApp({
    required String phone,
    required String message,
  }) async {
    final cleanPhone = normalizePhone(phone);
    final uri = Uri.parse(
      "whatsapp://send?phone=$cleanPhone&text=${Uri.encodeComponent(message)}",
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      final webUri = Uri.parse(
        "https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}",
      );
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri);
      }
    }
  }

  static Future<void> makePhoneCall(String phone) async {
    final cleanPhone = normalizePhone(phone);
    final uri = Uri.parse("tel:$cleanPhone");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  static Future<void> sendSMS({
    required String phone,
    String message = '',
  }) async {
    final cleanPhone = normalizePhone(phone);
    final uri = Uri.parse(
      "sms:$cleanPhone${Platform.isAndroid ? '?' : '&'}body=${Uri.encodeComponent(message)}",
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  static DateTime get saudiNow {
    return DateTime.now().toUtc().add(const Duration(hours: 3));
  }

  static String formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  static Future<bool?> showConfirmDialog(
    BuildContext context,
    String title,
    String message,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(c, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  static ImageProvider imageProviderFromPath(String path) {
    if (path.startsWith('data:image')) {
      final base64String = path.split(',').last;
      return MemoryImage(base64Decode(base64String));
    }
    return NetworkImage(path);
  }

  static Future<String> fileToBase64(File file) async {
    final bytes = await file.readAsBytes();
    return "data:image/jpeg;base64,${base64Encode(bytes)}";
  }

  static Widget imageFromProvider(
    String path, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    if (path.startsWith('data:image')) {
      final base64String = path.split(',').last;
      return Image.memory(
        base64Decode(base64String),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (c, e, s) => const Icon(Icons.broken_image),
      );
    }
    return Image.network(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (c, e, s) => const Icon(Icons.broken_image),
    );
  }

  static bool isBase64(String path) => path.startsWith('data:image');

  static dynamic base64ToBytes(String path) {
    final base64String = path.split(',').last;
    return base64Decode(base64String);
  }

  static Future<void> shareFile(
    BuildContext context,
    String path, {
    String? filename,
  }) async {
    try {
      final bytes = path.startsWith('data:image') ? base64ToBytes(path) : null;
      if (bytes == null) return;

      final temp = await getTemporaryDirectory();
      final name =
          filename ?? "attachment_${DateTime.now().millisecondsSinceEpoch}.jpg";
      final file = File('${temp.path}/$name');

      await file.writeAsBytes(bytes);

      await Share.shareXFiles([XFile(file.path)], text: 'مرفق من دبلومالاين');
    } catch (e) {
      if (context.mounted) {
        AppUtils.showSnackBar(
          context,
          'حدث خطأ أثناء تحميل الملف: $e',
          isError: true,
        );
      }
    }
  }

  static void showImageDialog(BuildContext context, String path) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.7,
                ),
                child: imageFromProvider(path, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => shareFile(context, path),
                  icon: const Icon(Icons.share_rounded),
                  label: const Text('مشاركة'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  static String formatRelativeTime(DateTime dateTime) {
    final difference = saudiNow.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'الآن';
    } else if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} يوم';
    } else {
      return formatDate(dateTime);
    }
  }

  static Future<void> saveToGallery(BuildContext context, String path) async {
    try {
      if (path.startsWith('data:image')) {
        final bytes = base64ToBytes(path);
        await Gal.putImageBytes(bytes);
        if (context.mounted) {
          showSnackBar(context, 'تم حفظ الصورة في المعرض بنجاح');
        }
      } else {
        showSnackBar(
          context,
          'صيغة الصورة غير مدعومة للحفظ المباشر',
          isError: true,
        );
      }
    } on GalException catch (e) {
      if (context.mounted) {
        showSnackBar(
          context,
          'فشل حفظ الصورة: ${e.type.message}',
          isError: true,
        );
      }
    } catch (e) {
      if (context.mounted) {
        showSnackBar(context, 'فشل حفظ الصورة: $e', isError: true);
      }
    }
  }
}
