package com.farmmind.backend.exception;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ResponseStatus;

@ResponseStatus(HttpStatus.SERVICE_UNAVAILABLE)
public class WeatherServiceUnavailableException extends RuntimeException {

    public WeatherServiceUnavailableException(String message) {
        super(message);
    }

    public WeatherServiceUnavailableException(String message, Throwable cause) {
        super(message, cause);
    }
}
