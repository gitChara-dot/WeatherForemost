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
    return SizedBox(
      width: double.infinity,
      height: 100,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.only(left: 10.0),
          child: Row(
            spacing: 10.0,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city.name,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      city.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              SizedBox(
                width: 100,
                child: ColoredBox(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: EdgeInsets.only(left: 10.0, right: 10.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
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
      ),
    );
  }
}
