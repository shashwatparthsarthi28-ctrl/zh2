import 'package:flutter/material.dart';

import '../session.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/logo.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _userId =
      TextEditingController(text: Session.savedUserId);
  late final TextEditingController _email =
      TextEditingController(text: Session.savedEmail);
  final _password = TextEditingController();

  bool _obscure = true;
  bool _remember = true;
  bool _loading = false;

  @override
  void dispose() {
    _userId.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    await Session.login(
      userId: _userId.text.trim(),
      email: _email.text.trim(),
      remember: _remember,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, __, ___) => const DashboardScreen(),
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
    ));
  }

  void _toast(String msg) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));

  InputDecoration _dec(String hint, IconData icon, {Widget? suffix}) {
    OutlineInputBorder b(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 17),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(width: 10),
          Icon(icon, color: const Color(0xFFD7DAE0), size: 26),
          const SizedBox(width: 14),
          Container(width: 1, height: 26, color: AppColors.border),
          const SizedBox(width: 6),
        ]),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.surfaceAlt.withValues(alpha: 0.6),
      contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      enabledBorder: b(AppColors.border),
      focusedBorder: b(AppColors.red),
      errorBorder: b(AppColors.red.withValues(alpha: 0.7)),
      focusedErrorBorder: b(AppColors.red),
      errorStyle: const TextStyle(color: Color(0xFFFF6B80)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  children: [
                    const AutomateLogo(showTagline: true),
                    const SizedBox(height: 28),
                    GlassCard(
                      padding: const EdgeInsets.fromLTRB(16, 22, 16, 18),
                      child: Form(
                        key: _form,
                        child: Column(
                          children: [
                            const Text('Welcome Back',
                                style: TextStyle(
                                    fontSize: 30, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 6),
                            Text.rich(
                              const TextSpan(children: [
                                TextSpan(text: 'Login to your '),
                                TextSpan(
                                    text: 'Automate',
                                    style: TextStyle(
                                        color: AppColors.red,
                                        fontWeight: FontWeight.w700)),
                                TextSpan(text: ' account'),
                              ]),
                              style: TextStyle(
                                  color: AppColors.text.withValues(alpha: 0.75),
                                  fontSize: 18),
                            ),
                            const SizedBox(height: 22),
                            TextFormField(
                              controller: _userId,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              decoration: _dec('User ID', Icons.person),
                              validator: (v) {
                                final t = (v ?? '').trim();
                                if (t.isEmpty) return 'User ID daalna zaroori hai';
                                if (t.length < 3) return 'Kam se kam 3 characters';
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              decoration: _dec('Email Address', Icons.mail),
                              validator: (v) {
                                final t = (v ?? '').trim();
                                if (t.isEmpty) return 'Email daalna zaroori hai';
                                final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                    .hasMatch(t);
                                return ok ? null : 'Valid email daalein';
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _password,
                              obscureText: _obscure,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _login(),
                              decoration: _dec(
                                'Password',
                                Icons.lock,
                                suffix: IconButton(
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: const Color(0xFFD7DAE0),
                                  ),
                                ),
                              ),
                              validator: (v) {
                                if ((v ?? '').isEmpty) {
                                  return 'Password daalna zaroori hai';
                                }
                                if (v!.length < 6) return 'Kam se kam 6 characters';
                                return null;
                              },
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () =>
                                      setState(() => _remember = !_remember),
                                  child: Row(children: [
                                    Checkbox(
                                      value: _remember,
                                      onChanged: (v) =>
                                          setState(() => _remember = v ?? true),
                                    ),
                                    const Text('Remember Me',
                                        style: TextStyle(
                                            color: Color(0xFFD7DAE0),
                                            fontSize: 16)),
                                  ]),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () =>
                                      _toast('Password reset jaldi aayega'),
                                  child: const Text('Forgot Password?',
                                      style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 15)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _LoginButton(loading: _loading, onTap: _login),
                            const SizedBox(height: 18),
                            Row(children: [
                              const Expanded(
                                  child: Divider(color: AppColors.border)),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                child: Text('or login with',
                                    style: TextStyle(
                                        color: AppColors.text
                                            .withValues(alpha: 0.7))),
                              ),
                              const Expanded(
                                  child: Divider(color: AppColors.border)),
                            ]),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _Social(
                                  onTap: () => _toast('Google login jaldi aayega'),
                                  child: const Text('G',
                                      style: TextStyle(
                                          color: Color(0xFF4285F4),
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900)),
                                ),
                                const SizedBox(width: 22),
                                _Social(
                                  onTap: () =>
                                      _toast('Telegram login jaldi aayega'),
                                  child: const Icon(Icons.send,
                                      color: Color(0xFF2AABEE), size: 26),
                                ),
                                const SizedBox(width: 22),
                                _Social(
                                  onTap: () => _toast('Apple login jaldi aayega'),
                                  child: const Icon(Icons.apple,
                                      color: Colors.white, size: 30),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Don't have an account?  ",
                                    style: TextStyle(
                                        color: AppColors.text
                                            .withValues(alpha: 0.75),
                                        fontSize: 16)),
                                GestureDetector(
                                  onTap: () => _toast('Registration jaldi aayega'),
                                  child: const Text('Register Now',
                                      style: TextStyle(
                                          color: AppColors.red,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.verified_user_outlined,
                            color: AppColors.textMuted, size: 26),
                        SizedBox(width: 10),
                        Text('Secure & Encrypted',
                            style: TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _MadeBy(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MadeBy extends StatelessWidget {
  const _MadeBy();
  @override
  Widget build(BuildContext context) => const Text.rich(
        TextSpan(children: [
          TextSpan(text: 'Made by '),
          TextSpan(
              text: 'HardDeveloper16',
              style: TextStyle(
                  color: AppColors.red, fontWeight: FontWeight.w600)),
        ]),
        style: TextStyle(color: AppColors.textMuted, fontSize: 15),
      );
}

class _LoginButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onTap;
  const _LoginButton({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 58,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD42040), Color(0xFF9E1228)],
          ),
          boxShadow: [
            BoxShadow(
                color: AppColors.red.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 6)),
          ],
        ),
        alignment: Alignment.center,
        child: loading
            ? const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                    strokeWidth: 3, color: Colors.white))
            : const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Login',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                  SizedBox(width: 12),
                  Icon(Icons.arrow_forward, size: 26),
                ],
              ),
      ),
    );
  }
}

class _Social extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _Social({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 66,
        height: 66,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceAlt,
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      ),
    );
  }
}
