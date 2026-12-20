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
func probe_SwiftData_Store_fetch_window(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("fetch_window", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        for (number, label) in [(2, "B"), (1, "D"), (2, "A"), (3, "C"), (1, "E")] {
            context.insert(Row(number, label))
        }
        try context.save()
        var descriptor = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.label)])
        r.record("defaults", [descriptor.fetchLimit, descriptor.fetchOffset])
        for limit in [0, 2, 8] {
            for offset in [0, 1, 5, 7] {
                descriptor.fetchLimit = limit
                descriptor.fetchOffset = offset
                let key = String(limit) + "." + String(offset)
                r.record(key + ".labels", try context.fetch(descriptor).map { $0.label })
                if limit > 0 || offset == 0 {
                    r.record(key + ".count", try context.fetchCount(descriptor))
                }
            }
        }
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
