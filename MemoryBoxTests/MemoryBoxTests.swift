//
//  MemoryBoxTests.swift
//  MemoryBoxTests
//
//  Created by Erdell Maurice on 2/8/26.
//

import Testing
import Foundation
@testable import MemoryBox

struct MemoryBoxTests {

    @Test @MainActor func journalStoreRoundTripsEntries() throws {
        let directory = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("MemoryBoxTests-\(UUID().uuidString)", isDirectory: true)
        let entriesURL = directory.appendingPathComponent("journal-entries.json")
        defer { try? FileManager.default.removeItem(at: directory) }

        let store = JournalStore(entriesURL: entriesURL)
        let entry = JournalEntry(
            date: Date(timeIntervalSince1970: 1_710_000_000),
            title: "Graduation day",
            text: "A day worth holding onto.",
            mood: "Joyful",
            imagePaths: ["file:///photo.jpg"],
            audioPath: "file:///voice.m4a"
        )

        try store.save([entry])

        #expect(store.load() == [entry])
    }

}
