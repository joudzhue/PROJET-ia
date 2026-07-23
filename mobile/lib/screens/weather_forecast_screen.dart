import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather_forecast_model.dart';
import '../providers/weather_forecast_provider.dart';
import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';
import '../widgets/status_badge.dart';

class WeatherForecastScreen extends ConsumerStatefulWidget {
  const WeatherForecastScreen({super.key});

  @override
  ConsumerState<WeatherForecastScreen> createState() =>
      _WeatherForecastScreenState();
}

class _WeatherForecastScreenState extends ConsumerState<WeatherForecastScreen> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) {
      return;
    }

    _loaded = true;
    final Object? arguments = ModalRoute.of(context)?.settings.arguments;
    if (arguments is int) {
      WidgetsBinding.instance.addPostFrameCallback((Duration _) {
        ref.read(weatherForecastProvider.notifier).load(arguments);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final WeatherForecastState state = ref.watch(weatherForecastProvider);
    final Object? arguments = ModalRoute.of(context)?.settings.arguments;
    final bool hasFarm = arguments is int;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Previsions meteo'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const AppSectionTitle(
                title: '5 prochains jours',
                subtitle: 'Temperature, pluie, vent et humidite par jour.',
              ),
              const SizedBox(height: AppSpacing.xl),
              if (!hasFarm)
                const AppEmptyState(
                  icon: Icons.calendar_month_outlined,
                  title: 'Aucune exploitation selectionnee',
                  message: 'Selectionnez une exploitation depuis le Dashboard.',
                )
              else if (state.isLoading)
                const LinearProgressIndicator(minHeight: 3)
              else if (state.errorMessage != null)
                AppErrorState(message: state.errorMessage!)
              else if (state.forecasts.isEmpty)
                const AppEmptyState(
                  icon: Icons.wb_cloudy_outlined,
                  title: 'Aucune prevision',
                  message: 'Aucune prevision disponible pour le moment.',
                )
              else
                Expanded(
                  child: _ForecastCards(forecasts: state.forecasts),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ForecastCards extends StatelessWidget {
  const _ForecastCards({required this.forecasts});

  final List<WeatherForecastModel> forecasts;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 720;
        final double cardWidth = wide ? 260 : constraints.maxWidth * 0.78;

        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: forecasts.length,
          separatorBuilder: (BuildContext context, int index) {
            return const SizedBox(width: 12);
          },
          itemBuilder: (BuildContext context, int index) {
            return SizedBox(
              width: cardWidth.clamp(220, 280).toDouble(),
              child: _ForecastCard(forecast: forecasts[index]),
            );
          },
        );
      },
    );
  }
}

class _ForecastCard extends StatelessWidget {
  const _ForecastCard({required this.forecast});

  final WeatherForecastModel forecast;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.weather.withValues(alpha: 0.06),
      borderColor: AppColors.weather.withValues(alpha: 0.18),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                _ForecastIcon(iconUrl: forecast.iconUrl),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _formatDate(forecast.date),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              forecast.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
            ),
            const Spacer(),
            _ForecastLine(
              icon: Icons.thermostat_outlined,
              label:
                  '${forecast.temperatureMinCelsius.toStringAsFixed(1)} / ${forecast.temperatureMaxCelsius.toStringAsFixed(1)} °C',
            ),
            _ForecastLine(
              icon: Icons.water_drop_outlined,
              label: '${forecast.humidityPercentage.toStringAsFixed(0)}%',
            ),
            _ForecastLine(
              icon: Icons.air_outlined,
              label: '${forecast.windSpeedKmh.toStringAsFixed(1)} km/h',
            ),
            _ForecastLine(
              icon: Icons.grain_outlined,
              label: '${forecast.rainfallMillimeters.toStringAsFixed(1)} mm',
            ),
          ],
        ),
    );
  }

  String _formatDate(DateTime date) {
    const List<String> days = <String>[
      'Lun',
      'Mar',
      'Mer',
      'Jeu',
      'Ven',
      'Sam',
      'Dim',
    ];
    return '${days[date.weekday - 1]} ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
  }
}

class _ForecastIcon extends StatelessWidget {
  const _ForecastIcon({required this.iconUrl});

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

class _ForecastLine extends StatelessWidget {
  const _ForecastLine({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: StatusBadge(
        label: label,
        icon: icon,
        color: AppColors.weather,
      ),
    );
  }
}
