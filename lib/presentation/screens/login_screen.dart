import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_error_message.dart';
import '../widgets/auth_panel.dart';
import '../widgets/auth_theme_toggle.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool _validEmail(AppLocalizations strings) {
    final value = _email.text.trim();
    if (value.isEmpty) {
      setState(() => _error = strings.fieldRequired);
      return false;
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value)) {
      setState(() => _error = strings.invalidEmailFormat);
      return false;
    }
    return true;
  }

  Future<void> _signIn() async {
    if (_busy) return;
    final strings = AppLocalizations.of(context)!;
    if (!_validEmail(strings)) return;
    if (_password.text.isEmpty) {
      setState(() => _error = strings.fieldRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authServiceProvider)
          .signIn(email: _email.text.trim(), password: _password.text);
    } catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(strings, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _googleSignIn() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).signInWithGoogle();
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = AppLocalizations.of(context)!.googleSignInError,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final strings = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: _email.text.trim());
    bool busy = false;
    bool sent = false;
    String? message;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, update) => AlertDialog(
          scrollable: true,
          title: Text(strings.resetPasswordTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.resetPasswordDescription),
              const SizedBox(height: 16),
              TextField(
                key: const Key('reset_email'),
                controller: controller,
                enabled: !busy && !sent,
                keyboardType: TextInputType.emailAddress,
                decoration: authFieldDecoration(
                  dialogContext,
                  hint: strings.emailLabel,
                  icon: Icons.mail_outline_rounded,
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: 12),
                Text(
                  message!,
                  style: TextStyle(
                    color: sent
                        ? Theme.of(dialogContext).colorScheme.primary
                        : Theme.of(dialogContext).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.of(dialogContext).pop(),
              child: Text(strings.close),
            ),
            if (!sent)
              TextButton(
                onPressed: busy
                    ? null
                    : () async {
                        final email = controller.text.trim();
                        if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                            .hasMatch(email)) {
                          update(() => message = strings.invalidEmailFormat);
                          return;
                        }
                        update(() {
                          busy = true;
                          message = null;
                        });
                        try {
                          await ref
                              .read(authServiceProvider)
                              .sendPasswordResetEmail(email);
                          if (dialogContext.mounted) {
                            update(() {
                              sent = true;
                              message = strings.resetEmailSent;
                            });
                          }
                        } catch (error) {
                          if (dialogContext.mounted) {
                            update(
                              () => message = authErrorMessage(strings, error),
                            );
                          }
                        } finally {
                          if (dialogContext.mounted) update(() => busy = false);
                        }
                      },
                child: busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(strings.sendResetEmail),
              ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? Colors.white : const Color(0xFF111837);
    final muted = dark ? const Color(0xFFAEB4CB) : const Color(0xFF737D9D);
    final fieldFill = dark ? const Color(0xFF171D32) : const Color(0xFFF0F1FB);
    final registerLabel = strings.noAccountRegister
        .replaceFirst(strings.noAccount, '')
        .trim();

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
                      _error == null ? 730 : 810,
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
                                strings.loginTitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: foreground,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                strings.loginDescription.replaceFirst(
                                  ', ',
                                  ',\n',
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 14,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 28),
                              TextField(
                                key: const Key('login_email'),
                                controller: _email,
                                enabled: !_busy,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                textInputAction: TextInputAction.next,
                                decoration: fieldDecoration(
                                  hint: 'Email',
                                  icon: Icons.mail_outline_rounded,
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                key: const Key('login_password'),
                                controller: _password,
                                enabled: !_busy,
                                obscureText: !_showPassword,
                                autofillHints: const [AutofillHints.password],
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _signIn(),
                                decoration: fieldDecoration(
                                  hint: strings.passwordLabel,
                                  icon: Icons.lock_outline_rounded,
                                  suffix: IconButton(
                                    onPressed: _busy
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
                              const SizedBox(height: 9),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 17,
                                        height: 17,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF6C5AF3),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.check,
                                          size: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        strings.rememberMeAutomatic,
                                        key: const Key(
                                          'auth_persistence_status',
                                        ),
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  TextButton(
                                    onPressed: _busy ? null : _resetPassword,
                                    style: TextButton.styleFrom(
                                      foregroundColor: dark
                                          ? const Color(0xFFB6B0EF)
                                          : const Color(0xFF6569A0),
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 40),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: Text(
                                      strings.forgotPassword,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 9),
                                Text(
                                  _error!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              AuthPrimaryButton(
                                label: strings.signIn,
                                onPressed: _busy ? null : _signIn,
                                loading: _busy,
                              ),
                              const SizedBox(height: 26),
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: dark
                                          ? const Color(0xFF293049)
                                          : const Color(0xFFE4E6F2),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      strings.orContinueWith,
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: dark
                                          ? const Color(0xFF293049)
                                          : const Color(0xFFE4E6F2),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 19),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(17),
                                  boxShadow: dark
                                      ? null
                                      : const [
                                          BoxShadow(
                                            color: Color(0x0D464B91),
                                            blurRadius: 18,
                                            offset: Offset(0, 7),
                                          ),
                                        ],
                                ),
                                child: AuthGoogleButton(
                                  onPressed: _busy ? null : _googleSignIn,
                                ),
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
                                  strings.noAccount,
                                  style: TextStyle(color: muted, fontSize: 13),
                                ),
                                TextButton(
                                  onPressed: _busy
                                      ? null
                                      : () => context.go('/register'),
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
                                    registerLabel,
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
