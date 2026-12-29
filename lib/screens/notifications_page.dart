import 'package:flutter/material.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key, required this.store});
  final ZoolStore store;

  String _formatTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month} · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final items = store.notifications;

        return Scaffold(
          appBar: AppBar(
            title: const Text('مركز الإشعارات'),
            actions: [
              if (store.unreadNotificationCount > 0)
                TextButton(
                  onPressed: store.markAllNotificationsRead,
                  child: const Text(
                    'قراءة الكل',
                    style: TextStyle(
                      color: AppColors.black,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          body: items.isEmpty
              ? const Column(
                  children: [
                    Expanded(
                      child: EmptyStateView(
                        icon: Icons.notifications_none_rounded,
                        title: 'لا توجد إشعارات حالياً',
                        subtitle:
                            'ستظهر هنا تنبيهات الطلبات والتحقق والعروض والتحديثات',
                      ),
                    ),
                    CopyrightFooter(),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  children: [
                    ...items.map((item) => Card(
                          color: item.isRead
                              ? AppColors.white
                              : AppColors.yellowSoft,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: item.isRead
                                  ? AppColors.border
                                  : AppColors.black,
                              width: item.isRead ? 1 : 1.2,
                            ),
                          ),
                          child: ListTile(
                            onTap: () => store.markNotificationRead(item.id),
                            leading: CircleAvatar(
                              backgroundColor: item.type.color.withAlpha(30),
                              child: Icon(
                                item.type.icon,
                                color: item.type.color,
                                size: 20,
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                if (!item.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.redPin,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  item.body,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.charcoal,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${item.type.label} · ${_formatTime(item.createdAt)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
                    const CopyrightFooter(),
                  ],
                ),
        );
      },
    );
  }
}
