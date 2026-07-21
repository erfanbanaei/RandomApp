import 'package:flutter/material.dart';
import 'home_screen.dart';

/// A short, elegant launch animation shown once on cold start. It reveals
/// the app mark + wordmark over the same dark brand color the native splash
/// uses, so the hand-off from the OS splash is seamless, then fades to home.
///
/// Kept intentionally brief (~1.1s total) so it reads as polish, not delay.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  // Fixed to the brand dark tone regardless of the (later) app theme, so it
  // matches the native launch screen with no flash on either end.
  static const _bg = Color(0xFF0B0D12);
  static const _gold = Color(0xFFF2B705);

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _goHome();
    });
  }

  void _goHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _interval(double begin, double end, {Curve curve = Curves.easeOut}) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: curve),
    ).value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final logoT = _interval(0.0, 0.55, curve: Curves.easeOutBack);
            final logoFade = _interval(0.0, 0.4);
            final wordFade = _interval(0.4, 0.8);
            final wordShift = (1 - _interval(0.4, 0.85)) * 12;
            // Opacity is applied only to leaf widgets (image, text), and
            // fades are baked into colors via alpha, so no Opacity ever wraps
            // a BoxShadow — that combination trips an Impeller validation
            // error under the Vulkan backend. The exit fade is handled by the
            // route's own FadeTransition on hand-off to home.
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.scale(
                  scale: 0.85 + logoT * 0.15,
                  child: Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: _gold.withValues(alpha: 0.30 * logoFade),
                          blurRadius: 40,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Opacity(
                        opacity: logoFade,
                        child: Image.asset('assets/logo.png', fit: BoxFit.cover),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Transform.translate(
                  offset: Offset(0, wordShift),
                  child: Text(
                    'Random',
                    style: TextStyle(
                      color: const Color(0xFFF5F6F8).withValues(alpha: wordFade),
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: 34,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _gold.withValues(alpha: wordFade),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
