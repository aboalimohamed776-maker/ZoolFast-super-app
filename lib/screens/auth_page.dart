import 'package:flutter/material.dart';
import '../data/geography_data.dart';
import '../data/legal_texts.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../state/zool_store.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_widgets.dart';
import 'legal_pages.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({
    super.key,
    required this.store,
    this.initialRegister = false,
  });

  final ZoolStore store;
  final bool initialRegister;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  // 0 = login, 1 = register
  late int _mode;
  // Login method: 0 = email+pass, 1 = email OTP, 2 = phone OTP
  int _loginMethod = 0;

  // Shared fields
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  late Country _selectedCountry;
  late String _selectedCity;
  bool _acceptedTerms = false;
  bool _otpSent = false;
  String _activeOtpTarget = '';

  @override
  void initState() {
    super.initState();
    _mode = widget.initialRegister ? 1 : 0;
    _selectedCountry = widget.store.country;
    _selectedCity = widget.store.cityName;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _showMsg(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.redPin : AppColors.charcoal,
        ),
      );
  }

  void _handleRegister() {
    final normalizedPhone = AuthService.normalizePhone(
      _selectedCountry.dialCode,
      _phoneCtrl.text,
    );
    if (!AuthService.isValidPhoneDigits(_phoneCtrl.text)) {
      _showMsg('يرجى إدخال رقم هاتف صحيح (7 إلى 12 رقماً)', isError: true);
      return;
    }
    final res = widget.store.registerAccount(
      fullName: _nameCtrl.text,
      email: _emailCtrl.text,
      phone: normalizedPhone,
      password: _passwordCtrl.text,
      countryCode: _selectedCountry.code,
      cityName: _selectedCity,
      acceptedTerms: _acceptedTerms,
    );
    if (!res.success) {
      _showMsg(res.message, isError: true);
      return;
    }
    _showMsg(res.message);
    Navigator.pop(context, true);
  }

  void _handleEmailPasswordLogin() {
    final res = widget.store.loginWithEmailPassword(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
    );
    if (!res.success) {
      _showMsg(res.message, isError: true);
      return;
    }
    _showMsg(res.message);
    Navigator.pop(context, true);
  }

  void _sendOtp(OtpChannel channel) {
    final target = channel == OtpChannel.email
        ? _emailCtrl.text.trim().toLowerCase()
        : AuthService.normalizePhone(
            _selectedCountry.dialCode,
            _phoneCtrl.text,
          );
    if (channel == OtpChannel.phone &&
        !AuthService.isValidPhoneDigits(_phoneCtrl.text)) {
      _showMsg('يرجى إدخال رقم هاتف صحيح أولاً', isError: true);
      return;
    }
    final res = widget.store.requestOtp(target: target, channel: channel);
    if (!res.success) {
      _showMsg(res.message, isError: true);
      return;
    }
    setState(() {
      _otpSent = true;
      _activeOtpTarget = target;
      _otpCtrl.clear();
    });
    _showMsg(
      'وضع محلي تجريبي: تم توليد رمز التحقق (${res.message}) وإرساله لمركز الإشعارات.',
    );
  }

  void _verifyOtpLogin(OtpChannel channel) {
    final res = channel == OtpChannel.email
        ? widget.store.loginWithEmailOtp(
            email: _activeOtpTarget,
            code: _otpCtrl.text,
          )
        : widget.store.loginWithPhoneOtp(
            normalizedPhone: _activeOtpTarget,
            code: _otpCtrl.text,
          );
    if (!res.success) {
      _showMsg(res.message, isError: true);
      return;
    }
    _showMsg(res.message);
    Navigator.pop(context, true);
  }

  Future<void> _handleGoogleSignIn() async {
    final emailCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    var extraEmailOtp = false;
    var localConsent = _acceptedTerms;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            'تسجيل الدخول بواسطة Google',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.yellowSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'ملاحظة شفافية: المصادقة الرسمية لـ Google تتطلب تفعيل Google OAuth / Firebase في لوحة الإنتاج. يمكنك اختبار المسار محلياً هنا، والتحقق الإضافي عبر OTP البريد منفصل عن مصادقة Google.',
                    style: TextStyle(fontSize: 11.5, height: 1.45),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'الاسم الكامل'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'بريد حساب Google',
                    hintText: 'user@gmail.com',
                  ),
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: extraEmailOtp,
                  onChanged: (v) =>
                      setDialogState(() => extraEmailOtp = v ?? false),
                  title: const Text(
                    'تفعيل تحقق إضافي عبر OTP للبريد الإلكتروني',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: localConsent,
                  onChanged: (v) =>
                      setDialogState(() => localConsent = v ?? false),
                  title: const Text(
                    kConsentCheckboxText,
                    style: TextStyle(fontSize: 11.5, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.black,
                foregroundColor: AppColors.yellow,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('متابعة'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      final res = widget.store.completeGoogleSignIn(
        googleEmail: emailCtrl.text,
        googleName: nameCtrl.text,
        acceptedTerms: localConsent,
        requireExtraEmailOtp: extraEmailOtp,
      );
      if (!res.success) {
        _showMsg(res.message, isError: true);
      } else {
        if (extraEmailOtp) {
          widget.store.requestOtp(
            target: emailCtrl.text.trim().toLowerCase(),
            channel: OtpChannel.email,
          );
          _showMsg(
            'تم الدخول بحساب Google وإرسال OTP إضافي إلى مركز الإشعارات للتحقق.',
          );
        } else {
          _showMsg(res.message);
        }
        Navigator.pop(context, true);
      }
    }

    emailCtrl.dispose();
    nameCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cities = citiesForCountry(_selectedCountry.code);

    return Scaffold(
      appBar: AppBar(
        title: Text(_mode == 0 ? 'تسجيل الدخول' : 'إنشاء حساب جديد'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        children: [
          const Center(child: BrandLogo(size: 76)),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'مرحباً بك في ZOOLFAST',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('تسجيل الدخول')),
              ButtonSegment(value: 1, label: Text('إنشاء حساب')),
            ],
            selected: {_mode},
            onSelectionChanged: (set) {
              setState(() {
                _mode = set.first;
                _otpSent = false;
              });
            },
          ),
          const SizedBox(height: 16),
          if (_mode == 0) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  selected: _loginMethod == 0,
                  selectedColor: AppColors.yellow,
                  label: const Text('البريد وكلمة المرور'),
                  onSelected: (_) => setState(() {
                    _loginMethod = 0;
                    _otpSent = false;
                  }),
                ),
                ChoiceChip(
                  selected: _loginMethod == 1,
                  selectedColor: AppColors.yellow,
                  label: const Text('OTP البريد'),
                  onSelected: (_) => setState(() {
                    _loginMethod = 1;
                    _otpSent = false;
                  }),
                ),
                ChoiceChip(
                  selected: _loginMethod == 2,
                  selectedColor: AppColors.yellow,
                  label: const Text('OTP الهاتف'),
                  onSelected: (_) => setState(() {
                    _loginMethod = 2;
                    _otpSent = false;
                  }),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_loginMethod == 0) ...[
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور',
                  prefixIcon: Icon(Icons.lock_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.black,
                    foregroundColor: AppColors.yellow,
                  ),
                  onPressed: _handleEmailPasswordLogin,
                  child: const Text(
                    'دخول',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                ),
              ),
            ] else if (_loginMethod == 1) ...[
              _buildOtpNotice(),
              const SizedBox(height: 10),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'البريد الإلكتروني',
                  prefixIcon: Icon(Icons.mark_email_read_outlined),
                ),
              ),
              const SizedBox(height: 12),
              _buildOtpControls(OtpChannel.email),
            ] else ...[
              _buildOtpNotice(),
              const SizedBox(height: 10),
              _buildPhoneWithDialCode(),
              const SizedBox(height: 12),
              _buildOtpControls(OtpChannel.phone),
            ],
            const SizedBox(height: 16),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text('أو', style: TextStyle(color: AppColors.muted)),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.white,
                  side: const BorderSide(color: AppColors.black),
                ),
                onPressed: _handleGoogleSignIn,
                icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                label: const Text(
                  'المتابعة باستخدام Google',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.black,
                  ),
                ),
              ),
            ),
          ] else ...[
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'الاسم الكامل',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 12),
            _buildPhoneWithDialCode(),
            const SizedBox(height: 12),
            DropdownButtonFormField<Country>(
              value: _selectedCountry,
              decoration: const InputDecoration(
                labelText: 'الدولة',
                prefixIcon: Icon(Icons.public_rounded),
              ),
              items: kCountries
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text('${c.flag} ${c.name} (${c.currency})'),
                    ),
                  )
                  .toList(),
              onChanged: (country) {
                if (country == null) return;
                setState(() {
                  _selectedCountry = country;
                  _selectedCity = country.defaultCity;
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: cities.any((c) => c.name == _selectedCity)
                  ? _selectedCity
                  : cities.first.name,
              decoration: const InputDecoration(
                labelText: 'المدينة',
                prefixIcon: Icon(Icons.location_city_rounded),
              ),
              items: cities
                  .map(
                    (city) => DropdownMenuItem(
                      value: city.name,
                      child: Text(city.displayLabel),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedCity = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'كلمة المرور (6 أحرف على الأقل)',
                prefixIcon: Icon(Icons.lock_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            Material(
              color: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: _acceptedTerms ? AppColors.success : AppColors.border,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _acceptedTerms,
                      onChanged: (v) =>
                          setState(() => _acceptedTerms = v ?? false),
                      title: const Text(
                        kConsentCheckboxText,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          height: 1.45,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 12,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TermsPage(),
                            ),
                          ),
                          child: const Text('قراءة الشروط والأحكام'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PrivacyPolicyPage(),
                            ),
                          ),
                          child: const Text('قراءة سياسة الخصوصية'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.black,
                  foregroundColor: AppColors.yellow,
                ),
                onPressed: _handleRegister,
                child: const Text(
                  'إنشاء الحساب',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ),
            ),
          ],
          const CopyrightFooter(),
        ],
      ),
    );
  }

  Widget _buildPhoneWithDialCode() {
    return Row(
      children: [
        SizedBox(
          width: 118,
          child: DropdownButtonFormField<Country>(
            value: _selectedCountry,
            isExpanded: true,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            ),
            items: kCountries
                .map(
                  (c) => DropdownMenuItem(
                    value: c,
                    child: Text(
                      '${c.flag} ${c.dialCode}',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                )
                .toList(),
            onChanged: (c) {
              if (c == null) return;
              setState(() {
                _selectedCountry = c;
                _selectedCity = c.defaultCity;
              });
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
              labelText: 'رقم الهاتف',
              hintText: '912345678',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpNotice() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.yellowSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'الوضع المحلي: تُولَّد رموز OTP بصلاحية دقيقتين، وتُستخدم مرة واحدة فقط، مع مهلة 30 ثانية قبل إعادة الإرسال، وتُعرض داخل مركز الإشعارات حتى ربط بوابة SMS / SMTP الرسمية.',
        style: TextStyle(fontSize: 11.5, height: 1.45),
      ),
    );
  }

  Widget _buildOtpControls(OtpChannel channel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: () => _sendOtp(channel),
          icon: const Icon(Icons.send_rounded, size: 18),
          label: Text(_otpSent ? 'إعادة إرسال الرمز' : 'إرسال رمز التحقق OTP'),
        ),
        if (_otpSent) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _otpCtrl,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'أدخل رمز OTP المكوّن من 6 أرقام',
              prefixIcon: Icon(Icons.pin_outlined),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 50,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.black,
                foregroundColor: AppColors.yellow,
              ),
              onPressed: () => _verifyOtpLogin(channel),
              child: const Text(
                'تحقق وسجّل الدخول',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
