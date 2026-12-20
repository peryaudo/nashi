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
func probe_SwiftData_Store_transaction_throw(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("transaction_throw", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        enum Failure: Error { case stop }
        context.insert(Row(1, "before"))
        do {
            try context.transaction {
                context.insert(Row(2, "inside"))
                throw Failure.stop
            }
        } catch {
            r.record("sameError", error is Failure)
        }
        r.record("changes", context.hasChanges)
        r.record("pending", try context.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)])).map { $0.label })
        let other = ModelContext(container)
        r.record("stored", try other.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)])).map { $0.label })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
