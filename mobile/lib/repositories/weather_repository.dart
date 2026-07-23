import '../models/weather_forecast_model.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherRepository {
  WeatherRepository(this._weatherService);

  final WeatherService _weatherService;

  Future<WeatherModel> findByFarmId(int farmId) {
    return _weatherService.findByFarmId(farmId);
  }

  Future<WeatherModel> refresh(int farmId) {
    return _weatherService.refresh(farmId);
  }

  Future<List<WeatherForecastModel>> forecast(int farmId) {
    return _weatherService.forecast(farmId);
  }
}
