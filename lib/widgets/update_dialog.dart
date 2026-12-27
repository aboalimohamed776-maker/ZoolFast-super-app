import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../services/update_service.dart';
import '../theme/app_theme.dart';

Future<void> showUpdateAvailableDialog(
  BuildContext context,
  UpdateInfo update,
) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.system_update_rounded,
              color: AppColors.black,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'تحديث جديد متوفر (${update.tagName})',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الإصدار الحالي: v${AppConfig.appVersion}\nالإصدار الجديد: ${update.tagName}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.charcoal,
                height: 1.5,
              ),
            ),
            if (update.notes.isNotEmpty) ...[
              const Divider(height: 20),
              Text(
                update.notes,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.muted,
                  height: 1.45,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('لاحقاً'),
        ),
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: update.downloadUrl));
            if (dialogContext.mounted) {
              Navigator.pop(dialogContext);
            }
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم نسخ رابط التحديث إلى الحافظة')),
              );
            }
          },
          child: const Text('نسخ الرابط'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.black,
            foregroundColor: AppColors.yellow,
          ),
          onPressed: () async {
            final uri = Uri.tryParse(update.downloadUrl);
            var launched = false;
            if (uri != null) {
              launched = await launchUrl(
                uri,
                mode: LaunchMode.externalApplication,
              );
            }
            if (!launched) {
              await Clipboard.setData(ClipboardData(text: update.downloadUrl));
            }
            if (dialogContext.mounted) {
              Navigator.pop(dialogContext);
            }
            if (!launched && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم نسخ رابط التحديث — افتحه في المتصفح'),
                ),
              );
            }
          },
          icon: const Icon(Icons.download_rounded, size: 18),
          label: const Text('تحميل'),
        ),
      ],
    ),
  );
}
