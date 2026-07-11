import Foundation

struct JournalEntry: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var date: Date
    var title: String
    var text: String
    var mood: String
    var imagePaths: [String]
    var audioPath: String?
    var audioPaths: [String]?
    var figurines: [DayFigurine]?
    var weatherSnapshot: WeatherData?
    
    init(
        date: Date,
        title: String = "",
        text: String = "",
        mood: String = "Reflective",
        imagePaths: [String] = [],
        audioPath: String? = nil,
        audioPaths: [String]? = nil,
        figurines: [DayFigurine]? = nil,
        weatherSnapshot: WeatherData? = nil
    ) {
        self.date = date
        self.title = title
        self.text = text
        self.mood = mood
        self.imagePaths = imagePaths
        self.audioPath = audioPath
        self.audioPaths = audioPaths
        self.figurines = figurines
        self.weatherSnapshot = weatherSnapshot
    }

    var savedAudioPaths: [String] {
        audioPaths ?? (audioPath.map { [$0] } ?? [])
    }

    var attachedFigurines: [DayFigurine] {
        figurines ?? []
    }
}
