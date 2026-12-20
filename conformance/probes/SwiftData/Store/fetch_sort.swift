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
func probe_SwiftData_Store_fetch_sort(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("fetch_sort", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        for (number, label) in [(2, "B"), (1, "D"), (2, "A"), (3, "C"), (1, "E")] {
            context.insert(Row(number, label))
        }
        try context.save()
        for order in [SortOrder.forward, .reverse] {
            let descriptor = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number, order: order), SortDescriptor(\Row.label, order: order)])
            r.record(order == .forward ? "forward" : "reverse", try context.fetch(descriptor).map { $0.label })
        }
        let single = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)])
        r.record("primaryKeys", try context.fetch(single).map { $0.number })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
