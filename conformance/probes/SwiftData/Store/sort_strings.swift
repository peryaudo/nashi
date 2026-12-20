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
func probe_SwiftData_Store_sort_strings(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("sort_strings", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        for (index, label) in ["a", "B", "é", "10", "2"].enumerated() {
            context.insert(Row(index, label))
        }
        try context.save()
        let standard = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.label)])
        let lexical = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.label, comparator: .lexical)])
        r.record("default", try context.fetch(standard).map { $0.label })
        r.record("lexical", try context.fetch(lexical).map { $0.label })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
