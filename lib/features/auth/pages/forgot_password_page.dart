import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../services/auth_service.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});
  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _email = TextEditingController();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  int _step = 0;
  bool _busy = false;
  bool _obscure = true;
  String? _resetToken;
  String? _message;
  bool _messageIsError = true;

  @override
  void dispose() {
    _email.dispose(); _otp.dispose(); _password.dispose(); _confirm.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy || !mounted) return;
    setState(() { _busy = true; _message = null; _messageIsError = true; });
    try { await action(); }
    catch (e) {
      if (mounted) setState(() => _message = e.toString().replaceFirst('Exception: ', ''));
    } finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _requestOtp() async {
    // Resend is independent of the OTP field: validate only the email.
    if (_busy) return;
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      if (mounted) {
        setState(() { _message = 'Masukkan email yang valid.'; _messageIsError = true; });
      }
      return;
    }
    await _run(() async {
      final result = await AuthService.requestMobileOtp(email: email);
      if (!mounted) return;
      setState(() {
        _message = (result['message'] ?? 'Jika akun ditemukan, OTP akan dikirim.').toString();
        _messageIsError = false;
        _otp.clear();
        _step = 1;
      });
    });
  }

  Future<void> _verifyOtp() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    await _run(() async {
      final token = await AuthService.verifyMobileOtp(email: _email.text, otp: _otp.text);
      if (mounted) setState(() { _resetToken = token; _step = 2; });
    });
  }

  Future<void> _resetPassword() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) return;
    final token = _resetToken;
    if (token == null || token.isEmpty) return;
    await _run(() async {
      await AuthService.resetMobilePassword(
        resetToken: token,
        newPassword: _password.text,
        confirmPassword: _confirm.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password berhasil diubah. Silakan login kembali.')),
      );
      Navigator.of(context).pop();
    });
  }

  Widget _field(String label, TextEditingController controller, {
    TextInputType? keyboard, String? Function(String?)? validator,
    bool secret = false, int? maxLength, bool readOnly = false,
  }) => TextFormField(
    controller: controller, keyboardType: keyboard,
    enabled: !_busy, readOnly: readOnly,
    obscureText: secret && _obscure, maxLength: maxLength, validator: validator,
    decoration: InputDecoration(
      labelText: label,
      suffixIcon: secret ? IconButton(
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
      ) : null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final title = ['Lupa Password', 'Verifikasi OTP', 'Password Baru'][_step];
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
          child: Form(key: _formKey, child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.lock_reset, size: 56, color: AppColors.primaryBlue),
              const SizedBox(height: 20),
              Text(title, textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(_step == 0 ? 'Masukkan email akun Staff yang terdaftar.'
                : _step == 1 ? 'Masukkan kode OTP 6 digit yang dikirim ke email.'
                : 'Buat password baru dengan panjang 8 sampai 128 karakter.',
                textAlign: TextAlign.center),
              const SizedBox(height: 24),
              if (_step == 0) _field('Email', _email,
                keyboard: TextInputType.emailAddress,
                validator: (v) => v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())
                  ? 'Masukkan email yang valid.' : null),
              if (_step == 1) ...[
                _field('Email', _email, keyboard: TextInputType.emailAddress, readOnly: true),
                const SizedBox(height: 12),
                _field('Kode OTP', _otp, keyboard: TextInputType.number, maxLength: 6,
                  validator: (v) => v == null || !RegExp(r'^\d{6}$').hasMatch(v.trim())
                    ? 'OTP harus terdiri dari 6 digit.' : null),
              ],
              if (_step == 2) ...[
                _field('Password baru', _password, secret: true,
                  validator: (v) => v == null || v.length < 8 || v.length > 128
                    ? 'Password harus 8–128 karakter.' : null),
                const SizedBox(height: 12),
                _field('Konfirmasi password', _confirm, secret: true,
                  validator: (v) => v != _password.text ? 'Konfirmasi password tidak sama.' : null),
              ],
              if (_message != null) ...[
                const SizedBox(height: 12),
                Text(_message!, style: TextStyle(color: _messageIsError ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.onSurface)),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy ? null : (_step == 0 ? _requestOtp : _step == 1 ? _verifyOtp : _resetPassword),
                child: _busy ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_step == 0 ? 'Kirim OTP' : _step == 1 ? 'Verifikasi OTP' : 'Simpan Password'),
              ),
              if (_step == 1) TextButton(
                onPressed: _busy ? null : _requestOtp,
                child: const Text('Kirim ulang OTP'),
              ),
            ],
          )),
        ),
      ))),
    );
  }
}
