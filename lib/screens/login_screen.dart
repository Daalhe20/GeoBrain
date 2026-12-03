import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/language_provider.dart';
import '../widgets/geo_ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _auth = AuthService();

  late TabController       _tabCtrl;
  late AnimationController _entryCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _shimCtrl;
  late Animation<Offset>   _slideAnim;
  late Animation<double>   _fadeAnim;

  final _loginEmailCtrl  = TextEditingController();
  final _loginPassCtrl   = TextEditingController();
  final _regUsernameCtrl = TextEditingController();
  final _regEmailCtrl    = TextEditingController();
  final _regPassCtrl     = TextEditingController();
  final _regPass2Ctrl    = TextEditingController();

  bool _loading      = false;
  bool _obscureLogin = true;
  bool _obscureReg   = true;

  static const _accent  = Color(0xFF1A7FD4);
  static const _accentL = Color(0xFF42A5F5);
  static const _accentD = Color(0xFF0D5EA0);
  static const _dark    = Color(0xFF07101E);
  static const _card    = Color(0xFF0D1C2E);
  static const _border  = Color(0xFF1A3A5C);

  @override
  void initState() {
    super.initState();
    _tabCtrl   = TabController(length: 2, vsync: this);
    _entryCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 1000))..forward();
    _pulseCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 2000))..repeat(reverse: true);
    _shimCtrl  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 2500))..repeat();

    _slideAnim = Tween<Offset>(
            begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _entryCtrl, curve: Curves.easeOutQuart));
    _fadeAnim = CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0, 0.7, curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _entryCtrl.dispose(); _pulseCtrl.dispose(); _shimCtrl.dispose();
    _loginEmailCtrl.dispose(); _loginPassCtrl.dispose();
    _regUsernameCtrl.dispose(); _regEmailCtrl.dispose();
    _regPassCtrl.dispose(); _regPass2Ctrl.dispose();
    super.dispose();
  }

  void _snack(String msg, {bool ok = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(ok ? Icons.check_circle_outline : Icons.error_outline,
            color: Colors.white, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(msg,
            style: const TextStyle(fontWeight: FontWeight.w600))),
      ]),
      backgroundColor: ok ? const Color(0xFF1E7A3C) : _accent,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ));
  }

  Future<void> _login() async {
    final loc = context.read<LanguageProvider>().loc;
    if (_loginEmailCtrl.text.isEmpty || _loginPassCtrl.text.isEmpty) {
      _snack(loc.errorFillAll); return;
    }
    setState(() => _loading = true);
    try {
      await _auth.login(_loginEmailCtrl.text.trim(), _loginPassCtrl.text);
    } catch (_) {
      _snack(loc.errorWrongCredentials);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _register() async {
    final loc = context.read<LanguageProvider>().loc;
    if (_regUsernameCtrl.text.isEmpty || _regEmailCtrl.text.isEmpty ||
        _regPassCtrl.text.isEmpty) {
      _snack(loc.errorFillAll); return;
    }
    if (_regPassCtrl.text != _regPass2Ctrl.text) {
      _snack(loc.errorPasswordMismatch); return;
    }
    if (_regPassCtrl.text.length < 6) {
      _snack(loc.errorPasswordLength); return;
    }
    setState(() => _loading = true);
    try {
      await _auth.register(_regEmailCtrl.text.trim(),
          _regPassCtrl.text, _regUsernameCtrl.text.trim());
    } catch (e) {
      _snack('Error: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _forgotPassword() {
    final loc  = context.read<LanguageProvider>().loc;
    final ctrl = TextEditingController(text: _loginEmailCtrl.text);
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _border, width: 1.5),
            boxShadow: [BoxShadow(color: _accent.withAlpha(30), blurRadius: 40)]),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 54, height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(colors: [
                  Color(0xFF0A2040), Color(0xFF060F1E)]),
                border: Border.all(color: _accent.withAlpha(80), width: 1.5)),
              child: const Icon(Icons.lock_reset_rounded, color: _accentL, size: 26)),
            const SizedBox(height: 16),
            Text(loc.dialogRecoverTitle,
                style: const TextStyle(color: Colors.white, fontSize: 17,
                    fontWeight: FontWeight.w800, letterSpacing: 0.3)),
            const SizedBox(height: 6),
            Text(loc.dialogRecoverSub,
                style: TextStyle(color: Colors.white.withAlpha(120), fontSize: 13)),
            const SizedBox(height: 22),
            _LzField(ctrl: ctrl, hint: loc.fieldEmail,
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 22),
            Row(children: [
              Expanded(child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: _border))),
                child: Text(loc.btnCancel,
                    style: const TextStyle(color: Colors.white54,
                        fontWeight: FontWeight.w700)))),
              const SizedBox(width: 12),
              Expanded(child: _LzButton(
                label: loc.btnSend,
                onTap: () async {
                  final email = ctrl.text.trim();
                  if (email.isEmpty) return;
                  Navigator.pop(context);
                  try {
                    await _auth.resetPassword(email);
                    _snack(loc.successEmailSent, ok: true);
                  } catch (_) {
                    _snack(loc.errorEmailNotFound);
                  }
                },
                loading: false)),
            ]),
          ]),
        )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _dark,
      body: GeoBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Center(child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(children: [
                    const SizedBox(height: 36),
                    _buildLogo(),
                    const SizedBox(height: 18),
                    _buildFeatures(),
                    const SizedBox(height: 22),
                    _buildCard(),
                    const SizedBox(height: 26),
                    _buildFooter(),
                    const SizedBox(height: 24),
                  ]))))))),
      ),
    );
  }

  Widget _buildLogo() {
    final loc = context.watch<LanguageProvider>().loc;
    return Column(children: [
      AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (_, __) {
          final pv = _pulseCtrl.value;
          return Stack(alignment: Alignment.center, children: [
            Container(
              width: 160, height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  _accent.withAlpha((18 + pv * 40).toInt()),
                  Colors.transparent]))),
            Container(
              width: 134, height: 134,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: _accent.withAlpha((25 + pv * 50).toInt()),
                    width: 1.5))),
            Container(
              width: 112, height: 112,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: _accent.withAlpha((80 + pv * 80).toInt()),
                      blurRadius: 24 + pv * 8),
                  const BoxShadow(color: Color(0x99000000),
                      blurRadius: 12, offset: Offset(0, 6)),
                ]),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset('assets/images/geobrain.png',
                    fit: BoxFit.cover))),
          ]);
        }),
      const SizedBox(height: 14),
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 22, height: 1.5,
            decoration: BoxDecoration(
                color: _accent.withAlpha(120),
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Text(loc.appTagline,
            style: TextStyle(color: Colors.white.withAlpha(100),
                fontSize: 12.5, letterSpacing: 1.2,
                fontWeight: FontWeight.w500)),
        const SizedBox(width: 10),
        Container(width: 22, height: 1.5,
            decoration: BoxDecoration(
                color: _accent.withAlpha(120),
                borderRadius: BorderRadius.circular(2))),
      ]),
    ]);
  }

  Widget _buildCard() {
    final loc = context.watch<LanguageProvider>().loc;
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _border, width: 1.5),
        boxShadow: [
          BoxShadow(color: _accent.withAlpha(18), blurRadius: 40, spreadRadius: 2),
          const BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10)),
        ]),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Column(children: [
          _buildTabBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeInOutCubic,
              child: SizedBox(
                height: _tabCtrl.index == 0 ? 270 : 342,
                child: TabBarView(
                  controller: _tabCtrl,
                  children: [
                    _LoginForm(
                      emailCtrl:   _loginEmailCtrl,
                      passCtrl:    _loginPassCtrl,
                      obscure:     _obscureLogin,
                      onToggle:    () => setState(() => _obscureLogin = !_obscureLogin),
                      onForgot:    _forgotPassword,
                      onSubmit:    _loading ? null : _login,
                      loading:     _loading,
                      hintEmail:   loc.fieldEmail,
                      hintPass:    loc.fieldPassword,
                      labelForgot: loc.btnForgotPassword,
                      labelBtn:    loc.btnLogin),
                    _RegisterForm(
                      usernameCtrl: _regUsernameCtrl,
                      emailCtrl:    _regEmailCtrl,
                      passCtrl:     _regPassCtrl,
                      pass2Ctrl:    _regPass2Ctrl,
                      obscure:      _obscureReg,
                      onToggle:     () => setState(() => _obscureReg = !_obscureReg),
                      onSubmit:     _loading ? null : _register,
                      loading:      _loading,
                      hintUsername: loc.fieldUsername,
                      hintEmail:    loc.fieldEmail,
                      hintPass:     loc.fieldPassword,
                      hintPass2:    loc.fieldRepeatPassword,
                      labelBtn:     loc.btnRegister),
                  ]),
            )),
        )])));
  }

  Widget _buildTabBar() {
    final loc = context.watch<LanguageProvider>().loc;
    return Container(
      margin: const EdgeInsets.fromLTRB(22, 20, 22, 0),
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border)),
      child: TabBar(
        controller: _tabCtrl,
        onTap: (_) => setState(() {}),
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(colors: [_accentL, _accent, _accentD]),
          boxShadow: [BoxShadow(color: _accent.withAlpha(80), blurRadius: 10)]),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white38,
        labelStyle: const TextStyle(fontWeight: FontWeight.w800,
            fontSize: 13.5, letterSpacing: 0.5),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500,
            fontSize: 13.5),
        indicatorPadding: const EdgeInsets.all(4),
        tabs: [Tab(text: loc.tabLogin), Tab(text: loc.tabRegister)],
      ));
  }

  // Vista previa de los modos de juego
  Widget _buildFeatures() {
    const items = [
      ('🧩', 'Puzzles'), ('🚩', 'Banderas'), ('🏛️', 'Capitales'),
      ('🌍', 'Worldle'), ('📊', 'Población'),
    ];
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6, runSpacing: 6,
      children: [
        for (final it in items)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _card.withAlpha(220),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _border)),
            child: Text('${it.$1} ${it.$2}', style: TextStyle(
                color: Colors.white.withAlpha(170),
                fontSize: 11.5, fontWeight: FontWeight.w700))),
      ]);
  }

  Widget _buildFooter() {
    final loc = context.watch<LanguageProvider>().loc;
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 30, height: 1, color: Colors.white.withAlpha(15)),
      const SizedBox(width: 12),
      Text(loc.safePrivate,
          style: TextStyle(color: Colors.white.withAlpha(35),
              fontSize: 11, letterSpacing: 0.8)),
      const SizedBox(width: 12),
      Container(width: 30, height: 1, color: Colors.white.withAlpha(15)),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _LoginForm extends StatelessWidget {
  final TextEditingController emailCtrl, passCtrl;
  final bool obscure, loading;
  final VoidCallback onToggle, onForgot;
  final VoidCallback? onSubmit;
  final String hintEmail, hintPass, labelForgot, labelBtn;

  const _LoginForm({
    required this.emailCtrl,   required this.passCtrl,
    required this.obscure,     required this.onToggle,
    required this.onForgot,    required this.onSubmit,
    required this.loading,
    required this.hintEmail,   required this.hintPass,
    required this.labelForgot, required this.labelBtn,
  });

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _LzField(ctrl: emailCtrl, hint: hintEmail,
        icon: Icons.alternate_email_rounded,
        keyboardType: TextInputType.emailAddress),
    const SizedBox(height: 14),
    _LzField(ctrl: passCtrl, hint: hintPass,
        icon: Icons.lock_outline_rounded,
        obscure: obscure, onToggle: onToggle),
    Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: onForgot,
        style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6)),
        child: Text(labelForgot,
            style: const TextStyle(color: Color(0xFF42A5F5),
                fontSize: 12, fontWeight: FontWeight.w600)))),
    const SizedBox(height: 8),
    _LzButton(label: labelBtn, onTap: onSubmit, loading: loading),
  ]);
}

// ─────────────────────────────────────────────────────────────────────────────
class _RegisterForm extends StatelessWidget {
  final TextEditingController usernameCtrl, emailCtrl, passCtrl, pass2Ctrl;
  final bool obscure, loading;
  final VoidCallback onToggle;
  final VoidCallback? onSubmit;
  final String hintUsername, hintEmail, hintPass, hintPass2, labelBtn;

  const _RegisterForm({
    required this.usernameCtrl,  required this.emailCtrl,
    required this.passCtrl,      required this.pass2Ctrl,
    required this.obscure,       required this.onToggle,
    required this.onSubmit,      required this.loading,
    required this.hintUsername,  required this.hintEmail,
    required this.hintPass,      required this.hintPass2,
    required this.labelBtn,
  });

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    _LzField(ctrl: usernameCtrl, hint: hintUsername,
        icon: Icons.person_outline_rounded),
    const SizedBox(height: 12),
    _LzField(ctrl: emailCtrl, hint: hintEmail,
        icon: Icons.alternate_email_rounded,
        keyboardType: TextInputType.emailAddress),
    const SizedBox(height: 12),
    _LzField(ctrl: passCtrl, hint: hintPass,
        icon: Icons.lock_outline_rounded,
        obscure: obscure, onToggle: onToggle),
    const SizedBox(height: 12),
    _LzField(ctrl: pass2Ctrl, hint: hintPass2,
        icon: Icons.lock_outline_rounded, obscure: obscure),
    const SizedBox(height: 20),
    _LzButton(label: labelBtn, onTap: onSubmit, loading: loading),
  ]);
}

// ─────────────────────────────────────────────────────────────────────────────
//  _LzField — usa hintText en lugar de labelText para evitar el bug
//  de FloatingLabel con obscureText en Flutter
// ─────────────────────────────────────────────────────────────────────────────
class _LzField extends StatelessWidget {
  final TextEditingController ctrl;
  final String hint;
  final IconData icon;
  final bool obscure;
  final VoidCallback? onToggle;
  final TextInputType keyboardType;

  const _LzField({
    required this.ctrl,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.onToggle,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: ctrl,
    obscureText: obscure,
    keyboardType: keyboardType,
    style: const TextStyle(
        color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w500),
    cursorColor: const Color(0xFF1A7FD4),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withAlpha(50), fontSize: 13.5),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 14, right: 10),
        child: Icon(icon, color: Colors.white.withAlpha(70), size: 19)),
      prefixIconConstraints: const BoxConstraints(minWidth: 48),
      suffixIcon: onToggle != null
          ? IconButton(
              icon: Icon(
                obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.white.withAlpha(60), size: 18),
              onPressed: onToggle)
          : null,
      filled: true,
      fillColor: Colors.white.withAlpha(8),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF1A3A5C), width: 1)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF1A7FD4), width: 1.8)),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ));
}

// ─────────────────────────────────────────────────────────────────────────────
class _LzButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  const _LzButton(
      {required this.label, required this.onTap, required this.loading});

  @override
  Widget build(BuildContext context) => SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: onTap == null
              ? LinearGradient(colors: [
                  Colors.white.withAlpha(15),
                  Colors.white.withAlpha(8),
                ])
              : const LinearGradient(
                  colors: [
                    Color(0xFF42A5F5),
                    Color(0xFF1A7FD4),
                    Color(0xFF0D5EA0),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
          boxShadow: onTap != null
              ? [
                  BoxShadow(
                      color: const Color(0xFF1A7FD4).withAlpha(90),
                      blurRadius: 18,
                      offset: const Offset(0, 5))
                ]
              : null),
        child: ElevatedButton(
          onPressed: loading ? null : onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15))),
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white))
              : Text(label,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.0)),
        )));
}