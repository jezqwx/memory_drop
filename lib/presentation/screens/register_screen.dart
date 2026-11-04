import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_error_message.dart';
import '../widgets/auth_panel.dart';
import '../widgets/auth_theme_toggle.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isSubmitting = false;
  bool _showPassword = false;
  bool _showConfirmation = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_isSubmitting) return;
    final strings = AppLocalizations.of(context)!;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmation = _confirmPasswordController.text;
    if (email.isEmpty || password.isEmpty || confirmation.isEmpty) {
      setState(() => _error = strings.fieldRequired);
      return;
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      setState(() => _error = strings.invalidEmailFormat);
      return;
    }
    if (password != confirmation) {
      setState(() => _error = strings.passwordsDoNotMatch);
      return;
    }
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      await ref
          .read(authServiceProvider)
          .register(email: email, password: password);
    } catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(strings, error));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? Colors.white : const Color(0xFF111837);
    final muted = dark ? const Color(0xFFAEB4CB) : const Color(0xFF737D9D);
    final fieldFill = dark ? const Color(0xFF171D32) : const Color(0xFFF0F1FB);

    InputDecoration fieldDecoration({
      required String hint,
      required IconData icon,
      Widget? suffix,
    }) => authFieldDecoration(context, hint: hint, icon: icon, suffix: suffix)
        .copyWith(
          fillColor: fieldFill,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 15,
          ),
        );

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF090D1F) : const Color(0xFFF8F8FF),
      body: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF090D1F) : null,
          gradient: dark
              ? null
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFCFCFF), Color(0xFFF7F7FF)],
                ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: math.min(constraints.maxWidth, 460),
                    height: math.max(
                      constraints.maxHeight,
                      _error == null ? 760 : 840,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    key: const Key('auth_back'),
                                    tooltip: MaterialLocalizations.of(context)
                                        .backButtonTooltip,
                                    onPressed: () => context.go('/welcome'),
                                    icon: Icon(
                                      Icons.arrow_back_ios_new_rounded,
                                      size: 19,
                                      color: foreground,
                                    ),
                                  ),
                                  const AuthThemeToggle(),
                                ],
                              ),
                              const SizedBox(height: 9),
                              const Center(child: AuthLogo(size: 68)),
                              const SizedBox(height: 11),
                              Text(
                                strings.registerTitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: foreground,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 260,
                                  ),
                                  child: Text(
                                    strings.registerDescription,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 14,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              TextField(
                                key: const Key('register_email'),
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                textInputAction: TextInputAction.next,
                                enabled: !_isSubmitting,
                                decoration: fieldDecoration(
                                  hint: 'Email',
                                  icon: Icons.mail_outline_rounded,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                key: const Key('register_password'),
                                controller: _passwordController,
                                obscureText: !_showPassword,
                                autofillHints: const [
                                  AutofillHints.newPassword,
                                ],
                                textInputAction: TextInputAction.next,
                                enabled: !_isSubmitting,
                                decoration: fieldDecoration(
                                  hint: strings.passwordLabel,
                                  icon: Icons.lock_outline_rounded,
                                  suffix: IconButton(
                                    onPressed: _isSubmitting
                                        ? null
                                        : () => setState(
                                            () =>
                                                _showPassword = !_showPassword,
                                          ),
                                    icon: Icon(
                                      _showPassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                key: const Key('register_confirm_password'),
                                controller: _confirmPasswordController,
                                obscureText: !_showConfirmation,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _register(),
                                enabled: !_isSubmitting,
                                decoration: fieldDecoration(
                                  hint: strings.confirmPasswordLabel,
                                  icon: Icons.verified_user_outlined,
                                  suffix: IconButton(
                                    onPressed: _isSubmitting
                                        ? null
                                        : () => setState(
                                            () => _showConfirmation =
                                                !_showConfirmation,
                                          ),
                                    icon: Icon(
                                      _showConfirmation
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                    ),
                                  ),
                                ),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  _error!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              AuthPrimaryButton(
                                label: strings.createAccount,
                                onPressed: _isSubmitting ? null : _register,
                                loading: _isSubmitting,
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 30, bottom: 8),
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  strings.alreadyHaveAccount,
                                  style: TextStyle(color: muted, fontSize: 13),
                                ),
                                TextButton(
                                  onPressed: _isSubmitting
                                      ? null
                                      : () => context.go('/login'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: dark
                                        ? const Color(0xFFD9A0F3)
                                        : const Color(0xFF6957EC),
                                    padding: const EdgeInsets.only(left: 4),
                                    minimumSize: const Size(0, 40),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    strings.signIn,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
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
      ),
    );
  }
}
