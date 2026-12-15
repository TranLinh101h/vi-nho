import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/design.dart';
import '../../core/data/database.dart';
import '../../core/data/providers.dart';
import '../../l10n/localization.dart';
import 'mood.dart';
import 'zodiac_mascot.dart';
import 'zodiac_theme.dart';

class ZodiacPickerPage extends ConsumerStatefulWidget {
  const ZodiacPickerPage({super.key});

  @override
  ConsumerState<ZodiacPickerPage> createState() => _ZodiacPickerPageState();
}

class _ZodiacPickerPageState extends ConsumerState<ZodiacPickerPage> {
  MascotMood _mood = MascotMood.happyWelcome;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final config = ref.watch(settingsProvider).value;
    final selected = ZodiacThemeRegistry.byId(config?.zodiacId);
    return PageList(
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionTitle(strings.livePreview),
                        const SizedBox(height: 4),
                        Text(
                          selected.name(strings),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  ZodiacMascot(
                    key: const Key('zodiac-preview-mascot'),
                    zodiac: selected,
                    size: 47,
                    avatar: true,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final mood in const [
                    MascotMood.happyWelcome,
                    MascotMood.calmGood,
                    MascotMood.panicDaily,
                    MascotMood.sickDirtyMonthly,
                  ])
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Semantics(
                          selected: _mood == mood,
                          child: Material(
                            color: _mood == mood
                                ? selected.tint
                                : selected.surface,
                            borderRadius: BorderRadius.circular(13),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => setState(() => _mood = mood),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                  vertical: 7,
                                ),
                                child: Column(
                                  children: [
                                    ZodiacMascot(
                                      zodiac: selected,
                                      mood: mood,
                                      size: 44,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      moodLabel(strings, mood),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: selected.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Text(selected.dialogue(strings, _mood)),
              ),
            ],
          ),
        ),
        SectionTitle(strings.zodiacCompanion),
        for (var row = 0; row < 4; row++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var column = 0; column < 3; column++) ...[
                if (column > 0) const SizedBox(width: 8),
                Expanded(
                  child: _AnimalTile(
                    zodiac: ZodiacThemeRegistry.all[row * 3 + column],
                    selected: selected.id,
                    onSelect: (zodiac) async {
                      try {
                        await ref
                            .read(databaseProvider)
                            .saveSettings(
                              AppSettingsCompanion(
                                zodiacId: Value(zodiac.id.name),
                              ),
                            );
                      } catch (_) {
                        if (context.mounted) {
                          showMessage(context, context.l10n.settingsSaveError);
                        }
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _AnimalTile extends StatelessWidget {
  const _AnimalTile({
    required this.zodiac,
    required this.selected,
    required this.onSelect,
  });
  final ZodiacTheme zodiac;
  final ZodiacId selected;
  final ValueChanged<ZodiacTheme> onSelect;

  @override
  Widget build(BuildContext context) {
    final active = zodiac.id == selected;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(17),
      side: BorderSide(
        color: active ? zodiac.primary : border,
        width: active ? 2 : 1,
      ),
    );
    return Semantics(
      selected: active,
      child: Material(
        color: Colors.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('zodiac-${zodiac.id.name}'),
          onTap: () => onSelect(zodiac),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: Center(
                  child: Column(
                    children: [
                      ZodiacMascot(zodiac: zodiac, size: 51, avatar: true),
                      const SizedBox(height: 4),
                      Text(
                        zodiac.name(context.l10n).replaceFirst(' · ', '\n'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 8, color: zodiac.primary),
                          const SizedBox(width: 4),
                          Icon(Icons.circle, size: 8, color: zodiac.tint),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (active)
                PositionedDirectional(
                  end: 6,
                  top: 6,
                  child: Icon(
                    Icons.check_circle,
                    size: 15,
                    color: zodiac.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
