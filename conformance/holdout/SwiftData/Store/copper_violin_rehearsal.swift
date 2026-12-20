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
func probe_SwiftData_Store_copper_violin_rehearsal(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("copper_violin_rehearsal", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let first = Row(1, "alpha")
        let second = Row(2, "beta")
        let third = Row(2, "gamma")
        for row in [first, second, third] { context.insert(row) }
        try context.save()
        first.number = 2
        second.number = 1
        context.delete(third)
        context.insert(Row(2, "delta"))
        var descriptor = FetchDescriptor<Row>(predicate: #Predicate<Row> { $0.number == 2 }, sortBy: [SortDescriptor(\Row.label)])
        for pending in [true, false] {
            descriptor.includePendingChanges = pending
            let rows = try context.fetch(descriptor)
            r.record(String(pending) + ".labels", rows.map { $0.label })
            r.record(String(pending) + ".numbers", rows.map { $0.number })
        }
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
