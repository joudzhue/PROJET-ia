package com.farmmind.backend.service;

import com.farmmind.backend.dto.WeatherForecastResponse;
import com.farmmind.backend.dto.WeatherRequest;
import com.farmmind.backend.dto.WeatherResponse;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Weather;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.exception.ResourceNotFoundException;
import com.farmmind.backend.exception.WeatherServiceUnavailableException;
import com.farmmind.backend.mapper.WeatherMapper;
import com.farmmind.backend.repository.FarmRepository;
import com.farmmind.backend.repository.WeatherRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URI;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.util.UriComponentsBuilder;

@Service
@RequiredArgsConstructor
public class WeatherServiceImpl implements WeatherService {

    private static final BigDecimal METERS_PER_SECOND_TO_KMH = BigDecimal.valueOf(3.6);

    private final WeatherRepository weatherRepository;
    private final FarmRepository farmRepository;
    private final WeatherMapper weatherMapper;
    private final AlertService alertService;
    private final RestTemplate restTemplate = new RestTemplate();

    @Value("${openweather.api-key:}")
    private String apiKey;

    @Value("${openweather.current-url:https://api.openweathermap.org/data/2.5/weather}")
    private String currentWeatherUrl;

    @Value("${openweather.forecast-url:https://api.openweathermap.org/data/2.5/forecast}")
    private String forecastUrl;

    @Value("${openweather.units:metric}")
    private String units;

    @Value("${openweather.language:fr}")
    private String language;

    @Override
    @Transactional(readOnly = true)
    public WeatherResponse findLatestByFarmId(Long farmId, String userEmail) {
        findOwnedFarmById(farmId, userEmail);
        return weatherRepository.findFirstByFarmIdOrderByRecordedAtDesc(farmId)
                .map(weatherMapper::toResponse)
                .orElseThrow(() -> new ResourceNotFoundException("Weather not found"));
    }

    @Override
    @Transactional
    public WeatherResponse refresh(Long farmId, WeatherRequest request, String userEmail) {
        Farm farm = findOwnedFarmById(farmId, userEmail);
        double latitude = resolveLatitude(farm, request);
        double longitude = resolveLongitude(farm, request);
        Map<String, Object> payload = fetchCurrentWeather(latitude, longitude);

        Weather weather = Weather.builder()
                .farm(farm)
                .temperatureCelsius(readMainValue(payload, "temp"))
                .humidityPercentage(readMainValue(payload, "humidity"))
                .windSpeedKmh(readWindSpeedKmh(payload))
                .rainfallMillimeters(readRainfall(payload))
                .description(readWeatherDescription(payload))
                .iconCode(readWeatherIcon(payload))
                .provider("OpenWeatherMap")
                .recordedAt(LocalDateTime.now())
                .build();

        Weather savedWeather = weatherRepository.save(weather);
        alertService.evaluateWeather(savedWeather);
        return weatherMapper.toResponse(savedWeather);
    }

    @Override
    @Transactional(readOnly = true)
    public List<WeatherForecastResponse> forecast(Long farmId, String userEmail) {
        Farm farm = findOwnedFarmById(farmId, userEmail);
        double latitude = resolveLatitude(farm, null);
        double longitude = resolveLongitude(farm, null);
        Map<String, Object> payload = fetchForecast(latitude, longitude);
        return parseForecast(payload);
    }

    private Map<String, Object> fetchCurrentWeather(double latitude, double longitude) {
        return fetchOpenWeather(latitude, longitude, currentWeatherUrl);
    }

    private Map<String, Object> fetchForecast(double latitude, double longitude) {
        return fetchOpenWeather(latitude, longitude, forecastUrl);
    }

    private Map<String, Object> fetchOpenWeather(double latitude, double longitude, String url) {
        if (apiKey == null || apiKey.isBlank()) {
            throw new WeatherServiceUnavailableException("OpenWeatherMap API key is not configured");
        }

        URI uri = UriComponentsBuilder.fromUriString(url)
                .queryParam("lat", latitude)
                .queryParam("lon", longitude)
                .queryParam("appid", apiKey)
                .queryParam("units", units)
                .queryParam("lang", language)
                .build()
                .toUri();

        try {
            @SuppressWarnings("unchecked")
            Map<String, Object> response = restTemplate.getForObject(uri, Map.class);
            if (response == null || response.isEmpty()) {
                throw new WeatherServiceUnavailableException("OpenWeatherMap returned an empty response");
            }
            return response;
        } catch (RestClientException exception) {
            throw new WeatherServiceUnavailableException("OpenWeatherMap is unavailable", exception);
        }
    }

    private List<WeatherForecastResponse> parseForecast(Map<String, Object> payload) {
        Object list = payload.get("list");
        if (!(list instanceof List<?> items) || items.isEmpty()) {
            throw new WeatherServiceUnavailableException("OpenWeatherMap returned an empty forecast");
        }

        Map<LocalDate, ForecastAccumulator> dailyForecasts = new LinkedHashMap<>();
        for (Object item : items) {
            if (!(item instanceof Map<?, ?> forecastItem)) {
                continue;
            }

            LocalDate date = readForecastDate(forecastItem);
            ForecastAccumulator accumulator =
                    dailyForecasts.computeIfAbsent(date, ignored -> new ForecastAccumulator());
            accumulator.accept(forecastItem);
        }

        return dailyForecasts.entrySet().stream()
                .limit(5)
                .map(entry -> entry.getValue().toResponse(entry.getKey()))
                .toList();
    }

    private LocalDate readForecastDate(Map<?, ?> forecastItem) {
        Object dateText = forecastItem.get("dt_txt");
        if (dateText != null) {
            return LocalDateTime.parse(dateText.toString().replace(" ", "T")).toLocalDate();
        }

        return LocalDate.now();
    }

    private double resolveLatitude(Farm farm, WeatherRequest request) {
        Double latitude = request != null && request.getLatitude() != null
                ? request.getLatitude()
                : farm.getLatitude();
        if (latitude == null) {
            throw new WeatherServiceUnavailableException("Farm latitude is required to refresh weather");
        }
        return latitude;
    }

    private double resolveLongitude(Farm farm, WeatherRequest request) {
        Double longitude = request != null && request.getLongitude() != null
                ? request.getLongitude()
                : farm.getLongitude();
        if (longitude == null) {
            throw new WeatherServiceUnavailableException("Farm longitude is required to refresh weather");
        }
        return longitude;
    }

    private BigDecimal readMainValue(Map<String, Object> payload, String key) {
        Object main = payload.get("main");
        if (main instanceof Map<?, ?> mainValues) {
            return toBigDecimal(mainValues.get(key));
        }
        return BigDecimal.ZERO;
    }

    private BigDecimal readWindSpeedKmh(Map<String, Object> payload) {
        Object wind = payload.get("wind");
        if (wind instanceof Map<?, ?> windValues) {
            return toBigDecimal(windValues.get("speed"))
                    .multiply(METERS_PER_SECOND_TO_KMH)
                    .setScale(2, RoundingMode.HALF_UP);
        }
        return BigDecimal.ZERO;
    }

    private BigDecimal readRainfall(Map<String, Object> payload) {
        Object rain = payload.get("rain");
        if (rain instanceof Map<?, ?> rainValues) {
            Object oneHour = rainValues.get("1h");
            Object threeHours = rainValues.get("3h");
            return toBigDecimal(oneHour != null ? oneHour : threeHours);
        }
        return BigDecimal.ZERO;
    }

    private String readWeatherDescription(Map<String, Object> payload) {
        return readFirstWeatherValue(payload, "description", "Meteo indisponible");
    }

    private String readWeatherIcon(Map<String, Object> payload) {
        return readFirstWeatherValue(payload, "icon", null);
    }

    private String readFirstWeatherValue(Map<String, Object> payload, String key, String fallback) {
        Object weather = payload.get("weather");
        if (weather instanceof List<?> weatherItems && !weatherItems.isEmpty()
                && weatherItems.getFirst() instanceof Map<?, ?> firstWeather) {
            Object value = firstWeather.get(key);
            if (value != null) {
                return value.toString();
            }
        }
        return fallback;
    }

    private BigDecimal toBigDecimal(Object value) {
        if (value instanceof Number number) {
            return BigDecimal.valueOf(number.doubleValue()).setScale(2, RoundingMode.HALF_UP);
        }
        if (value != null) {
            try {
                return new BigDecimal(value.toString()).setScale(2, RoundingMode.HALF_UP);
            } catch (NumberFormatException ignored) {
                return BigDecimal.ZERO;
            }
        }
        return BigDecimal.ZERO;
    }

    private class ForecastAccumulator {

        private BigDecimal minTemperature;
        private BigDecimal maxTemperature;
        private BigDecimal humidityTotal = BigDecimal.ZERO;
        private BigDecimal rainfallTotal = BigDecimal.ZERO;
        private BigDecimal windTotal = BigDecimal.ZERO;
        private String description = "Meteo indisponible";
        private String iconCode;
        private int count;

        void accept(Map<?, ?> forecastItem) {
            Map<String, Object> normalized = normalize(forecastItem);
            BigDecimal temperature = readMainValue(normalized, "temp");
            BigDecimal tempMin = readMainValue(normalized, "temp_min");
            BigDecimal tempMax = readMainValue(normalized, "temp_max");

            minTemperature = min(minTemperature, tempMin.signum() == 0 ? temperature : tempMin);
            maxTemperature = max(maxTemperature, tempMax.signum() == 0 ? temperature : tempMax);
            humidityTotal = humidityTotal.add(readMainValue(normalized, "humidity"));
            rainfallTotal = rainfallTotal.add(readRainfall(normalized));
            windTotal = windTotal.add(readWindSpeedKmh(normalized));

            String itemDescription = readFirstWeatherValue(normalized, "description", null);
            if (itemDescription != null && !itemDescription.isBlank()) {
                description = itemDescription;
            }
            String itemIcon = readFirstWeatherValue(normalized, "icon", null);
            if (itemIcon != null && !itemIcon.isBlank()) {
                iconCode = itemIcon;
            }
            count++;
        }

        WeatherForecastResponse toResponse(LocalDate date) {
            BigDecimal divisor = BigDecimal.valueOf(Math.max(count, 1));
            return WeatherForecastResponse.builder()
                    .date(date)
                    .temperatureMinCelsius(valueOrZero(minTemperature))
                    .temperatureMaxCelsius(valueOrZero(maxTemperature))
                    .humidityPercentage(humidityTotal.divide(divisor, 2, RoundingMode.HALF_UP))
                    .rainfallMillimeters(rainfallTotal.setScale(2, RoundingMode.HALF_UP))
                    .windSpeedKmh(windTotal.divide(divisor, 2, RoundingMode.HALF_UP))
                    .description(description)
                    .iconCode(iconCode)
                    .build();
        }

        private Map<String, Object> normalize(Map<?, ?> source) {
            Map<String, Object> normalized = new LinkedHashMap<>();
            for (Map.Entry<?, ?> entry : source.entrySet()) {
                if (entry.getKey() != null) {
                    normalized.put(entry.getKey().toString(), entry.getValue());
                }
            }
            return normalized;
        }

        private BigDecimal min(BigDecimal current, BigDecimal candidate) {
            if (current == null || candidate.compareTo(current) < 0) {
                return candidate;
            }
            return current;
        }

        private BigDecimal max(BigDecimal current, BigDecimal candidate) {
            if (current == null || candidate.compareTo(current) > 0) {
                return candidate;
            }
            return current;
        }

        private BigDecimal valueOrZero(BigDecimal value) {
            return value == null ? BigDecimal.ZERO : value.setScale(2, RoundingMode.HALF_UP);
        }
    }

    private Farm findFarmById(Long id) {
        return farmRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Farm not found"));
    }

    private Farm findOwnedFarmById(Long id, String userEmail) {
        Farm farm = findFarmById(id);
        if (!farm.getUser().getEmail().equals(userEmail)) {
            throw new AccessDeniedException("Access denied to farm weather");
        }
        return farm;
    }
}
