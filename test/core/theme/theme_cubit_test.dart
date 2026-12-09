import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_foremost/core/theme/theme_cubit.dart';

void main() {
  group('.toggleTheme()', () {
    blocTest<ThemeCubit, ThemeMode>(
      'Light toggles to Dark',
      build: () => ThemeCubit(),
      act: (cubit) => cubit.toggleTheme(),
      expect: () => [ThemeMode.dark],
    );

    blocTest<ThemeCubit, ThemeMode>(
      'Dark toggles to Light',
      build: () => ThemeCubit(),
      seed: () => ThemeMode.dark,
      act: (cubit) => cubit.toggleTheme(),
      expect: () => [ThemeMode.light],
    );
  });
}
