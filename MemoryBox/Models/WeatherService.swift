import Foundation

struct WeatherData: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var date: Date
    var condition: String // "Sunny", "Rainy", "Cloudy", "Snowy"
    var temperature: Int // Fahrenheit (NWS standard)
    var imageName: String
}

class WeatherService {
    static let shared = WeatherService()
    
    // NWS API requires a User-Agent
    private let userAgent = "MemoryBoxApp (erdell.memorybox@gmail.com)"
    
    func getWeather(for date: Date) async -> WeatherData {
        // Tallassee, FL (Placeholder)
        let lat = 30.4383
        let lon = -84.2807
        
        // Determine if date is in the past (more than 48 hours ago to be safe for NWS cache)
        let twoDaysAgo = Date().addingTimeInterval(-48 * 3600)
        
        do {
            if date < twoDaysAgo {
                print("Fetching Historical Weather from Open-Meteo for \(date)")
                return try await fetchHistoricalWeather(for: date, lat: lat, lon: lon)
            } else {
                print("Fetching Forecast/Current Weather from NWS for \(date)")
                return try await fetchNWSWeather(for: date, lat: lat, lon: lon)
            }
        } catch {
            print("Weather Fetch Error: \(error). Falling back to mock.")
            return getMockWeather(for: date)
        }
    }
    
    // MARK: - National Weather Service (NWS)
    
    private func fetchNWSWeather(for date: Date, lat: Double, lon: Double) async throws -> WeatherData {
        // ... (existing logic)
        let pointURL = URL(string: "https://api.weather.gov/points/\(lat),\(lon)")!
        var pointRequest = URLRequest(url: pointURL)
        pointRequest.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        
        let (pointData, _) = try await URLSession.shared.data(for: pointRequest)
        let pointResponse = try JSONDecoder().decode(NWSPointResponse.self, from: pointData)
        
        let forecastURL = URL(string: pointResponse.properties.forecast)!
        var forecastRequest = URLRequest(url: forecastURL)
        forecastRequest.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        
        let (forecastData, _) = try await URLSession.shared.data(for: forecastRequest)
        let forecastResponse = try JSONDecoder().decode(NWSForecastResponse.self, from: forecastData)
        
        let calendar = Calendar.current
        let periods = forecastResponse.properties.periods
        
        let targetPeriod = periods.first { period in
            guard let startTime = ISO8601DateFormatter().date(from: period.startTime) else { return false }
            return calendar.isDate(startTime, inSameDayAs: date)
        } ?? periods.first!
        
        let condition = mapNWSToCondition(shortForecast: targetPeriod.shortForecast)
        let imageName = mapConditionToImage(condition: condition)
        
        return WeatherData(
            date: date,
            condition: condition,
            temperature: targetPeriod.temperature,
            imageName: imageName
        )
    }
    
    // MARK: - Open-Meteo Historical
    
    private func fetchHistoricalWeather(for date: Date, lat: Double, lon: Double) async throws -> WeatherData {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: date)
        
        let urlString = "https://archive-api.open-meteo.com/v1/archive?latitude=\(lat)&longitude=\(lon)&start_date=\(dateString)&end_date=\(dateString)&daily=weathercode,temperature_2m_max&temperature_unit=fahrenheit&timezone=auto"
        
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
        
        guard let weatherCode = response.daily.weathercode.first,
              let tempMax = response.daily.temperature_2m_max.first else {
            throw URLError(.cannotParseResponse)
        }
        
        let condition = mapWMOCodeToCondition(code: weatherCode)
        let imageName = mapConditionToImage(condition: condition)
        
        return WeatherData(
            date: date,
            condition: condition,
            temperature: Int(tempMax),
            imageName: imageName
        )
    }
    
    // MARK: - Helpers
    
    private func mapNWSToCondition(shortForecast: String) -> String {
        let forecast = shortForecast.lowercased()
        if forecast.contains("sun") || forecast.contains("clear") { return "Sunny" }
        if forecast.contains("cloud") || forecast.contains("overcast") { return "Cloudy" }
        if forecast.contains("rain") || forecast.contains("shower") || forecast.contains("drizzle") || forecast.contains("thunder") { return "Rainy" }
        if forecast.contains("snow") || forecast.contains("ice") || forecast.contains("sleet") { return "Snowy" }
        return "Sunny"
    }
    
    private func mapWMOCodeToCondition(code: Int) -> String {
        switch code {
        case 0: return "Sunny"
        case 1, 2, 3: return "Cloudy"
        case 45, 48: return "Cloudy" // Fog
        case 51, 53, 55, 61, 63, 65, 80, 81, 82: return "Rainy"
        case 71, 73, 75, 77, 85, 86: return "Snowy"
        case 95, 96, 99: return "Rainy" // Thunderstorm
        default: return "Sunny"
        }
    }
    
    private func mapConditionToImage(condition: String) -> String {
        switch condition {
        case "Sunny", "Cloudy": return "SkyCeiling"
        case "Rainy", "Snowy": return "WeatherImage2"
        default: return "SkyCeiling"
        }
    }
    
    private func getMockWeather(for date: Date) -> WeatherData {
        let day = Calendar.current.component(.day, from: date)
        let condition: String
        let imageName: String
        
        switch day % 4 {
        case 0, 2: 
            condition = day % 4 == 0 ? "Sunny" : "Cloudy"
            imageName = "SkyCeiling"
        default: 
            condition = day % 4 == 1 ? "Rainy" : "Snowy"
            imageName = "WeatherImage2"
        }
        
        return WeatherData(date: date, condition: condition, temperature: 68 + (day % 10), imageName: imageName)
    }
}

// MARK: - NWS Decoder Structs

struct NWSPointResponse: Codable {
    let properties: PointProperties
    struct PointProperties: Codable {
        let forecast: String
    }
}

struct NWSForecastResponse: Codable {
    let properties: ForecastProperties
    struct ForecastProperties: Codable {
        let periods: [ForecastPeriod]
    }
}

struct ForecastPeriod: Codable {
    let startTime: String
    let temperature: Int
    let shortForecast: String
}

// MARK: - Open-Meteo Decoder Structs

struct OpenMeteoResponse: Codable {
    let daily: Daily
    struct Daily: Codable {
        let weathercode: [Int]
        let temperature_2m_max: [Double]
    }
}
