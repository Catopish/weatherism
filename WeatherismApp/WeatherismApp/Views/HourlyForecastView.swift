//
//  HourlyForecastView.swift
//  WeatherismApp
//
//  Created by Assistant on 06/08/25.
//

import SwiftUI

struct HourlyForecastView: View {
    let hourlyData: HourlyWeather
    let viewModel: WeatherViewModel
    
    // Get the next 24 hours of data
    var next24Hours: [(time: String, temp: Double, hour: String, weatherCode: Int)] {
        let currentHour = Calendar.current.component(.hour, from: Date())
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm"
        let hourFormatter = DateFormatter()
        hourFormatter.dateFormat = "ha"
        
        var hours: [(String, Double, String, Int)] = []
        
        for i in 0..<min(24, hourlyData.time.count) {
            if let date = formatter.date(from: hourlyData.time[i]) {
                let hour = Calendar.current.component(.hour, from: date)
                let displayHour = hourFormatter.string(from: date)
                let weatherCode = hourlyData.weatherCode?[i] ?? 0
                hours.append((hourlyData.time[i], hourlyData.temperature2m[i], displayHour, weatherCode))
            }
        }
        
        return hours
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("24-Hour Forecast")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 15) {
                    ForEach(Array(next24Hours.prefix(24).enumerated()), id: \.offset) { index, hourData in
                        HourlyItemView(
                            hour: index == 0 ? "Now" : hourData.hour,
                            temperature: hourData.temp,
                            weatherIcon: viewModel.weatherIconName(for: hourData.weatherCode),
                            isHighlighted: index < 5 // Highlight next 5 hours
                        )
                    }
                }
                .padding(.horizontal)
            }
            
            // Quick glance at next 1 and 5 hours
            VStack(alignment: .leading, spacing: 10) {
                if next24Hours.count > 1 {
                    QuickGlanceView(
                        title: "In 1 hour",
                        temperature: next24Hours[1].temp,
                        time: next24Hours[1].hour,
                        weatherIcon: viewModel.weatherIconName(for: next24Hours[1].weatherCode),
                        weatherDescription: viewModel.weatherDescription(for: next24Hours[1].weatherCode)
                    )
                }
                
                if next24Hours.count > 5 {
                    QuickGlanceView(
                        title: "In 5 hours",
                        temperature: next24Hours[5].temp,
                        time: next24Hours[5].hour,
                        weatherIcon: viewModel.weatherIconName(for: next24Hours[5].weatherCode),
                        weatherDescription: viewModel.weatherDescription(for: next24Hours[5].weatherCode)
                    )
                }
            }
            .padding(.horizontal)
            .padding(.top, 10)
        }
        .padding(.vertical)
        .background(Color.black.opacity(0.2))
        .cornerRadius(20)
        .padding(.horizontal)
    }
}

struct HourlyItemView: View {
    let hour: String
    let temperature: Double
    let weatherIcon: String
    let isHighlighted: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            Text(hour)
                .font(.caption)
                .foregroundColor(.white)
            
            Image(systemName: weatherIcon)
                .font(.title2)
                .foregroundColor(.white)
            
            Text("\(Int(temperature))°")
                .font(.callout)
                .fontWeight(.semibold)
                .foregroundColor(.white)
        }
        .frame(width: 60, height: 100)
        .background(
            RoundedRectangle(cornerRadius: 30)
                .fill(isHighlighted ? Color.white.opacity(0.3) : Color.white.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 30)
                .stroke(isHighlighted ? Color.white.opacity(0.5) : Color.clear, lineWidth: 2)
        )
    }
}

struct QuickGlanceView: View {
    let title: String
    let temperature: Double
    let time: String
    let weatherIcon: String
    let weatherDescription: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                HStack(spacing: 4) {
                    Text(time)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                    Text("•")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                    Text(weatherDescription)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Image(systemName: weatherIcon)
                    .font(.title2)
                    .foregroundColor(.white)
                
                Text("\(Int(temperature))°C")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }
        }
        .padding()
        .background(Color.white.opacity(0.15))
        .cornerRadius(12)
    }
}

// MARK: - Preview
#Preview {
    let mockHourlyData = HourlyWeather(
        time: [
            "2024-01-01T12:00", "2024-01-01T13:00", "2024-01-01T14:00",
            "2024-01-01T15:00", "2024-01-01T16:00", "2024-01-01T17:00",
            "2024-01-01T18:00", "2024-01-01T19:00", "2024-01-01T20:00"
        ],
        temperature2m: [22.5, 23.0, 24.0, 24.5, 23.5, 22.0, 20.5, 19.0, 18.5],
        weatherCode: [0, 0, 1, 2, 2, 3, 61, 61, 61] // Clear to partly cloudy to rain
    )
    
    return HourlyForecastView(hourlyData: mockHourlyData, viewModel: WeatherViewModel())
        .background(Color.blue.gradient)
}
