// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    var label: String?
    init(_ number: Int, _ label: String?) {
        self.number = number
        self.label = label
    }
}

@MainActor
func probe_SwiftData_Store_sort_optional(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("sort_optional", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        for (number, label) in [(1, "B"), (2, nil), (3, "A"), (4, nil)] as [(Int, String?)] {
            context.insert(Row(number, label))
        }
        try context.save()
        for order in [SortOrder.forward, .reverse] {
            let descriptor = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.label, order: order), SortDescriptor(\Row.number)])
            r.record(order == .forward ? "forward" : "reverse", try context.fetch(descriptor).map { $0.number })
        }
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
