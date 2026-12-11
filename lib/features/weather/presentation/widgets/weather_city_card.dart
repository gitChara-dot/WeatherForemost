import 'package:flutter/material.dart';
import 'package:weather_foremost/core/utils/date_and_icon_formatter.dart';
import 'package:weather_foremost/features/weather/domain/entities/tracked_city.dart';

class WeatherCityCard extends StatelessWidget {
  final TrackedCity city;
  const WeatherCityCard({super.key, required this.city});

  @override
  Widget build(BuildContext context) {
    final Icon weather = getIconFromCode(city.currentWeather.iconCode);
    final String time = formatDatetime(city.currentWeather.observationTime);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.only(left: 10.0),
        child: Row(
          spacing: 10.0,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(city.name), Text(city.description)],
              ),
            ),
            SizedBox(
              width: 100,
              child: ColoredBox(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: EdgeInsets.only(left: 10.0, right: 10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      weather,
                      Text(
                        time,
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
