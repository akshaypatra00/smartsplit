import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import '../core/app_config.dart';
import '../core/illustrations.dart';
import '../core/theme.dart';
import '../providers/app_providers.dart';
import '../services/session_storage.dart';
import 'auth_screen.dart';
import 'groups_home_screen.dart';

/// Animated SplitSmart Splash Screen matching PDF Page 1:
/// 1. Receipt emblem drops in with spring bounce
/// 2. Coral + Gold split-ribbon halves animate
/// 3. `SPLITSMART` wordmark slides up & fades in
/// 4. Lottie loading animation runs at the bottom while restoring session
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoScale = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );
    _logoSlide = Tween<Offset>(
      begin: const Offset(0, -0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.45, 0.9, curve: Curves.easeOut),
      ),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.45, 0.9, curve: Curves.easeOutCubic),
      ),
    );

    _ctrl.forward();
    _restoreSessionAndNavigate();
  }

  Future<void> _restoreSessionAndNavigate() async {
    final minSplash = Future.delayed(const Duration(milliseconds: 2100));
    final savedDark = await SessionStorage.loadDarkMode();
    ref.read(isDarkModeProvider.notifier).state = savedDark;
    final savedUser = await SessionStorage.loadUser();
    if (savedUser != null) {
      ref.read(currentUserProvider.notifier).state = savedUser;
      if (AppConfig.useRemoteBackend) {
        ref.read(appDataProvider.notifier).loadFromServer(savedUser.id);
      } else {
        ref.read(appDataProvider.notifier).loadDemoData();
      }
    }
    await minSplash;
    if (!mounted) return;
    final user = ref.read(currentUserProvider);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, __, ___) =>
            user == null ? const AuthScreen() : const GroupsHomeScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SlideTransition(
                    position: _logoSlide,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: AppIllustrations.splitSmartLogo(size: 136),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FadeTransition(
                    opacity: _textFade,
                    child: SlideTransition(
                      position: _textSlide,
                      child: Text(
                        'SPLITSMART',
                        style: AppTheme.displayTitle(size: 38).copyWith(
                          letterSpacing: 1.8,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 36,
              left: 0,
              right: 0,
              child: Center(
                child: Lottie.asset(
                  'assets/animations/loading.json',
                  width: 72,
                  height: 72,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
