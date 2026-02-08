import Foundation
import SwiftUI

@Observable
class JournalViewModel {
    var selectedDate: Date = Date()
    var currentEntry: JournalEntry?
    var currentWeather: WeatherData?
    
    private var entries: [Date: JournalEntry] = [:]
    
    init() {
        // Load initial state or mock data
        self.updateSelection(date: Date())
    }
    
    func updateSelection(date: Date) {
        self.selectedDate = date
        self.currentWeather = WeatherService.shared.getWeather(for: date)
        
        // Retrieve or create entry
        if let entry = entries[Calendar.current.startOfDay(for: date)] {
            self.currentEntry = entry
        } else {
            let newEntry = JournalEntry(date: date)
            self.currentEntry = newEntry
            // In a real app, we might not save it immediately until edited
        }
    }
    
    func saveEntry(_ entry: JournalEntry) {
        entries[Calendar.current.startOfDay(for: entry.date)] = entry
        currentEntry = entry
    }
    
    func addImage(path: String) {
        guard var entry = currentEntry else { return }
        entry.imagePaths.append(path)
        saveEntry(entry)
    }
    
    func updateText(_ text: String) {
        guard var entry = currentEntry else { return }
        entry.text = text
        saveEntry(entry)
    }
}
