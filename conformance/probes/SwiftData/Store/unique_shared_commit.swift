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
func probe_SwiftData_Store_unique_shared_commit(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("unique_shared_commit", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        for (code, left, right) in [(1, "A", "B"), (2, "B", "A")] {
            context.insert(Row(code, left))
            context.insert(Row(code, right))
        }
        try context.save()
        let reader = ModelContext(container)
        let rows = try reader.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)]))
        r.record("codes", rows.map { $0.number })
        r.record("validValues", rows.allSatisfy { ["A", "B"].contains($0.label) })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
