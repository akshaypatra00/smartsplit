import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/animations.dart';
import '../core/app_config.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../services/serverpod_client.dart';
import '../services/session_storage.dart';
import 'groups_home_screen.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String name;
  final String email;
  final String password;

  const OtpVerificationScreen({
    super.key,
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _secondsLeft = 30;
  Timer? _timer;
  bool _sending = true;
  bool _verifying = false;
  bool _sentViaEmail = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _sendOtp();
  }

  Future<void> _sendOtp() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      if (AppConfig.useRemoteBackend) {
        final sent = await serverpodClient.auth.sendOtp(email: widget.email);
        if (!mounted) return;
        setState(() {
          _sentViaEmail = sent;
          _sending = false;
        });
      } else {
        await Future.delayed(const Duration(milliseconds: 400));
        if (!mounted) return;
        setState(() {
          _sentViaEmail = false;
          _sending = false;
        });
      }
      _startResendTimer();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _startResendTimer() {
    _secondsLeft = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _enteredCode => _controllers.map((c) => c.text).join();

  Future<void> _verifyAndCreateAccount() async {
    final code = _enteredCode;
    if (code.length < 6) {
      setState(() => _error = 'Please enter all 6 digits.');
      return;
    }

    setState(() {
      _verifying = true;
      _error = null;
    });

    try {
      AppUser user;
      if (AppConfig.useRemoteBackend) {
        final res = await serverpodClient.auth.verifyOtpAndSignUp(
          name: widget.name,
          email: widget.email,
          password: widget.password,
          otpCode: code,
        );
        user = AppUser(id: res.userId, name: res.name, email: res.email);
        ref.read(currentUserProvider.notifier).state = user;
        await SessionStorage.saveUser(user);
        await ref.read(appDataProvider.notifier).loadFromServer(user.id);
      } else {
        user = AppUser(id: 4, name: widget.name, email: widget.email);
        ref.read(currentUserProvider.notifier).state = user;
        await SessionStorage.saveUser(user);
        ref.read(appDataProvider.notifier).loadDemoData();
      }

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        smoothRoute(const GroupsHomeScreen()),
        (_) => false,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Email verified! Welcome, ${user.name}.'),
          backgroundColor: AppTheme.owedGreen,
        ),
      );
    } catch (e) {
      HapticFeedback.heavyImpact();
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _verifying = false;
      });
    }
  }

  void _onDigitChanged(int index, String value) {
    setState(() => _error = null);
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    if (_enteredCode.length == 6 && !_verifying) {
      _verifyAndCreateAccount();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const HeaderBackButton(),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'VERIFY EMAIL',
                          style: AppTheme.displayTitle(size: 32),
                        ),
                        const HeaderSquares(),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Enter the 6-digit code sent to ${widget.email}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 20),
                    BrutalCard(
                      color: AppTheme.gold,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(
                            _sending
                                ? Icons.hourglass_top_rounded
                                : Icons.mark_email_read_outlined,
                            size: 20,
                            color: AppTheme.ink,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _sending
                                  ? 'Sending verification code...'
                                  : (_error != null
                                      ? 'Could not send verification email.'
                                      : (_sentViaEmail
                                          ? 'Check your inbox (and spam) for the 6-digit code.'
                                          : 'Check the server console for the 6-digit code.')),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (i) {
                        final filled = _controllers[i].text.isNotEmpty;
                        return Container(
                          width: 48,
                          height: 58,
                          decoration: BoxDecoration(
                            color: filled ? AppTheme.sandTint : Colors.white,
                            border: Border.all(
                              color: _error != null
                                  ? AppTheme.oweRed
                                  : AppTheme.ink,
                              width: filled ? 2.4 : 1.8,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: AppTheme.ink,
                                offset: Offset(2, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _controllers[i],
                            focusNode: _focusNodes[i],
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            maxLength: 1,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.ink,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              counterText: '',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (v) => _onDigitChanged(i, v),
                          ),
                        );
                      }),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.oweRed,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 28),
                    Center(
                      child: _secondsLeft > 0
                          ? Text(
                              'Resend code in 00:${_secondsLeft.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                color: AppTheme.textMuted,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : TextButton(
                              onPressed: _sending
                                  ? null
                                  : () {
                                      for (final c in _controllers) {
                                        c.clear();
                                      }
                                      _sendOtp();
                                      _focusNodes.first.requestFocus();
                                    },
                              child: const Text(
                                'RESEND OTP',
                                style: TextStyle(
                                  color: AppTheme.ink,
                                  fontWeight: FontWeight.w900,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
              child: BrutalActionButton(
                label: 'VERIFY & CREATE ACCOUNT',
                icon: Icons.check_rounded,
                loading: _verifying || _sending,
                onPressed: _verifyAndCreateAccount,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
