// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Reading {
    var number: Int
    var label: String
    init(_ number: Int, _ label: String) {
        self.number = number
        self.label = label
    }
}

@MainActor
func probe_SwiftData_Store_context_sequential_updates(_ r: Recorder) {
    do {
        let schema = Schema([Reading.self])
        let config = ModelConfiguration("context_sequential_updates", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        let row = Reading(1, "initial")
        first.insert(row)
        try first.save()
        let descriptor = FetchDescriptor<Reading>(predicate: #Predicate { $0.number == 1 })
        guard let copy = try second.fetch(descriptor).first else {
            r.record("missingInitial", true)
            return
        }
        copy.label = "second"
        try second.save()
        r.record("firstAfterSecondSave", try first.fetch(descriptor).map { $0.label })
        row.number = 2
        try first.save()
        let fresh = ModelContext(container)
        let stored = try fresh.fetch(FetchDescriptor<Reading>(sortBy: [SortDescriptor(\Reading.number)]))
        r.record("numbers", stored.map { $0.number })
        r.record("labels", stored.map { $0.label })
        r.record("sameIdentifier", stored.first?.persistentModelID == row.persistentModelID)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
