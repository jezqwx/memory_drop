import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/drop_providers.dart';
import '../widgets/adaptive_content.dart';
import '../widgets/auth_required_view.dart';

class CreateDropScreen extends ConsumerStatefulWidget {
  const CreateDropScreen({super.key});

  @override
  ConsumerState<CreateDropScreen> createState() => _CreateDropScreenState();
}

class _CreateDropScreenState extends ConsumerState<CreateDropScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  final _locationController = TextEditingController();
  bool _isSubmitting = false;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _createDrop() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    final strings = AppLocalizations.of(context)!;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      await ref
          .read(dropsProvider.notifier)
          .createDrop(
            title: _titleController.text.trim(),
            message: _messageController.text.trim(),
            location: _locationController.text.trim(),
          );
      if (mounted) context.go('/drops');
    } catch (_) {
      if (mounted) setState(() => _error = strings.createDropError);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final auth = ref.watch(authStateProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.create)),
      body: auth.isLoading
          ? const Center(child: CircularProgressIndicator())
          : auth.value == null
          ? AuthRequiredView(message: strings.signInToCreateDrop)
          : AdaptiveContent(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                  children: [
                    Text(
                      strings.createDrop,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.createDescription,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            TextFormField(
                              key: const Key('create_title'),
                              controller: _titleController,
                              enabled: !_isSubmitting,
                              maxLines: 1,
                              textInputAction: TextInputAction.next,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? strings.fieldRequired
                                  : null,
                              decoration: InputDecoration(
                                labelText: strings.titleLabel,
                                prefixIcon: const Icon(Icons.title_rounded),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              key: const Key('create_location'),
                              controller: _locationController,
                              enabled: !_isSubmitting,
                              maxLines: 1,
                              textInputAction: TextInputAction.next,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? strings.fieldRequired
                                  : null,
                              decoration: InputDecoration(
                                labelText: strings.locationLabel,
                                prefixIcon: const Icon(
                                  Icons.location_on_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              key: const Key('create_message'),
                              controller: _messageController,
                              enabled: !_isSubmitting,
                              minLines: 3,
                              maxLines: 6,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _createDrop(),
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? strings.fieldRequired
                                  : null,
                              decoration: InputDecoration(
                                labelText: strings.messageLabel,
                                alignLabelWithHint: true,
                                prefixIcon: const Icon(Icons.notes_rounded),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _isSubmitting ? null : _createDrop,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.auto_awesome_outlined),
                      label: Text(strings.createMemoryButton),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
