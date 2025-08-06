//
//  ContentView.swift
//  WeatherismApp
//
//  Created by Agustinus Pongoh on 05/08/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = WeatherViewModel()
    @State private var searchText = "Jakarta"
    @State private var showingHourlyForecast = false
    
    var body: some View {
        ZStack {
            // Background gradient
            viewModel.currentWeatherCondition.backgroundGradient
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Search bar
                HStack {
                    TextField("Search for a city...", text: $searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .onSubmit {
                            viewModel.searchWeather(for: searchText)
                        }
                    
                    Button(action: {
                        viewModel.searchWeather(for: searchText)
                    }) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Color.white.opacity(0.3))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.top, 20)
                
                if viewModel.isLoading {
                    // Loading indicator
                    ProgressView("Loading weather data...")
                        .foregroundColor(.white)
                        .padding()
                    
                    Spacer()
                } else if let weather = viewModel.weatherData {
                    // Weather content
                    ScrollView {
                        VStack(spacing: 20) {
                            WeatherView(weather: weather, viewModel: viewModel)
                            
                            // Hourly Forecast Button
                            Button(action: {
                                showingHourlyForecast.toggle()
                            }) {
                                HStack {
                                    Image(systemName: "clock")
                                    Text("View Hourly Forecast")
                                    Image(systemName: showingHourlyForecast ? "chevron.up" : "chevron.down")
                                }
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(15)
                            }
                            .padding(.horizontal)
                            
                            // Hourly Forecast View
                            if showingHourlyForecast {
                                HourlyForecastView(hourlyData: weather.hourly, viewModel: viewModel)
                                    .transition(.asymmetric(
                                        insertion: .move(edge: .top).combined(with: .opacity),
                                        removal: .move(edge: .top).combined(with: .opacity)
                                    ))
                            }
                            
                            // Refresh button
                            Button(action: {
                                viewModel.refreshWeather()
                            }) {
                                HStack {
                                    Image(systemName: "arrow.clockwise")
                                    Text("Refresh")
                                }
                                .foregroundColor(.white)
                                .padding()
                                .background(Color.white.opacity(0.2))
                                .cornerRadius(10)
                            }
                            
                            Spacer(minLength: 50)
                        }
                    }
                } else if let error = viewModel.errorMessage {
                    // Error message
                    VStack(spacing: 20) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                        
                        Text(error)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding()
                        
                        Button("Try Again") {
                            viewModel.errorMessage = nil
                            searchText = ""
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(10)
                    }
                    
                    Spacer()
                } else {
                    // Welcome screen
                    VStack(spacing: 20) {
                        Image(systemName: "cloud.sun.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.white)
                        
                        Text("Welcome to Weatherism")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Search for a city to get started")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding()
                    
                    Spacer()
                }
            }
        }
        .animation(.easeInOut, value: showingHourlyForecast)
        .onAppear {
            // Search for a default city on launch
            viewModel.searchWeather(for: "San Francisco")
        }
    }
}
