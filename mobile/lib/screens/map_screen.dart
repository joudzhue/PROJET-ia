import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../models/farm_map_marker.dart';
import '../models/weather_model.dart';
import '../providers/map_provider.dart';
import '../routes/app_routes.dart';
import '../core/app_colors.dart';
import '../core/app_spacing.dart';
import '../widgets/app_card.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_states.dart';
import '../widgets/status_badge.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  static const LatLng _fallbackCenter = LatLng(33.5731, -7.5898);

  final MapController _controller = MapController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      ref.read(mapProvider.notifier).loadMap();
    });
  }

  @override
  Widget build(BuildContext context) {
    final MapState state = ref.watch(mapProvider);
    final LatLng center = state.farms.isEmpty
        ? _fallbackCenter
        : LatLng(state.farms.first.latitude, state.farms.first.longitude);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Actualiser',
            onPressed: state.isLoading
                ? null
                : () {
                    ref.read(mapProvider.notifier).loadMap();
                  },
            icon: const Icon(Icons.refresh_outlined),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCenter: center,
                initialZoom: state.farms.isEmpty ? 6 : 11,
              ),
              children: <Widget>[
                TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                  subdomains: const <String>['a', 'b', 'c', 'd'],
                  userAgentPackageName: 'com.farmmind.ai',
                  maxNativeZoom: 19,
                  retinaMode: RetinaMode.isHighDensity(context),
                  tileProvider: CancellableNetworkTileProvider(),
                ),
                MarkerLayer(markers: _markers(state.farms)),
                const RichAttributionWidget(
                  attributions: <SourceAttribution>[
                    TextSourceAttribution('OpenStreetMap contributors'),
                    TextSourceAttribution('CARTO'),
                  ],
                ),
              ],
            ),
            if (state.isLoading)
              const Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: LinearProgressIndicator(minHeight: 3),
              ),
            if (state.errorMessage != null)
              Positioned(
                left: 16,
                right: 16,
                top: 16,
                child: AppErrorState(message: state.errorMessage!),
              ),
            if (!state.isLoading && state.farms.isEmpty && state.errorMessage == null)
              const Center(
                child: AppEmptyState(
                  icon: Icons.map_outlined,
                  title: 'Aucune position',
                  message: 'Ajoutez des coordonnees GPS aux exploitations.',
                ),
              ),
            if (state.selectedFarm != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: _FarmMapDetailsCard(state: state),
              ),
          ],
        ),
      ),
    );
  }

  List<Marker> _markers(List<FarmMapMarker> farms) {
    return farms.map((FarmMapMarker farm) {
      return Marker(
        point: LatLng(farm.latitude, farm.longitude),
        width: 48,
        height: 48,
        child: IconButton.filled(
          tooltip: farm.name,
          onPressed: () {
            ref.read(mapProvider.notifier).selectFarm(farm);
            _controller.move(
              LatLng(farm.latitude, farm.longitude),
              _controller.camera.zoom,
            );
          },
          icon: const Icon(Icons.location_on_outlined),
        ),
      );
    }).toList();
  }
}

class _FarmMapDetailsCard extends StatelessWidget {
  const _FarmMapDetailsCard({required this.state});

  final MapState state;

  @override
  Widget build(BuildContext context) {
    final FarmMapMarker farm = state.selectedFarm!;
    final WeatherModel? weather = state.selectedFarmWeather;
    return AppCard(
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.agriculture_outlined,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        farm.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        farm.location?.isNotEmpty == true
                            ? farm.location!
                            : 'Localisation non renseignee',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (state.isLoadingDetails)
              const LinearProgressIndicator(minHeight: 3)
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  StatusBadge(
                    icon: Icons.grid_view_outlined,
                    label: '${state.selectedFarmFieldCount} parcelles',
                  ),
                  StatusBadge(
                    icon: Icons.cloud_outlined,
                    label: _weatherLabel(weather),
                    color: AppColors.weather,
                  ),
                ],
              ),
            if (state.detailsErrorMessage != null) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                state.detailsErrorMessage!,
                style: const TextStyle(color: AppColors.critical),
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pushNamed(
                  AppRoutes.farmDetail,
                  arguments: farm.id,
                );
              },
              icon: const Icon(Icons.open_in_new_outlined),
              label: const Text('Voir le detail'),
            ),
          ],
        ),
    );
  }

  String _weatherLabel(WeatherModel? weather) {
    if (weather == null) {
      return 'Meteo indisponible';
    }

    return '${weather.temperatureCelsius.toStringAsFixed(1)} degC - ${weather.description}';
  }
}
