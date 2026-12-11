import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_foremost/core/utils/date_and_icon_formatter.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/weather_state.dart';

/// Overview tab summarizing the user's tracked cities.
class HomeOverviewPage extends StatelessWidget {
  const HomeOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocBuilder<WeatherCubit, WeatherState>(
      builder: (context, state) {
        final cities = state.cities;
        final latestCity = cities.isNotEmpty ? cities.last : null;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Welcome to WeatherForemost',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              cities.isEmpty
                  ? 'Open the Cities tab to search and track your favorite locations.'
                  : 'You are currently tracking ${cities.length} '
                        '${cities.length == 1 ? 'city' : 'cities'}.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.outline,
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_city_rounded,
                      size: 32,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tracked Cities',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colorScheme.outline,
                            ),
                          ),
                          Text(
                            '${cities.length}',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (latestCity != null) ...[
              const SizedBox(height: 16),
              Text(
                'Most Recently Added',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: getIconFromCode(latestCity.currentWeather.iconCode),
                  title: Text(
                    latestCity.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    latestCity.currentWeather.celsiusTemp != null
                        ? '${latestCity.currentWeather.weatherText} • '
                              '${latestCity.currentWeather.celsiusTemp!.toStringAsFixed(1)}°C'
                        : latestCity.currentWeather.weatherText,
                  ),
                  trailing: Text(
                    formatDatetime(latestCity.currentWeather.observationTime),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
