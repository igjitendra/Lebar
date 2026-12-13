import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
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

  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  bool _locked = false;
  bool _prompting = false;
  bool _wrongPin = false;
  final _pinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final settings = context.read<SettingsController>();
      if (settings.appLockEnabled) {
        AppLockService.setSecure(true);
        setState(() => _locked = true);
        _tryBiometric();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pinController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final settings = context.read<SettingsController>();
    if (!settings.appLockEnabled) return;

    if (state == AppLifecycleState.paused && !_prompting) {
      setState(() {
        _locked = true;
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
      setState(() => _locked = false);
      return;
    }

    _prompting = true;
    final available = await AppLockService.isBiometricAvailable();
    if (!available) {
      _prompting = false;
      if (!settings.hasPin && mounted) {
        setState(() => _locked = false);
      }
      return;
    }

    final ok = await AppLockService.authenticate(
      settings.strings.enterPinTitle,
    );
    _prompting = false;
    if (ok && mounted) {
      setState(() => _locked = false);
    }
  }

  void _checkPin(SettingsController settings, String value) {
    if (value.length < 4) return;
    if (settings.verifyPin(value)) {
      setState(() {
        _locked = false;
        _wrongPin = false;
      });
      _pinController.clear();
    } else {
      setState(() => _wrongPin = true);
      _pinController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final strings = settings.strings;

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
                        SizedBox(
                          width: 210,
                          child: TextField(
                            controller: _pinController,
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            maxLength: 4,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              letterSpacing: 10,
                              fontWeight: FontWeight.w800,
                            ),
                            decoration: InputDecoration(
                              hintText: '••••',
                              counterText: '',
                              errorText: _wrongPin ? strings.wrongPin : null,
                            ),
                            onChanged: (v) => _checkPin(settings, v),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      FilledButton.icon(
                        onPressed: _tryBiometric,
                        icon: const Icon(LucideIcons.fingerprint, size: 18),
                        label: Text(strings.unlockBiometric),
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
