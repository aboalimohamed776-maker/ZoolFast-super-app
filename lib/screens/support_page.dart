import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({
    super.key,
    required this.store,
    this.initialOrderId = '',
  });

  final ZoolStore store;
  final String initialOrderId;

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  late String _selectedOrderId;

  @override
  void initState() {
    super.initState();
    _selectedOrderId = widget.initialOrderId;
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse(AppConfig.supportWhatsAppUrl);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      await Clipboard.setData(const ClipboardData(text: AppConfig.supportPhone));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّر فتح واتساب — تم نسخ رقم الدعم إلى الحافظة'),
        ),
      );
    }
  }

  void _submitTicket() {
    final res = widget.store.submitSupportTicket(
      subject: _subjectCtrl.text,
      message: _messageCtrl.text,
      orderId: _selectedOrderId,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: res.success ? AppColors.charcoal : AppColors.redPin,
        ),
      );
    if (res.success) {
      _subjectCtrl.clear();
      _messageCtrl.clear();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = widget.store.orders;
    final tickets = widget.store.supportTickets;

    return Scaffold(
      appBar: AppBar(title: const Text('الدعم الفني')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.black,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'نحن هنا لمساعدتك',
                  style: TextStyle(
                    color: AppColors.yellow,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'تواصل معنا مباشرةً عبر واتساب أو الهاتف أو البريد، أو أرسل بلاغاً عن مشكلة في أي طلب.',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.5),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: AppColors.white,
                    ),
                    onPressed: _openWhatsApp,
                    icon: const Icon(Icons.chat_rounded),
                    label: const Text(
                      'التواصل عبر واتساب',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            color: AppColors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.phone_rounded),
                  title: const Text('رقم الدعم والشراكات'),
                  subtitle: const Directionality(
                    textDirection: TextDirection.ltr,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(AppConfig.supportPhone),
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () {
                      Clipboard.setData(
                        const ClipboardData(text: AppConfig.supportPhone),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم نسخ رقم الدعم')),
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('البريد الإلكتروني للدعم'),
                  subtitle: const Text(AppConfig.supportEmail),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () {
                      Clipboard.setData(
                        const ClipboardData(text: AppConfig.supportEmail),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم نسخ البريد الإلكتروني')),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'الإبلاغ عن مشكلة في طلب'),
          const SizedBox(height: 10),
          if (orders.isNotEmpty) ...[
            DropdownButtonFormField<String>(
              value: orders.any((o) => o.id == _selectedOrderId)
                  ? _selectedOrderId
                  : '',
              decoration: const InputDecoration(
                labelText: 'رقم الطلب (اختياري)',
                prefixIcon: Icon(Icons.receipt_long_outlined),
              ),
              items: [
                const DropdownMenuItem(value: '', child: Text('بدون طلب محدد')),
                ...orders.map(
                  (o) => DropdownMenuItem(
                    value: o.id,
                    child: Text('${o.id} (${o.status.label})'),
                  ),
                ),
              ],
              onChanged: (value) =>
                  setState(() => _selectedOrderId = value ?? ''),
            ),
            const SizedBox(height: 10),
          ],
          TextField(
            controller: _subjectCtrl,
            decoration: const InputDecoration(
              labelText: 'عنوان المشكلة',
              hintText: 'مثال: تأخر التوصيل / منتج ناقص',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _messageCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'تفاصيل المشكلة',
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.black,
                foregroundColor: AppColors.yellow,
              ),
              onPressed: _submitTicket,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text(
                'إرسال البلاغ',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          if (tickets.isNotEmpty) ...[
            const SizedBox(height: 20),
            SectionHeader(title: 'بلاغاتي المسجلة (${tickets.length})'),
            const SizedBox(height: 8),
            ...tickets.map(
              (t) => Card(
                color: AppColors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: ListTile(
                  leading: const Icon(Icons.support_agent_rounded),
                  title: Text(
                    '${t.id} — ${t.subject}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    '${t.orderId.isNotEmpty ? 'طلب: ${t.orderId}\n' : ''}${t.message}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
              ),
            ),
          ],
          const CopyrightFooter(),
        ],
      ),
    );
  }
}
