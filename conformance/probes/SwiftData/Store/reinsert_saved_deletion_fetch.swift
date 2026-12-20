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
func probe_SwiftData_Store_reinsert_saved_deletion_fetch(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("reinsert_saved_deletion_fetch", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let row = Row(7)
        context.insert(row)
        try context.save()
        let identifier = row.persistentModelID
        context.delete(row)
        try context.save()
        context.insert(row)
        func state(_ phase: String) {
            r.record(phase + ".inserted", context.insertedModelsArray.contains { $0 === row })
            r.record(phase + ".attached", row.modelContext === context)
            r.record(phase + ".deleted", row.isDeleted)
            r.record(phase + ".pending", context.hasChanges)
        }
        state("beforeFetch")
        var descriptor = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)])
        for pending in [true, false] {
            descriptor.includePendingChanges = pending
            let key = String(pending)
            let rows = try context.fetch(descriptor)
            r.record(key + ".values", rows.map { $0.number })
            r.record(key + ".sameObject", rows.map { $0 === row })
            r.record(key + ".sameIdentifier", rows.map { $0.persistentModelID == identifier })
            r.record(key + ".count", try context.fetchCount(descriptor))
            state(key + ".afterFetch")
        }
        try context.save()
        let reader = ModelContext(container)
        let stored = try reader.fetch(FetchDescriptor<Row>())
        r.record("stored", stored.map { $0.number })
        r.record("storedIdentifier", stored.map { $0.persistentModelID == identifier })
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
