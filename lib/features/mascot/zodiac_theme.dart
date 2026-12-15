import 'package:flutter/material.dart';

import '../../l10n/localization.dart';
import 'mood.dart';

enum ZodiacId {
  rat,
  ox,
  tiger,
  cat,
  dragon,
  snake,
  horse,
  goat,
  monkey,
  rooster,
  dog,
  pig,
}

class ZodiacTheme {
  const ZodiacTheme(
    this.id,
    this.primary,
    this.surface,
    this.tint,
    this.coat,
    this.motionPeriod,
    this.name,
    this.lines,
  );

  final ZodiacId id;
  final Color primary;
  final Color surface;
  final Color tint;
  final Color coat;
  final int motionPeriod;
  final String Function(AppLocalizations) name;
  final List<String> Function(AppLocalizations) lines;

  String dialogue(AppLocalizations strings, MascotMood mood) =>
      lines(strings)[mood.index];

  String imagePath(MascotMood mood) =>
      'assets/zodiac/${id.name}/${mood.name}.png';
}

abstract final class ZodiacThemeRegistry {
  static ZodiacTheme byId(String? id) =>
      all.firstWhere((theme) => theme.id.name == id, orElse: () => dog);

  static ZodiacTheme get dog => all[ZodiacId.dog.index];
  static final all = List<ZodiacTheme>.unmodifiable([
    ZodiacTheme(
      ZodiacId.rat,
      Color(0xff655288),
      Color(0xfffcf7fd),
      Color(0xffeee4f5),
      Color(0xffac9abd),
      1540,
      (s) => s.ratName,
      (s) => [s.ratSick, s.ratPanic, s.ratHappy, s.ratCalm],
    ),
    ZodiacTheme(
      ZodiacId.ox,
      Color(0xff73513c),
      Color(0xfffff8f0),
      Color(0xfff2e1d3),
      Color(0xffa68674),
      1671,
      (s) => s.oxName,
      (s) => [s.oxSick, s.oxPanic, s.oxHappy, s.oxCalm],
    ),
    ZodiacTheme(
      ZodiacId.tiger,
      Color(0xff8c4d25),
      Color(0xfffff7ea),
      Color(0xfffbe2c3),
      Color(0xffe8a25f),
      1802,
      (s) => s.tigerName,
      (s) => [s.tigerSick, s.tigerPanic, s.tigerHappy, s.tigerCalm],
    ),
    ZodiacTheme(
      ZodiacId.cat,
      Color(0xff914c38),
      Color(0xfffff8f0),
      Color(0xfff8d9cc),
      Color(0xffddb18d),
      1933,
      (s) => s.catName,
      (s) => [s.catSick, s.catPanic, s.catHappy, s.catCalm],
    ),
    ZodiacTheme(
      ZodiacId.dragon,
      Color(0xff3f4a3e),
      Color(0xfffff8f0),
      Color(0xffd9e6d5),
      Color(0xff83b29c),
      2064,
      (s) => s.dragonName,
      (s) => [s.dragonSick, s.dragonPanic, s.dragonHappy, s.dragonCalm],
    ),
    ZodiacTheme(
      ZodiacId.snake,
      Color(0xff4c6268),
      Color(0xfff2f9fa),
      Color(0xffd8ebed),
      Color(0xff88b6ab),
      2195,
      (s) => s.snakeName,
      (s) => [s.snakeSick, s.snakePanic, s.snakeHappy, s.snakeCalm],
    ),
    ZodiacTheme(
      ZodiacId.horse,
      Color(0xff713f36),
      Color(0xfffff6f2),
      Color(0xfff5ddd4),
      Color(0xffb77b61),
      2326,
      (s) => s.horseName,
      (s) => [s.horseSick, s.horsePanic, s.horseHappy, s.horseCalm],
    ),
    ZodiacTheme(
      ZodiacId.goat,
      Color(0xff605948),
      Color(0xfffbf8ee),
      Color(0xffede6d2),
      Color(0xffd2b895),
      2457,
      (s) => s.goatName,
      (s) => [s.goatSick, s.goatPanic, s.goatHappy, s.goatCalm],
    ),
    ZodiacTheme(
      ZodiacId.monkey,
      Color(0xff774e36),
      Color(0xfffff8ef),
      Color(0xfff4e3cc),
      Color(0xffb98264),
      2588,
      (s) => s.monkeyName,
      (s) => [s.monkeySick, s.monkeyPanic, s.monkeyHappy, s.monkeyCalm],
    ),
    ZodiacTheme(
      ZodiacId.rooster,
      Color(0xff8a3f3c),
      Color(0xfffff5f2),
      Color(0xfff9dedc),
      Color(0xfff0d1ac),
      2719,
      (s) => s.roosterName,
      (s) => [s.roosterSick, s.roosterPanic, s.roosterHappy, s.roosterCalm],
    ),
    ZodiacTheme(
      ZodiacId.dog,
      Color(0xff8d4733),
      Color(0xfffff8f0),
      Color(0xfff8d9cc),
      Color(0xffe8a56e),
      2850,
      (s) => s.dogName,
      (s) => [s.dogSick, s.dogPanic, s.dogHappy, s.dogCalm],
    ),
    ZodiacTheme(
      ZodiacId.pig,
      Color(0xff873f5a),
      Color(0xfffff6f8),
      Color(0xfff8dde7),
      Color(0xffe9a4b3),
      2981,
      (s) => s.pigName,
      (s) => [s.pigSick, s.pigPanic, s.pigHappy, s.pigCalm],
    ),
  ]);
}

String moodLabel(AppLocalizations strings, MascotMood mood) => switch (mood) {
  MascotMood.sickDirtyMonthly => strings.sick,
  MascotMood.panicDaily => strings.panic,
  MascotMood.happyWelcome => strings.happy,
  MascotMood.calmGood => strings.calm,
};
