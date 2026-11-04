import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../providers/settings_providers.dart';
import '../widgets/settings_page_layout.dart';

class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languageProvider).value ?? 'ru';
    final strings = AppLocalizations.of(context)!;

    return SettingsPageLayout(
      title: strings.language,
      children: [
        _LanguageOptionCard(
          key: const Key('language_option_ru'),
          code: 'ru',
          title: strings.russian,
          subtitle: strings.russianLanguageSubtitle,
          selected: currentLanguage == 'ru',
          onTap: () => ref.read(languageProvider.notifier).setLanguage('ru'),
        ),
        const SizedBox(height: 14),
        _LanguageOptionCard(
          key: const Key('language_option_en'),
          code: 'en',
          title: strings.english,
          subtitle: strings.englishLanguageSubtitle,
          selected: currentLanguage == 'en',
          onTap: () => ref.read(languageProvider.notifier).setLanguage('en'),
        ),
      ],
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard({
    super.key,
    required this.code,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = SettingsColors.isDark(context);
    final foreground = Theme.of(context).colorScheme.onSurface;
    final muted = SettingsColors.muted(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: SettingsColors.card(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected && dark
              ? SettingsColors.accent.withValues(alpha: 0.55)
              : SettingsColors.border(context),
        ),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF7075AB).withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 94,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  CustomPaint(
                    size: const Size.square(43),
                    painter: _FlagPainter(russian: code == 'ru'),
                  ),
                  const SizedBox(width: 17),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 1,
                    height: 43,
                    color: SettingsColors.border(context),
                  ),
                  const SizedBox(width: 18),
                  if (selected)
                    Container(
                      width: 25,
                      height: 25,
                      decoration: const BoxDecoration(
                        color: SettingsColors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                    )
                  else
                    Icon(
                      Icons.radio_button_unchecked_rounded,
                      size: 25,
                      color: muted,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter({required this.russian});

  final bool russian;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.save();
    canvas.clipPath(Path()..addOval(bounds));
    if (russian) {
      final stripeHeight = size.height / 3;
      for (final (index, color) in [
        Colors.white,
        const Color(0xFF2E65CF),
        const Color(0xFFE64150),
      ].indexed) {
        canvas.drawRect(
          Rect.fromLTWH(0, stripeHeight * index, size.width, stripeHeight),
          Paint()..color = color,
        );
      }
    } else {
      canvas.drawRect(bounds, Paint()..color = const Color(0xFF253C85));
      void line(Offset start, Offset end, Color color, double width) {
        canvas.drawLine(
          start,
          end,
          Paint()
            ..color = color
            ..strokeWidth = width,
        );
      }

      final edge = size.width;
      line(Offset.zero, Offset(edge, edge), Colors.white, 10);
      line(Offset(edge, 0), Offset(0, edge), Colors.white, 10);
      line(Offset.zero, Offset(edge, edge), const Color(0xFFE33B56), 4);
      line(Offset(edge, 0), Offset(0, edge), const Color(0xFFE33B56), 4);
      line(Offset(edge / 2, 0), Offset(edge / 2, edge), Colors.white, 12);
      line(Offset(0, edge / 2), Offset(edge, edge / 2), Colors.white, 12);
      line(
        Offset(edge / 2, 0),
        Offset(edge / 2, edge),
        const Color(0xFFE33B56),
        6,
      );
      line(
        Offset(0, edge / 2),
        Offset(edge, edge / 2),
        const Color(0xFFE33B56),
        6,
      );
    }
    canvas.restore();
    canvas.drawOval(
      bounds.deflate(0.5),
      Paint()
        ..color = const Color(0xFFB8BDD5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_FlagPainter oldDelegate) =>
      russian != oldDelegate.russian;
}
