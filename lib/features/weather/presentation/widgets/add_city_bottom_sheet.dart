import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/city_search_cubit.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/city_search_state.dart';

class AddCityBottomSheet extends StatefulWidget {
  final void Function(CitySuggestion city, String description) onSave;
  const AddCityBottomSheet({super.key, required this.onSave});

  @override
  State<StatefulWidget> createState() => _AddCityBottomSheetState();
}

class _AddCityBottomSheetState extends State<AddCityBottomSheet> {
  late TextEditingController _cityController;
  late TextEditingController _descriptionController;
  CitySuggestion? _selectedCity;

  void _onSave() {
    if (_selectedCity == null) {
      return;
    }
    final CitySuggestion selected = _selectedCity!;
    widget.onSave(selected, _descriptionController.text);
    Navigator.of(context).pop();
  }

  @override
  void initState() {
    _cityController = TextEditingController();
    _descriptionController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _cityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,

          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Add City',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                suffixIcon: _cityController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.cancel_outlined),
                        onPressed: () {
                          setState(() {
                            _cityController.clear();
                            _selectedCity = null;
                          });
                          context.read<CitySearchCubit>().clear();
                        },
                      )
                    : null,
              ),

              controller: _cityController,
              onChanged: (String value) {
                setState(() => _selectedCity = null);
                context.read<CitySearchCubit>().onQueryChange(value);
              },
            ),
            BlocBuilder<CitySearchCubit, CitySearchState>(
              builder: (context, state) {
                return switch (state) {
                  CitySearchInitial() => const SizedBox.shrink(),
                  CitySearchLoading() => const CircularProgressIndicator(
                    value: null,
                  ),
                  CitySearchError(failure: final failure) => Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      failure.message,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                  CitySearchLoaded(suggestions: final suggestions) =>
                    suggestions.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text('No results found.'),
                          )
                        : ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 200),
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: suggestions.length,
                              itemBuilder: (context, index) {
                                final city = suggestions[index];
                                return ListTile(
                                  title: Text(city.name),
                                  onTap: () {
                                    setState(() {
                                      _selectedCity = city;
                                      _cityController.text = city.name;
                                    });
                                    context.read<CitySearchCubit>().clear();
                                  },
                                );
                              },
                            ),
                          ),
                };
              },
            ),
            TextField(
              maxLines: 3,
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: 'Add Description',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: _selectedCity == null ? null : _onSave,
              child: Text(
                'Save City',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
