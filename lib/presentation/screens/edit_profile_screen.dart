import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_error_message.dart';
import '../widgets/settings_page_layout.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final strings = AppLocalizations.of(context)!;
    final uid = ref.read(authStateProvider).value?.uid;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).updateDisplayName(_name.trim());
      if (!mounted) return;
      if (uid != null) {
        ref
            .read(profileNameOverrideProvider(uid).notifier)
            .setName(_name.trim());
      }
      context.pop();
    } catch (error) {
      if (mounted) setState(() => _error = authErrorMessage(strings, error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final user = ref.watch(authStateProvider).value;
    if (user != null && !_initialized) {
      _name =
          ref.read(profileNameOverrideProvider(user.uid)) ??
          user.displayName ??
          '';
      _initialized = true;
    }
    final dark = SettingsColors.isDark(context);
    final foreground = Theme.of(context).colorScheme.onSurface;
    final muted = SettingsColors.muted(context);
    final initial = _name.trim().isEmpty
        ? strings.appName.characters.first
        : _name.trim().characters.first.toUpperCase();

    return SettingsPageLayout(
      title: strings.editProfile,
      children: user == null
          ? [const Center(child: CircularProgressIndicator())]
          : [
              const SizedBox(height: 2),
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF8C78D4), Color(0xFF46426F)],
                    ),
                    border: Border.all(
                      color: dark
                          ? const Color(0xFF333957)
                          : const Color(0xFFE2E3F2),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 31,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                strings.profileEditDescription,
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: SettingsColors.card(context),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: SettingsColors.border(context)),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        key: const Key('profile_name_field'),
                        initialValue: _name,
                        maxLength: 40,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.name],
                        decoration: InputDecoration(
                          labelText: strings.nameLabel,
                          hintText: strings.profileNameHint,
                        ),
                        onChanged: (value) => setState(() => _name = value),
                        onFieldSubmitted: (_) => _save(),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? strings.fieldRequired
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        strings.emailLabel,
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        user.email ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: foreground,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('profile_save_button'),
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(strings.save),
                ),
              ),
            ],
    );
  }
}
