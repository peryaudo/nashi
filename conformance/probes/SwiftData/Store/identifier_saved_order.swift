// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    init(_ number: Int) { self.number = number }
}

@MainActor
func probe_SwiftData_Store_identifier_saved_order(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("identifier_saved_order", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let first = Row(7)
        let second = Row(3)
        context.insert(first)
        try context.save()
        context.insert(second)
        try context.save()
        let left = first.persistentModelID
        let right = second.persistentModelID
        r.record("savedComparison", [left < right, left == right, right < left])
        let reader = ModelContext(container)
        let rows = try reader.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)]))
        r.record("identifierOrder", rows.sorted { $0.persistentModelID < $1.persistentModelID }.map { $0.number })
        if let fetched = rows.first(where: { $0.number == 7 }) {
            let identifier = fetched.persistentModelID
            r.record("equalComparison", [left < identifier, left == identifier, identifier < left])
        }
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
