import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/farm_model.dart';
import '../models/weather_model.dart';
import '../providers/weather_provider.dart';
import '../routes/app_routes.dart';
import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import 'app_card.dart';
import 'status_badge.dart';

class WeatherCard extends ConsumerStatefulWidget {
  const WeatherCard({
    required this.farms,
    required this.selectedFarmId,
    required this.onFarmChanged,
    this.initialWeather,
    super.key,
  });

  final List<FarmModel> farms;
  final int? selectedFarmId;
  final ValueChanged<int> onFarmChanged;
  final WeatherModel? initialWeather;

  @override
  ConsumerState<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends ConsumerState<WeatherCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      _loadWeather();
    });
  }

  @override
  void didUpdateWidget(covariant WeatherCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedFarmId != widget.selectedFarmId) {
      WidgetsBinding.instance.addPostFrameCallback((Duration _) {
        _loadWeather();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final WeatherState state = ref.watch(weatherProvider);
    final WeatherModel? displayedWeather =
        state.activeFarmId == widget.selectedFarmId && state.weather != null
            ? state.weather
            : widget.initialWeather;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      backgroundColor: AppColors.weather.withValues(alpha: 0.06),
      borderColor: AppColors.weather.withValues(alpha: 0.18),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.cloud_outlined,
                    color: AppColors.weather,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Meteo',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                IconButton(
                  tooltip: 'Actualiser',
                  onPressed: widget.selectedFarmId == null || state.isLoading
                      ? null
                      : () => ref
                          .read(weatherProvider.notifier)
                          .refresh(widget.selectedFarmId!),
                  icon: const Icon(Icons.refresh_outlined),
                ),
                IconButton(
                  tooltip: 'Previsions',
                  onPressed: widget.selectedFarmId == null
                      ? null
                      : () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.weatherForecast,
                            arguments: widget.selectedFarmId,
                          );
                        },
                  icon: const Icon(Icons.calendar_month_outlined),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (widget.farms.isNotEmpty) ...<Widget>[
              DropdownButtonFormField<int>(
                initialValue: widget.selectedFarmId,
                decoration: const InputDecoration(
                  labelText: 'Exploitation',
                  prefixIcon: Icon(Icons.agriculture_outlined),
                ),
                items: widget.farms.map((FarmModel farm) {
                  return DropdownMenuItem<int>(
                    value: farm.id,
                    child: Text(
                      farm.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: state.isLoading
                    ? null
                    : (int? farmId) {
                        if (farmId != null) {
                          widget.onFarmChanged(farmId);
                        }
                      },
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (widget.selectedFarmId == null)
              const Text('Ajoutez une exploitation pour afficher la meteo.')
            else if (state.isLoading && displayedWeather == null)
              const LinearProgressIndicator(minHeight: 3)
            else if (state.errorMessage != null && displayedWeather == null)
              Text(
                state.errorMessage!,
                style: TextStyle(color: colorScheme.error),
              )
            else if (displayedWeather != null)
              _WeatherContent(weather: displayedWeather),
          ],
        ),
    );
  }

  void _loadWeather() {
    final int? farmId = widget.selectedFarmId;
    if (farmId == null) {
      return;
    }

    if (widget.initialWeather?.farmId == farmId) {
      return;
    }

    ref.read(weatherProvider.notifier).loadForFarm(farmId);
  }
}

class _WeatherContent extends StatelessWidget {
  const _WeatherContent({required this.weather});

  final WeatherModel weather;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final String description = weather.description.isEmpty
        ? 'Meteo indisponible'
        : weather.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            _WeatherIcon(iconUrl: weather.iconUrl),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${weather.temperatureCelsius.toStringAsFixed(1)} °C',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  Text(
                    '${weather.farmName} - $description',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            _WeatherChip(
              icon: Icons.water_drop_outlined,
              label: 'Humidite',
              value: '${weather.humidityPercentage.toStringAsFixed(0)}%',
            ),
            _WeatherChip(
              icon: Icons.air_outlined,
              label: 'Vent',
              value: '${weather.windSpeedKmh.toStringAsFixed(1)} km/h',
            ),
            _WeatherChip(
              icon: Icons.grain_outlined,
              label: 'Pluie',
              value: '${weather.rainfallMillimeters.toStringAsFixed(1)} mm',
            ),
          ],
        ),
      ],
    );
  }
}

class _WeatherIcon extends StatelessWidget {
  const _WeatherIcon({required this.iconUrl});

  final String? iconUrl;

  @override
  Widget build(BuildContext context) {
    if (iconUrl == null) {
      return const Icon(
        Icons.wb_cloudy_outlined,
        color: AppColors.weather,
        size: 48,
      );
    }

    return Image.network(
      iconUrl!,
      width: 56,
      height: 56,
      errorBuilder: (
        BuildContext context,
        Object error,
        StackTrace? stackTrace,
      ) {
        return Icon(
          Icons.wb_cloudy_outlined,
          color: AppColors.weather,
          size: 48,
        );
      },
    );
  }
}

class _WeatherChip extends StatelessWidget {
  const _WeatherChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return StatusBadge(
      label: '$label: $value',
      icon: icon,
      color: AppColors.weather,
    );
  }
}
