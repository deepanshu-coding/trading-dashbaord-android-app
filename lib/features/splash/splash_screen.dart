import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/session_provider.dart';
import '../../widgets/enalisis_logo.dart';
import '../onboarding/api_setup_screen.dart';
import '../shell/main_shell.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _subsidiaryFade;
  late final Animation<double> _taglineFade;

  bool _minimumTimeElapsed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack)),
    );
    _logoFade = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.35, curve: Curves.easeIn));
    _subsidiaryFade = CurvedAnimation(parent: _controller, curve: const Interval(0.45, 0.75, curve: Curves.easeIn));
    _taglineFade = CurvedAnimation(parent: _controller, curve: const Interval(0.75, 1.0, curve: Curves.easeIn));

    _controller.forward().whenComplete(() {
      _minimumTimeElapsed = true;
      _tryNavigate();
    });

    // Kick the session bootstrap off immediately so it overlaps the animation
    // instead of adding to perceived launch time.
    Future.microtask(() => ref.read(sessionControllerProvider));
  }

  void _tryNavigate() {
    if (_navigated || !_minimumTimeElapsed) return;
    final session = ref.read(sessionControllerProvider);
    session.when(
      data: (hasCredentials) => _go(hasCredentials),
      loading: () {}, // will be retried by the listener below
      error: (_, __) => _go(false),
    );
  }

  void _go(bool hasCredentials) {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => hasCredentials ? const MainShell() : const ApiSetupScreen(isFirstRun: true),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Re-attempt navigation once the session future resolves, in case it
    // was still loading when the animation finished.
    ref.listen(sessionControllerProvider, (previous, next) {
      next.whenData((hasCredentials) {
        if (_minimumTimeElapsed) _go(hasCredentials);
      });
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Column(
              children: [
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: const EnalisisLogoMark(size: 132),
                  ),
                ),
                const SizedBox(height: 20),
                FadeTransition(
                  opacity: _logoFade,
                  child: const EnalisisWordmark(fontSize: 30),
                ),
                const Spacer(flex: 2),
                FadeTransition(
                  opacity: _subsidiaryFade,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'EnaLisis is a wholly owned subsidiary of\nD.P. Sharma & Co.\n(Formerly EnaLisis Co.)',
                      textAlign: TextAlign.center,
                      style: AppTheme.sans(size: 13, weight: FontWeight.w500, color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FadeTransition(
                  opacity: _taglineFade,
                  child: Text(
                    'Trust, Transparency and Growth.',
                    style: AppTheme.serif(size: 15, weight: FontWeight.w600, color: AppColors.brandBlueLight),
                  ),
                ),
                const Spacer(flex: 3),
              ],
            );
          },
        ),
      ),
    );
  }
}
