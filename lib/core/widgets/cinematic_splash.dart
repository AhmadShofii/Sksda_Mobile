import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CinematicSplash extends StatefulWidget {
  const CinematicSplash({super.key});
  @override
  State<CinematicSplash> createState() => _CinematicSplashState();
}

class _CinematicSplashState extends State<CinematicSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 1450));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.value == 0) {
      _controller.forward();
    }
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Widget reveal(Widget child, double start, double end, {bool logo = false}) {
    final animation = CurvedAnimation(parent: _controller,
      curve: Interval(start, end, curve: Curves.easeOutCubic));
    return FadeTransition(opacity: animation, child: logo
      ? ScaleTransition(scale: Tween<double>(begin: .84, end: 1).animate(animation), child: child)
      : SlideTransition(position: Tween<Offset>(begin: const Offset(0,.18), end: Offset.zero).animate(animation), child: child));
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Scaffold(backgroundColor: const Color(0xFF082752), body: Stack(
      fit: StackFit.expand, children: [
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF082752), Color(0xFF0C3875), AppColors.primaryBlue]))),
        AnimatedBuilder(animation: _controller, builder: (_, child) => CustomPaint(
          painter: _AmbientPainter(_controller.value))),
        SafeArea(child: LayoutBuilder(builder: (context, constraints) =>
          SingleChildScrollView(child: ConstrainedBox(constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                reveal(ClipRRect(borderRadius: BorderRadius.circular(28), child: SizedBox(width: 116, height: 116,
                  child: Stack(fit: StackFit.expand, children: [
                    const ColoredBox(color: Colors.white),
                    Padding(padding: const EdgeInsets.all(12), child: Image.asset('assets/images/logo_bksda.png', fit: BoxFit.contain)),
                    if (!reduced) AnimatedBuilder(animation: _controller, builder: (_, child) => Positioned(
                      left: -80 + 260 * _controller.value, top: -30, bottom: -30, width: 40,
                      child: Transform.rotate(angle: .35, child: const DecoratedBox(decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Colors.transparent, Color(0x55FFFFFF), Colors.transparent])))))),
                  ]))), 0, .55, logo: true),
                const SizedBox(height: 24),
                reveal(const Text('E-OFFICE', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: 3)), .25, .75),
                const SizedBox(height: 8),
                reveal(const Text('BKSDA JAWA TENGAH', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFD1E8FF), fontSize: 12, letterSpacing: 1.5)), .4, .85),
                const SizedBox(height: 20),
                reveal(const Text('Digitalisasi Administrasi Konservasi', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFD1E8FF), fontSize: 12)), .5, 1),
                const SizedBox(height: 44),
                SizedBox(width: 90, child: LinearProgressIndicator(value: reduced ? .5 : null, minHeight: 3, color: const Color(0xFFD1E8FF), backgroundColor: const Color(0x33FFFFFF), semanticsLabel: 'Menyiapkan aplikasi')),
                const SizedBox(height: 12),
                const Text('Menyiapkan aplikasi...', style: TextStyle(color: Color(0xFFD1E8FF), fontSize: 12)),
              ])))))),
      ]));
  }
}

class _AmbientPainter extends CustomPainter {
  final double progress;
  const _AmbientPainter(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .38);
    final radius = size.width * .65;
    canvas.drawCircle(center, radius, Paint()..shader = RadialGradient(colors: [Color.fromRGBO(128,189,255,.18 * progress), Colors.transparent]).createShader(Rect.fromCircle(center: center, radius: radius)));
    final paint = Paint()..color = Color.fromRGBO(209,232,255,.13 * progress)..style = PaintingStyle.stroke..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(size.width, size.height), size.width * (.55 + i * .18) * (.75 + .25 * progress), paint);
    }
  }
  @override
  bool shouldRepaint(covariant _AmbientPainter oldDelegate) => oldDelegate.progress != progress;
}
