import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_foremost/core/network/dio_client.dart';
import 'package:weather_foremost/core/theme/app_theme.dart';
import 'package:weather_foremost/core/theme/theme_cubit.dart';
import 'package:weather_foremost/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:weather_foremost/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:weather_foremost/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:weather_foremost/features/weather/presentation/pages/main_shell_page.dart';

void main() {
  final Dio dio = DioClient.create();
  final WeatherRepository repo = WeatherRepositoryImpl(
    dataSource: WeatherRemoteDataSourceImpl(dio),
  );
  runApp(MyApp(repo: repo));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.repo});

  final WeatherRepository repo;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<WeatherRepository>.value(
      value: repo,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => WeatherCubit(repo: repo)),
          BlocProvider(create: (_) => ThemeCubit()),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'WeatherForemost',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              home: const MainShellPage(),
            );
          },
        ),
      ),
    );
  }
}
