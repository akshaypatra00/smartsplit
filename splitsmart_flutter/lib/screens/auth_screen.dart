import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/animations.dart';
import '../core/app_config.dart';
import '../core/illustrations.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../services/serverpod_client.dart';
import '../services/session_storage.dart';
import 'groups_home_screen.dart';
import 'otp_verification_screen.dart';

/// Matches PDF Pages 2 & 3:
/// Warm Gold top banner with SplitSmart logo + `SPLITSMART` wordmark,
/// `CREATE ACCOUNT` / `WELCOME BACK` + 2-square pixel accent,
/// sharp bordered inputs, Coral `SEND OTP & CONTINUE` / `LOG IN` button
/// with dark `→` square, `or`, and `TRY DEMO MODE (NO SERVER NEEDED)`.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _isSignUp = false;
  bool _loading = false;
  bool _obscurePassword = true;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitAuth() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _showError('Please enter a valid email (e.g. name@gmail.com).');
      return;
    }
    if (password.length < 6) {
      _showError('Password must be at least 6 characters.');
      return;
    }

    if (_isSignUp) {
      Navigator.of(context).push(
        smoothRoute(
          OtpVerificationScreen(
            name: name.isEmpty ? email.split('@').first : name,
            email: email,
            password: password,
          ),
        ),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      AppUser user;
      if (AppConfig.useRemoteBackend) {
        final res = await serverpodClient.auth.signIn(
          email: email,
          password: password,
        );
        user = AppUser(id: res.userId, name: res.name, email: res.email);
      } else {
        user = AppUser(
          id: 4,
          name: name.isEmpty ? 'Ravi' : name,
          email: email,
        );
      }

      ref.read(currentUserProvider.notifier).state = user;
      await SessionStorage.saveUser(user);
      if (AppConfig.useRemoteBackend) {
        await ref.read(appDataProvider.notifier).loadFromServer(user.id);
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        smoothRoute(const GroupsHomeScreen()),
      );
    } catch (e) {
      _showError(_friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _friendlyError(Object e) {
    final msg = e.toString().replaceFirst('Exception: ', '');
    if (msg.contains('timed out') || msg.contains('SocketException')) {
      return 'Cannot reach server at ${AppConfig.serverUrl}';
    }
    return msg;
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppTheme.oweRed,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CurvedGoldHeader(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppIllustrations.splitSmartLogo(size: 48),
                      const SizedBox(width: 14),
                      Text(
                        'SPLITSMART',
                        style: AppTheme.displayTitle(size: 32).copyWith(
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          _isSignUp ? 'CREATE ACCOUNT' : 'WELCOME BACK',
                          key: ValueKey(_isSignUp),
                          style: AppTheme.displayTitle(size: 28),
                        ),
                      ),
                      const HeaderSquares(secondColor: AppTheme.coral),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 32),
              child: FadeSlideIn(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: _isSignUp
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const _FieldLabel('FULL NAME'),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _nameController,
                                  textCapitalization:
                                      TextCapitalization.words,
                                  decoration: const InputDecoration(
                                    hintText: 'Ravi',
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                    const _FieldLabel('EMAIL'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'ravi@email.com',
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _FieldLabel('PASSWORD'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        hintText: 'Minimum 6 characters',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppTheme.textMuted,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    BrutalActionButton(
                      label: _isSignUp ? 'SEND OTP & CONTINUE' : 'LOG IN',
                      icon: Icons.arrow_forward_rounded,
                      loading: _loading,
                      onPressed: _submitAuth,
                    ),
                    const SizedBox(height: 14),
                    const Center(
                      child: Text(
                        'or',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: _loading
                          ? null
                          : () {
                              AppConfig.useRemoteBackend = false;
                              final user = AppUser(
                                id: 4,
                                name: _nameController.text.trim().isEmpty
                                    ? 'Ravi'
                                    : _nameController.text.trim(),
                                email: _emailController.text.trim().isEmpty
                                    ? 'ravi@email.com'
                                    : _emailController.text.trim(),
                              );
                              ref.read(currentUserProvider.notifier).state =
                                  user;
                              ref.read(appDataProvider.notifier).loadDemoData();
                              Navigator.of(context).pushReplacement(
                                smoothRoute(const GroupsHomeScreen()),
                              );
                            },
                      child: const Text('TRY DEMO MODE (NO SERVER NEEDED)'),
                    ),
                    const SizedBox(height: 44),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isSignUp
                              ? 'Already have an account? '
                              : 'New here? ',
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _isSignUp = !_isSignUp),
                          child: Text(
                            _isSignUp ? 'Log in' : 'Create account',
                            style: const TextStyle(
                              color: AppTheme.ink,
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.4,
        color: AppTheme.ink,
      ),
    );
  }
}
