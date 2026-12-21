import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/utils/contact_utils.dart';
import '../../state/crm_controller.dart';
import '../widgets/crm_widgets.dart';

enum _AuthMode { signIn, signUp, forgotPassword }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.controller});
  final CrmController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  _AuthMode _mode = _AuthMode.signIn;
  bool _obscure = true;
  bool _busy = false;
  String _error = '';
  String _info = '';

  @override
  void dispose() {
    _companyCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = '';
      _info = '';
    });
    try {
      if (widget.controller.recoveryMode) {
        if (_passwordCtrl.text != _confirmCtrl.text) {
          throw const FormatException('Passwords do not match.');
        }
        await widget.controller.updatePassword(_passwordCtrl.text);
        return;
      }

      switch (_mode) {
        case _AuthMode.signIn:
          await widget.controller.signIn(_emailCtrl.text, _passwordCtrl.text);
        case _AuthMode.signUp:
          final immediate = await widget.controller.signUp(
            email: _emailCtrl.text,
            password: _passwordCtrl.text,
            companyName: _companyCtrl.text,
          );
          if (!immediate && mounted) {
            setState(() {
              _info =
                  'Account created! Check your inbox to confirm your email, then sign in.';
              _mode = _AuthMode.signIn;
            });
          }
        case _AuthMode.forgotPassword:
          await widget.controller.sendPasswordReset(_emailCtrl.text);
          if (mounted) {
            setState(
              () => _info =
                  'Password reset link sent to ${_emailCtrl.text.trim()}.',
            );
          }
      }
    } catch (e) {
      setState(() => _error = ContactUtils.friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hasCloud = AppConfig.hasSupabase;
    final recovery = widget.controller.recoveryMode;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const BrandHeader(companyName: 'CRM TOOL'),
                        const SizedBox(height: 18),
                        Text(
                          recovery
                              ? 'Set New Password'
                              : _mode == _AuthMode.signUp
                              ? 'Create Workspace'
                              : _mode == _AuthMode.forgotPassword
                              ? 'Reset Password'
                              : 'Sign In',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          recovery
                              ? 'Choose a new password for your account.'
                              : 'Focused 6-stage client follow-ups & payment tracking.',
                          style: TextStyle(color: p.muted, fontSize: 13.5),
                        ),
                        const SizedBox(height: 16),
                        if (_error.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: p.dangerSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _error,
                              style: TextStyle(color: p.danger, fontSize: 13),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (_info.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: p.successSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _info,
                              style: TextStyle(color: p.success, fontSize: 13),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (hasCloud || recovery) ...[
                          if (_mode == _AuthMode.signUp && !recovery) ...[
                            TextFormField(
                              controller: _companyCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Company Name (Optional)',
                                hintText: 'e.g. Apex Interiors',
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (!recovery) ...[
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                hintText: 'you@business.com',
                              ),
                              validator: (v) => (v == null || !v.contains('@'))
                                  ? 'Enter a valid email address'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                          ],
                          if (_mode != _AuthMode.forgotPassword ||
                              recovery) ...[
                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _obscure,
                              decoration: InputDecoration(
                                labelText: recovery
                                    ? 'New Password'
                                    : 'Password',
                                suffixIcon: IconButton(
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                ),
                              ),
                              validator: (v) => (v == null || v.length < 8)
                                  ? 'Password must be at least 8 characters'
                                  : null,
                            ),
                          ],
                          if (recovery) ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _confirmCtrl,
                              obscureText: _obscure,
                              decoration: const InputDecoration(
                                labelText: 'Confirm Password',
                              ),
                            ),
                          ],
                          if (_mode == _AuthMode.signIn && !recovery)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => setState(() {
                                  _mode = _AuthMode.forgotPassword;
                                  _error = '';
                                  _info = '';
                                }),
                                child: const Text('Forgot password?'),
                              ),
                            )
                          else
                            const SizedBox(height: 14),
                          FilledButton(
                            onPressed: _busy ? null : _submit,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            child: _busy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    recovery
                                        ? 'Update Password'
                                        : _mode == _AuthMode.signUp
                                        ? 'Create Account'
                                        : _mode == _AuthMode.forgotPassword
                                        ? 'Send Reset Link'
                                        : 'Sign In',
                                  ),
                          ),
                          if (!recovery) ...[
                            const SizedBox(height: 8),
                            if (_mode == _AuthMode.signIn)
                              TextButton(
                                onPressed: () => setState(() {
                                  _mode = _AuthMode.signUp;
                                  _error = '';
                                }),
                                child: const Text(
                                  'New business? Create an account',
                                ),
                              )
                            else
                              TextButton(
                                onPressed: () => setState(() {
                                  _mode = _AuthMode.signIn;
                                  _error = '';
                                }),
                                child: const Text('Back to Sign In'),
                              ),
                          ],
                          const Divider(height: 24),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: p.surfaceSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Running in standalone on-device mode. Configure SUPABASE_URL & SUPABASE_ANON_KEY to enable cloud multi-device sync.',
                              style: TextStyle(color: p.muted, fontSize: 12.5),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        OutlinedButton.icon(
                          onPressed: _busy
                              ? null
                              : () => widget.controller.enterLocalWorkspace(),
                          icon: const Icon(Icons.smartphone_outlined),
                          label: const Text('Use Local Offline Workspace'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                        ),
                      ],
                    ),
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
