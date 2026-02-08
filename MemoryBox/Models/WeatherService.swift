import Foundation

struct WeatherData: Identifiable {
    var id: UUID = UUID()
    var date: Date
    var condition: String // "Sunny", "Rainy", "Cloudy", "Snowy"
    var temperature: Int // Celsius
}

class WeatherService {
    static let shared = WeatherService()
    
    func getWeather(for date: Date) -> WeatherData {
        // Mock logic to return deterministic weather based on date
        let day = Calendar.current.component(.day, from: date)
        
        let condition: String
        switch day % 4 {
        case 0: condition = "Sunny"
        case 1: condition = "Rainy"
        case 2: condition = "Cloudy"
        default: condition = "Snowy"
        }
        
        return WeatherData(date: date, condition: condition, temperature: 20 + (day % 10))
    }
}
