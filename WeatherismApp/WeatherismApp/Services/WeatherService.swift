//
//  WeatherService.swift
//  WeatherismApp
//
//  Created by Agustinus Pongoh on 05/08/25.
//

import Foundation

// MARK: - Weather Service Protocol
protocol WeatherServiceProtocol {
    func fetchWeather(for city: String) async throws -> (WeatherResponse, GeocodingResult)
}

// MARK: - Weather Service Implementation
class WeatherService: WeatherServiceProtocol {
    // MARK: - Properties
    private let geocodingBaseURL = "https://geocoding-api.open-meteo.com/v1/search"
    private let weatherBaseURL = "https://api.open-meteo.com/v1/forecast"
    
    // MARK: - Public Methods
    func fetchWeather(for city: String) async throws -> (WeatherResponse, GeocodingResult) {
        // First, get coordinates for the city
        let location = try await geocodeCity(city)
        
        // Then, fetch weather for those coordinates
        let weather = try await fetchWeatherData(
            latitude: location.latitude,
            longitude: location.longitude
        )
        
        return (weather, location)
    }
    
    // MARK: - Private Methods
    private func geocodeCity(_ city: String) async throws -> GeocodingResult {
        guard var urlComponents = URLComponents(string: geocodingBaseURL) else {
            throw NetworkError.invalidURL
        }
        
        urlComponents.queryItems = [
            URLQueryItem(name: "name", value: city),
            URLQueryItem(name: "count", value: "1"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "format", value: "json")
        ]
        
        guard let url = urlComponents.url else {
            throw NetworkError.invalidURL
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        let response = try JSONDecoder().decode(GeocodingResponse.self, from: data)
        
        guard let firstResult = response.results?.first else {
            throw NetworkError.cityNotFound
        }
        
        return firstResult
    }
    
    private func fetchWeatherData(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        guard var urlComponents = URLComponents(string: weatherBaseURL) else {
            throw NetworkError.invalidURL
        }
        
        urlComponents.queryItems = [
            URLQueryItem(name: "latitude", value: String(latitude)),
            URLQueryItem(name: "longitude", value: String(longitude)),
            URLQueryItem(name: "current", value: "temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,wind_direction_10m"),
            URLQueryItem(name: "hourly", value: "temperature_2m,weather_code"),
            URLQueryItem(name: "daily", value: "temperature_2m_max,temperature_2m_min,weather_code"),
            URLQueryItem(name: "timezone", value: "auto"),
            URLQueryItem(name: "forecast_days", value: "7")
        ]
        
        guard let url = urlComponents.url else {
            throw NetworkError.invalidURL
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        
        let weather = try JSONDecoder().decode(WeatherResponse.self, from: data)
        return weather
    }
}
