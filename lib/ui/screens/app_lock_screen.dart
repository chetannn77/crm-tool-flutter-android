import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../state/crm_controller.dart';
import '../widgets/crm_widgets.dart';

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({super.key, required this.controller});
  final CrmController controller;

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final _pinCtrl = TextEditingController();
  bool _busy = false;
  bool _biometricAvailable = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final cfg = await widget.controller.appLock.getConfig(
      widget.controller.userId,
    );
    final bioSupported = await widget.controller.appLock.canUseBiometrics();
    if (mounted) {
      setState(
        () => _biometricAvailable =
            (cfg?.biometricEnabled ?? false) && bioSupported,
      );
    }
  }

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    setState(() {
      _busy = true;
      _error = '';
    });
    try {
      await widget.controller.unlockWithPin(_pinCtrl.text);
    } catch (e) {
      setState(() {
        _error = e.toString().replaceFirst('FormatException: ', '');
        _pinCtrl.clear();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BrandHeader(
                        companyName: widget.controller.profile.displayName,
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Workspace Locked',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Enter your App Lock PIN for ${widget.controller.userEmail}.',
                        style: TextStyle(color: p.muted, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _pinCtrl,
                        autofocus: true,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        onSubmitted: (_) => _unlock(),
                        decoration: const InputDecoration(
                          labelText: '4–6 digit PIN',
                          counterText: '',
                        ),
                      ),
                      if (_error.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          _error,
                          style: TextStyle(color: p.danger, fontSize: 13),
                        ),
                      ],
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: _busy ? null : _unlock,
                        icon: const Icon(Icons.lock_open_rounded),
                        label: const Text('Unlock Workspace'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                      if (_biometricAvailable) ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _busy
                              ? null
                              : () => widget.controller.unlockWithBiometric(),
                          icon: const Icon(Icons.fingerprint_rounded),
                          label: const Text('Unlock with Biometrics'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () =>
                            widget.controller.forgotPinResetAndSignOut(),
                        child: const Text('Forgot PIN? Sign out & reset'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
