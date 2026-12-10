import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_foremost/features/weather/domain/entities/tracked_city.dart';
import 'package:weather_foremost/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/city_search_cubit.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/weather_state.dart';
import 'package:weather_foremost/features/weather/presentation/widgets/add_city_bottom_sheet.dart';
import 'package:weather_foremost/features/weather/presentation/widgets/no_data_found_widget.dart';
import 'package:weather_foremost/features/weather/presentation/widgets/weather_city_card.dart';

class CitiesPage extends StatelessWidget {
  const CitiesPage({super.key});

  void _openAddCitySheet(BuildContext context) {
    final repo = context.read<WeatherRepository>();
    final cubit = context.read<WeatherCubit>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return BlocProvider(
          create: (_) => CitySearchCubit(repo: repo),

          child: AddCityBottomSheet(
            onSave: (city, description) =>
                cubit.addCity(city: city, description: description),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<WeatherCubit, WeatherState>(
        builder: (context, state) {
          return Column(
            children: [
              if (state is WeatherLoading)
                const LinearProgressIndicator(value: null),
              Expanded(
                child: state.cities.isEmpty
                    ? const NoDataFoundWidget()
                    : ListView.separated(
                        itemBuilder: (BuildContext context, int index) {
                          TrackedCity city = state.cities[index];
                          return WeatherCityCard(city: city);
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return const Divider();
                        },
                        itemCount: state.cities.length,
                      ),
              ),
            ],
          );
        },
        listener: (context, state) {
          switch (state) {
            case WeatherInitial():
            case WeatherLoading():
            case WeatherLoaded():
              break;
            case WeatherError():
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.failure.message)));
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddCitySheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
