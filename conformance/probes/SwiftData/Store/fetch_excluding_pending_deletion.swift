// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    init(_ number: Int) { self.number = number }
}

@MainActor
func probe_SwiftData_Store_fetch_excluding_pending_deletion(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("fetch_excluding_pending_deletion", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let removed = Row(1)
        let kept = Row(2)
        context.insert(removed)
        context.insert(kept)
        try context.save()
        let identifier = removed.persistentModelID
        context.delete(removed)
        func observe(_ phase: String) {
            r.record(phase + ".deleted", removed.isDeleted)
            r.record(phase + ".attached", removed.modelContext === context)
            r.record(phase + ".changed", context.hasChanges)
            r.record(phase + ".listed", context.deletedModelsArray.contains { $0 === removed })
        }
        observe("before")
        var descriptor = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)])
        descriptor.includePendingChanges = false
        let rows = try context.fetch(descriptor)
        r.record("numbers", rows.map { $0.number })
        r.record("identity", rows.map { $0 === removed })
        r.record("identifier", rows.map { $0.persistentModelID == identifier })
        r.record("attached", rows.map { $0.modelContext === context })
        r.record("deleted", rows.map { $0.isDeleted })
        observe("after")
        try context.save()
        let reader = ModelContext(container)
        r.record("stored", try reader.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)])).map { $0.number })
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
