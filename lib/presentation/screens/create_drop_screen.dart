import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/app_localizations.dart';
import '../models/location_selection.dart';
import '../providers/auth_provider.dart';
import '../providers/drop_providers.dart';
import '../services/drop_photo_picker.dart';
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
  LocationSelection? _selectedLocation;
  Uint8List? _photoBytes;
  int _formRevision = 0;

  void _resetForm() {
    _formRevision++;
    _formKey.currentState?.reset();
    _titleController.clear();
    _messageController.clear();
    _locationController.clear();
    setState(() {
      _selectedLocation = null;
      _photoBytes = null;
      _error = null;
    });
  }

  @override
  void initState() {
    super.initState();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _recoverPhoto());
    }
  }

  Future<void> _recoverPhoto() async {
    try {
      final bytes = await ref.read(dropPhotoPickerProvider).recoverLostPhoto();
      if (mounted && bytes != null) _acceptPhoto(bytes);
    } catch (_) {
      // A failed recovery should not prevent creating a memory.
    }
  }

  void _acceptPhoto(Uint8List bytes) {
    if (bytes.lengthInBytes > 2 * 1024 * 1024) {
      _showMessage(AppLocalizations.of(context)!.photoTooLarge);
      return;
    }
    setState(() => _photoBytes = bytes);
  }

  Future<void> _pickPhoto() async {
    final strings = AppLocalizations.of(context)!;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(strings.choosePhotoSource),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(strings.photoGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(strings.photoCamera),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    try {
      final bytes = await ref.read(dropPhotoPickerProvider).pick(source);
      if (mounted && bytes != null) _acceptPhoto(bytes);
    } catch (_) {
      if (mounted) _showMessage(strings.photoPickError);
    }
  }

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
    final formRevision = _formRevision;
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
            latitude: _selectedLocation?.latitude,
            longitude: _selectedLocation?.longitude,
            photoBytes: _photoBytes,
          );
      if (mounted && formRevision == _formRevision) {
        _resetForm();
        context.go('/drops');
      }
    } catch (_) {
      if (mounted && formRevision == _formRevision) {
        setState(() => _error = strings.createDropError);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickLocation() async {
    final selection = await context.push<LocationSelection>('/location-picker');
    if (!mounted || selection == null) return;
    setState(() {
      _selectedLocation = selection;
      if (_locationController.text.trim().isEmpty) {
        _locationController.text =
            selection.displayName ?? selection.coordinates;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (previous, next) {
      if (!next.isLoading && previous?.value?.uid != next.value?.uid) {
        _resetForm();
      }
    });
    final strings = AppLocalizations.of(context)!;
    final auth = ref.watch(authStateProvider);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final foreground = dark ? const Color(0xFFF5F4FF) : const Color(0xFF151B3D);
    final muted = dark ? const Color(0xFF969BB7) : const Color(0xFF8A91AD);
    final surface = dark ? const Color(0xFF151B31) : Colors.white;
    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: surface,
      hintStyle: TextStyle(color: muted, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: BorderSide(
          color: dark
              ? Colors.white.withValues(alpha: 0.04)
              : const Color(0xFFF0F0FA),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Color(0xFF8C71F8), width: 1.3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: BorderSide(color: theme.colorScheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: BorderSide(color: theme.colorScheme.error, width: 1.3),
      ),
    );

    return Scaffold(
      backgroundColor: dark ? const Color(0xFF080D1E) : const Color(0xFFF6F7FF),
      body: SafeArea(
        child: auth.isLoading
            ? const Center(child: CircularProgressIndicator())
            : auth.value == null
            ? AuthRequiredView(message: strings.signInToCreateDrop)
            : AdaptiveContent(
                maxWidth: 700,
                child: Form(
                  key: _formKey,
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(21, 6, 21, 100),
                    children: [
                      SizedBox(
                        height: 48,
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: MaterialLocalizations.of(context)
                                  .backButtonTooltip,
                              padding: EdgeInsets.zero,
                              alignment: Alignment.centerLeft,
                              icon: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: foreground,
                                size: 20,
                              ),
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go('/');
                                }
                              },
                            ),
                            Expanded(
                              child: Text(
                                strings.createDrop,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: foreground,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 48),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      _PhotoPlaceholder(
                        dark: dark,
                        title: _photoBytes == null
                            ? strings.addPhoto
                            : strings.changePhoto,
                        subtitle: strings.photoOptional,
                        photoBytes: _photoBytes,
                        onTap: _isSubmitting ? null : _pickPhoto,
                      ),
                      if (_photoBytes != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _isSubmitting
                                ? null
                                : () => setState(() => _photoBytes = null),
                            icon: const Icon(Icons.close_rounded, size: 17),
                            label: Text(strings.removePhoto),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Text(
                          strings.photoLocalNotice,
                          style: TextStyle(color: muted, fontSize: 11),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _FieldLabel(text: strings.titleLabel, color: foreground),
                      const SizedBox(height: 8),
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
                        decoration: inputDecoration.copyWith(
                          hintText: strings.titleHint,
                        ),
                      ),
                      const SizedBox(height: 17),
                      _FieldLabel(
                        text: strings.locationLabel,
                        color: foreground,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              key: const Key('create_location'),
                              controller: _locationController,
                              enabled: !_isSubmitting,
                              maxLines: 1,
                              textInputAction: TextInputAction.next,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? strings.fieldRequired
                                  : null,
                              decoration: inputDecoration.copyWith(
                                hintText: strings.locationHint,
                                prefixIcon: Icon(
                                  Icons.location_on_outlined,
                                  color: muted,
                                  size: 20,
                                ),
                                prefixIconConstraints: const BoxConstraints(
                                  minWidth: 44,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 54,
                            height: 54,
                            child: Material(
                              color: surface,
                              borderRadius: BorderRadius.circular(16),
                              child: IconButton(
                                tooltip: strings.chooseLocation,
                                onPressed: _isSubmitting ? null : _pickLocation,
                                icon: Icon(
                                  Icons.map_outlined,
                                  color: muted,
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_selectedLocation != null &&
                          _locationController.text !=
                              _selectedLocation!.coordinates) ...[
                        const SizedBox(height: 7),
                        Text(
                          '${strings.selectedPoint}: ${_selectedLocation!.coordinates}',
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                      const SizedBox(height: 17),
                      _FieldLabel(
                        text: strings.messageLabel,
                        color: foreground,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('create_message'),
                        controller: _messageController,
                        enabled: !_isSubmitting,
                        minLines: 5,
                        maxLines: 5,
                        maxLength: 500,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _createDrop(),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? strings.fieldRequired
                            : null,
                        decoration: inputDecoration.copyWith(
                          hintText: strings.messageHint,
                          alignLabelWithHint: true,
                          counterStyle: TextStyle(color: muted, fontSize: 12),
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Container(
                        height: 55,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF765EFF), Color(0xFF684BF1)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6B52F4)
                                  .withValues(alpha: dark ? 0.18 : 0.12),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: FilledButton(
                          key: const Key('create_submit'),
                          onPressed: _isSubmitting ? null : _createDrop,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            disabledBackgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            disabledForegroundColor: Colors.white70,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(strings.createMemoryButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600),
  );
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({
    required this.dark,
    required this.title,
    required this.subtitle,
    required this.photoBytes,
    required this.onTap,
  });

  final bool dark;
  final String title;
  final String subtitle;
  final Uint8List? photoBytes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? Colors.white : const Color(0xFF344071);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('create_photo_placeholder'),
        onTap: onTap,
        child: Ink(
          height: 170,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [const Color(0xFF242345), const Color(0xFF171B37)]
                  : [const Color(0xFFF0F0FF), const Color(0xFFE9EAFC)],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (photoBytes != null)
                Image.memory(photoBytes!, fit: BoxFit.cover)
              else if (dark)
                Opacity(
                  opacity: 0.18,
                  child: Image.asset(
                    'assets/images/dashboard_lake_dark.png',
                    fit: BoxFit.cover,
                  ),
                ),
              if (photoBytes != null)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.34),
                  ),
                ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 47,
                      height: 47,
                      decoration: BoxDecoration(
                        color: dark
                            ? const Color(0xFF17182F)
                            : const Color(0xFFFAFAFF),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: dark ? 0.12 : 0.06,
                            ),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.photo_camera_outlined,
                        color: foreground,
                        size: 25,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: dark
                            ? const Color(0xFFAAA8C9)
                            : const Color(0xFF8F97B8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
