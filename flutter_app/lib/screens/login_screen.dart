import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import 'dashboard_screen.dart';

const _demoEmail = 'manager@altra.co.tz';
const _demoPassword = 'Altra2026!';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController(text: _demoEmail);
  final _password = TextEditingController(text: _demoPassword);
  late final AnimationController _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 720));
  late final Animation<double> _fade = CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic);
  late final Animation<Offset> _rise = Tween<Offset>(begin: const Offset(0, .06), end: Offset.zero).animate(_fade);
  bool _obscure = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _intro.forward();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _intro.dispose();
    super.dispose();
  }

  Future<void> _continueToDemo() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 320));
    if (!mounted) return;
    final navigator = Navigator.of(context);
    navigator.pushReplacement(PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (_, animation, __) => FadeTransition(
        opacity: animation,
        child: DashboardScreen(
          userEmail: _email.text.trim(),
          onSignOut: () {
            navigator.pushReplacement(PageRouteBuilder<void>(
              transitionDuration: const Duration(milliseconds: 320),
              pageBuilder: (_, animation, __) => FadeTransition(opacity: animation, child: const LoginScreen()),
            ));
          },
        ),
      ),
    ));
  }

  Future<void> _visitMainSite() async {
    final uri = Uri.parse('https://altra-restaurant.vercel.app');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open the Altra website right now.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 640;
    return Scaffold(
      backgroundColor: const Color(0xFF171715),
      body: Stack(fit: StackFit.expand, children: [
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF171715), Color(0xFF211D1A), Color(0xFF302119)]))),
        Positioned(top: -170, right: -100, child: _LoginGlow(color: AltraColors.orange.withOpacity(.20), size: 430)),
        Positioned(bottom: -210, left: -120, child: _LoginGlow(color: const Color(0xFFFFB98C).withOpacity(.10), size: 470)),
        SafeArea(child: LayoutBuilder(builder: (context, constraints) => SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: compact ? 18 : 36, vertical: 24),
          child: ConstrainedBox(constraints: BoxConstraints(minHeight: constraints.maxHeight - 48), child: Column(children: [
            Row(children: [
              Container(width: 38, height: 38, decoration: BoxDecoration(color: AltraColors.orange, borderRadius: BorderRadius.circular(13)), child: const Center(child: Text('A', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)))),
              const SizedBox(width: 10), const Text('altra', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -1.2)),
              if (!compact) ...[
                const SizedBox(width: 9), Container(width: 1, height: 18, color: Colors.white.withOpacity(.2)),
                const SizedBox(width: 9), Text('STUDIO', style: TextStyle(color: Colors.white.withOpacity(.48), fontSize: 9, letterSpacing: 1.8, fontWeight: FontWeight.w700)),
              ],
              const Spacer(),
              if (compact)
                IconButton(tooltip: 'Open Altra website', onPressed: _visitMainSite, icon: const Icon(Icons.arrow_outward_rounded, size: 18), color: Colors.white.withOpacity(.8))
              else
                TextButton.icon(onPressed: _visitMainSite, icon: const Icon(Icons.arrow_outward_rounded, size: 14), label: const Text('Main site', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)), style: TextButton.styleFrom(foregroundColor: Colors.white.withOpacity(.8))),
            ]),
            SizedBox(height: compact ? 38 : 56),
            FadeTransition(opacity: _fade, child: SlideTransition(position: _rise, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 470), child: _GlassLoginCard(
              formKey: _formKey,
              email: _email,
              password: _password,
              obscure: _obscure,
              busy: _busy,
              onToggleObscure: () => setState(() => _obscure = !_obscure),
              onSubmit: _continueToDemo,
            )))),
            const SizedBox(height: 38),
            Text('BOLD FLAVOUR. BETTER FLOW.', style: TextStyle(color: Colors.white.withOpacity(.30), fontSize: 9, letterSpacing: 2.3, fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            Text('ALTRA KITCHEN · DAR ES SALAAM', style: TextStyle(color: Colors.white.withOpacity(.22), fontSize: 8, letterSpacing: 1.6)),
          ])),
        ))),
      ]),
    );
  }
}

class _GlassLoginCard extends StatelessWidget {
  const _GlassLoginCard({required this.formKey, required this.email, required this.password, required this.obscure, required this.busy, required this.onToggleObscure, required this.onSubmit});
  final GlobalKey<FormState> formKey;
  final TextEditingController email;
  final TextEditingController password;
  final bool obscure;
  final bool busy;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(30),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
      child: Container(
        padding: const EdgeInsets.fromLTRB(28, 30, 28, 25),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.075),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(.16)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(.20), blurRadius: 45, offset: const Offset(0, 20))],
        ),
        child: Form(key: formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: AltraColors.orange.withOpacity(.18), borderRadius: BorderRadius.circular(9), border: Border.all(color: AltraColors.orange.withOpacity(.24))), child: const Text('ADMIN ACCESS · DEMO', style: TextStyle(color: Color(0xFFFFB58A), fontSize: 8, letterSpacing: 1.3, fontWeight: FontWeight.w800))),
            const Spacer(), const Icon(Icons.lock_outline_rounded, size: 16, color: Color(0xFFFFB58A)),
          ]),
          const SizedBox(height: 22),
          const Text('Admin sign in', maxLines: 1, softWrap: false, style: TextStyle(color: Colors.white, fontSize: 29, height: 1.08, fontWeight: FontWeight.w800, letterSpacing: -1.0)),
          const SizedBox(height: 7),
          Text('A fresh day. A better flow.', style: TextStyle(color: Colors.white.withOpacity(.78), fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('Sign in to your restaurant studio and see what’s cooking.', style: TextStyle(color: Colors.white.withOpacity(.62), fontSize: 12, height: 1.5)),
          const SizedBox(height: 25),
          const _FieldLabel('EMAIL ADDRESS'),
          const SizedBox(height: 8),
          TextFormField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: _glassInput('you@restaurant.com', Icons.mail_outline_rounded),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (!text.contains('@') || !text.split('@').last.contains('.')) return 'Enter a valid email address';
              return text.toLowerCase() == _demoEmail ? null : 'Use the demo email shown below';
            },
          ),
          const SizedBox(height: 17),
          const _FieldLabel('PASSWORD'),
          const SizedBox(height: 8),
          TextFormField(
            controller: password,
            obscureText: obscure,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => onSubmit(),
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: _glassInput('Enter your password', Icons.key_rounded).copyWith(suffixIcon: IconButton(onPressed: onToggleObscure, icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.white.withOpacity(.55), size: 18))),
            validator: (value) => value == _demoPassword ? null : 'Use the demo password shown below',
          ),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, height: 50, child: FilledButton(
            onPressed: busy ? null : onSubmit,
            style: FilledButton.styleFrom(backgroundColor: AltraColors.orange, foregroundColor: Colors.white, disabledBackgroundColor: AltraColors.orange.withOpacity(.55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: busy ? const SizedBox(width: 19, height: 19, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Enter the studio', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)), SizedBox(width: 8), Icon(Icons.arrow_forward_rounded, size: 16)]),
          )),
          const SizedBox(height: 17),
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.black.withOpacity(.13), borderRadius: BorderRadius.circular(13)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.info_outline_rounded, size: 15, color: Color(0xFFFFC09A)), const SizedBox(width: 9), Expanded(child: Text('DEMO EMAIL  manager@altra.co.tz\nDEMO PASSWORD  Altra2026!\nLocal preview only — not production authentication. Google sign-in can come later.', style: TextStyle(color: Colors.white.withOpacity(.68), fontSize: 9, height: 1.6)))])),
        ])),
      ),
    ),
  );

  InputDecoration _glassInput(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: Colors.white.withOpacity(.35), fontSize: 12),
    prefixIcon: Icon(icon, size: 17, color: Colors.white.withOpacity(.48)),
    filled: true,
    fillColor: Colors.white.withOpacity(.065),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: Colors.white.withOpacity(.13))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: Colors.white.withOpacity(.13))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFFFFA26B), width: 1.4)),
    errorStyle: const TextStyle(fontSize: 9, height: 1.2),
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, style: TextStyle(color: Colors.white.withOpacity(.55), fontSize: 8, letterSpacing: 1.25, fontWeight: FontWeight.w800));
}

class _LoginGlow extends StatelessWidget {
  const _LoginGlow({required this.color, required this.size});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => IgnorePointer(child: Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color, color.withOpacity(0)]))));
}
