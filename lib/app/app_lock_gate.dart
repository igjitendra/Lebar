import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:local_auth/local_auth.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class AppLockService {
  const AppLockService._();

  static final _auth = LocalAuthentication();
  static const _channel = MethodChannel('lebar_book/security');

  static Future<void> setSecure(bool secure) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod('setSecure', {'secure': secure});
    } catch (e) {
      debugPrint('setSecure error: $e');
    }
  }

  static Future<bool> isBiometricAvailable() async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return false;
      final canCheck = await _auth.canCheckBiometrics;
      final list = await _auth.getAvailableBiometrics();
      return canCheck || list.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}

class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.child});

  static final ValueNotifier<bool> isLockedNotifier = ValueNotifier<bool>(
    false,
  );

  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  bool _locked = false;
  bool _prompting = false;
  bool _wrongPin = false;
  final _pinController = TextEditingController();
  late final AnimationController _shake;

  void _setLocked(bool value) {
    _locked = value;
    AppLockGate.isLockedNotifier.value = value;
  }

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    final settings = context.read<SettingsController>();
    if (settings.appLockEnabled) {
      _setLocked(true);
    } else {
      AppLockGate.isLockedNotifier.value = false;
    }
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final s = context.read<SettingsController>();
      if (s.appLockEnabled) {
        AppLockService.setSecure(true);
        setState(() => _setLocked(true));
        _tryBiometric();
      } else {
        AppLockGate.isLockedNotifier.value = false;
      }
    });
  }

  @override
  void dispose() {
    AppLockGate.isLockedNotifier.value = false;
    WidgetsBinding.instance.removeObserver(this);
    _pinController.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final settings = context.read<SettingsController>();
    if (!settings.appLockEnabled) {
      AppLockGate.isLockedNotifier.value = false;
      return;
    }

    if (state == AppLifecycleState.paused && !_prompting) {
      setState(() {
        _setLocked(true);
        _wrongPin = false;
        _pinController.clear();
      });
    } else if (state == AppLifecycleState.resumed && _locked && !_prompting) {
      _tryBiometric();
    }
  }

  Future<void> _tryBiometric() async {
    if (_prompting || !mounted) return;
    final settings = context.read<SettingsController>();
    if (!settings.appLockEnabled) {
      setState(() => _setLocked(false));
      return;
    }

    _prompting = true;
    final available = await AppLockService.isBiometricAvailable();
    if (!available) {
      _prompting = false;
      if (!settings.hasPin && mounted) {
        setState(() => _setLocked(false));
      }
      return;
    }

    final ok = await AppLockService.authenticate(
      settings.strings.enterPinTitle,
    );
    _prompting = false;
    if (ok && mounted) {
      setState(() => _setLocked(false));
    }
  }

  void _checkPin(SettingsController settings, String value) {
    setState(() => _wrongPin = false);
    if (value.length < 4) return;
    if (settings.verifyPin(value)) {
      HapticFeedback.mediumImpact();
      setState(() {
        _setLocked(false);
        _wrongPin = false;
      });
      _pinController.clear();
    } else {
      HapticFeedback.vibrate();
      setState(() => _wrongPin = true);
      _pinController.clear();
      if (!MediaQuery.disableAnimationsOf(context)) {
        _shake.forward(from: 0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final strings = settings.strings;
    final pinLen = _pinController.text.length;

    return Stack(
      children: [
        widget.child,
        if (_locked && settings.appLockEnabled)
          Positioned.fill(
            child: Material(
              color: context.colors.surface,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: context.colors.primary.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          LucideIcons.lock,
                          size: 32,
                          color: context.colors.primary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        strings.enterPinTitle,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (settings.hasPin) ...[
                        AnimatedBuilder(
                          animation: _shake,
                          builder: (context, child) {
                            final dx =
                                math.sin(_shake.value * math.pi * 6) *
                                8 *
                                (1 - _shake.value);
                            return Transform.translate(
                              offset: Offset(dx, 0),
                              child: child,
                            );
                          },
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (var i = 0; i < 4; i++)
                                    AnimatedContainer(
                                      duration: Express.fast,
                                      width: 14,
                                      height: 14,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _wrongPin
                                            ? context.tokens.absent
                                            : (i < pinLen
                                                  ? context.colors.primary
                                                  : context.tokens.muted
                                                        .withValues(
                                                          alpha: 0.25,
                                                        )),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              SizedBox(
                                width: 200,
                                child: TextField(
                                  controller: _pinController,
                                  keyboardType: TextInputType.number,
                                  obscureText: true,
                                  maxLength: 4,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    letterSpacing: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: '••••',
                                    counterText: '',
                                    errorText: _wrongPin
                                        ? strings.wrongPin
                                        : null,
                                  ),
                                  onChanged: (v) => _checkPin(settings, v),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      ExpressSquish(
                        haptic: true,
                        onTap: _tryBiometric,
                        child: FilledButton.icon(
                          onPressed: _tryBiometric,
                          icon: const Icon(LucideIcons.fingerprint, size: 18),
                          label: Text(strings.unlockBiometric),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
