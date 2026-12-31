import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/app_config.dart';
import 'core/theme.dart';
import 'providers/app_providers.dart';
import 'screens/splash_screen.dart';
import 'services/serverpod_client.dart';

void main() {
  runApp(const ProviderScope(child: SplitSmartApp()));
}

class SplitSmartApp extends ConsumerStatefulWidget {
  const SplitSmartApp({super.key});

  @override
  ConsumerState<SplitSmartApp> createState() => _SplitSmartAppState();
}

class _SplitSmartAppState extends ConsumerState<SplitSmartApp>
    with WidgetsBindingObserver {
  Timer? _presenceTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _presenceTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      _pingOnline();
    });
  }

  @override
  void dispose() {
    _presenceTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _pingOnline() async {
    final user = ref.read(currentUserProvider);
    if (user == null || !AppConfig.useRemoteBackend) return;
    try {
      await serverpodClient.chat.pingPresence(user.id);
    } catch (_) {}
  }

  Future<void> _markOffline() async {
    final user = ref.read(currentUserProvider);
    if (user == null || !AppConfig.useRemoteBackend) return;
    try {
      await serverpodClient.chat.markOffline(user.id);
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _pingOnline();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _markOffline();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(isDarkModeProvider);
    return MaterialApp(
      title: 'SplitSmart',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
