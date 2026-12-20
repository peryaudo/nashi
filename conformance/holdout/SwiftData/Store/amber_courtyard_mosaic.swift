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
func probe_SwiftData_Store_amber_courtyard_mosaic(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("amber_courtyard_mosaic", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let a = Row(5, "alpha")
        let b = Row(6, "beta")
        context.insert(a)
        context.insert(b)
        try context.save()
        let c = Row(7, "gamma")
        context.insert(c)
        a.label = "changed"
        context.delete(b)
        context.rollback()
        r.record("labels", try context.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)])).map { $0.label })
        r.record("state", [context.hasChanges, a.modelContext === context, b.modelContext === context, c.modelContext == nil])
        r.record("value", a.label)
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
