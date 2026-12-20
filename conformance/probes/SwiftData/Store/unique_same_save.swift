// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    @Attribute(.unique) var number: Int
    var label: String
    init(_ number: Int, _ label: String) {
        self.number = number
        self.label = label
    }
}

@MainActor
func probe_SwiftData_Store_unique_same_save(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("unique_same_save", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        for (code, left, right) in [(1, "A", "B"), (2, "B", "A")] {
            context.insert(Row(code, left))
            context.insert(Row(code, right))
        }
        try context.save()
        let rows = try context.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)]))
        r.record("values", rows.map { $0.label })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
