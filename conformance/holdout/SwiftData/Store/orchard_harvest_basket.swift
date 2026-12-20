// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    var label: String
    init(_ number: Int, _ label: String) {
        self.number = number
        self.label = label
    }
}

@MainActor
func probe_SwiftData_Store_orchard_harvest_basket(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("orchard_harvest_basket", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        for (number, label) in [(2, "B"), (1, "D"), (2, "A"), (3, "C"), (1, "E")] {
            context.insert(Row(number, label))
        }
        try context.save()
        let target = 1
        let predicate = #Predicate<Row> { $0.number == target }
        let descriptor = FetchDescriptor<Row>(predicate: predicate, sortBy: [SortDescriptor(\Row.label)])
        r.record("saved", try context.fetch(descriptor).map { $0.label })
        context.insert(Row(2, "F"))
        context.insert(Row(4, "G"))
        r.record("pending", try context.fetch(descriptor).map { $0.label })
        let all = try context.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.label)]))
        r.record("evaluated", try all.filter { try predicate.evaluate($0) }.map { $0.label })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
