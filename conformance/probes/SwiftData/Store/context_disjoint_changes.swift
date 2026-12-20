// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    var label: String
    init(_ number: Int, _ label: String) { self.number = number; self.label = label }
}

@MainActor
func probe_SwiftData_Store_context_disjoint_changes(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("context_disjoint_changes", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let first = ModelContext(container)
        let second = ModelContext(container)
        first.autosaveEnabled = false
        second.autosaveEnabled = false
        let original = Row(1, "original")
        first.insert(original)
        try first.save()
        guard let held = try second.fetch(FetchDescriptor<Row>()).first else {
            r.record("initialMissing", true)
            return
        }
        original.number = 9
        held.label = "second"
        try first.save()
        do {
            try second.save()
            r.record("saved", true)
        } catch {
            let nsError = error as NSError
            r.record("errorType", String(describing: type(of: error)))
            r.record("errorDomain", nsError.domain)
            r.record("errorCode", nsError.code)
        }
        let reader = ModelContext(container)
        let rows = try reader.fetch(FetchDescriptor<Row>())
        r.record("storedNumbers", rows.map { $0.number })
        r.record("storedLabels", rows.map { $0.label })
        r.record("heldNumbers", [original.number, held.number])
        r.record("heldLabels", [original.label, held.label])
    } catch {
        r.record("setupOrFetchError", String(describing: type(of: error)))
    }
}
