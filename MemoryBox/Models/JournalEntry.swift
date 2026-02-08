import Foundation

struct JournalEntry: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var date: Date
    var text: String
    var mood: String // e.g., "Happy", "Sad", "Neutral"
    var imagePaths: [String] // URLs to images
    var audioPath: String? // URL to voice recording
    
    init(date: Date, text: String = "", mood: String = "Neutral", imagePaths: [String] = [], audioPath: String? = nil) {
        self.date = date
        self.text = text
        self.mood = mood
        self.imagePaths = imagePaths
        self.audioPath = audioPath
    }
}
