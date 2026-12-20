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
func probe_SwiftData_Store_transaction_save(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("transaction_save", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        context.insert(Row(1, "before"))
        try context.transaction {
            context.insert(Row(2, "inside"))
        }
        r.record("changes", context.hasChanges)
        let other = ModelContext(container)
        r.record("stored", try other.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)])).map { $0.label })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
