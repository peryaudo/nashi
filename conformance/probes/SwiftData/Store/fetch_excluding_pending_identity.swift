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
func probe_SwiftData_Store_fetch_excluding_pending_identity(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let configuration = ModelConfiguration("excluding_pending_identity", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let entering = Row(1, "entering")
        let leaving = Row(2, "leaving")
        let staying = Row(2, "staying")
        for row in [entering, leaving, staying] { context.insert(row) }
        try context.save()
        entering.number = 2
        leaving.number = 1
        staying.label = "changed"
        let originals = [entering, leaving, staying]
        func state(_ key: String) {
            r.record(key + ".numbers", originals.map { $0.number })
            r.record(key + ".labels", originals.map { $0.label })
            r.record(key + ".changed", originals.map { $0.hasChanges })
            r.record(key + ".attached", originals.map { $0.modelContext === context })
            r.record(key + ".contextChanges", context.hasChanges)
            r.record(key + ".listed", originals.map { original in context.changedModelsArray.contains { $0 === original } })
        }
        state("before")
        var descriptor = FetchDescriptor<Row>(predicate: #Predicate<Row> { $0.number == 2 }, sortBy: [SortDescriptor(\Row.label)])
        descriptor.includePendingChanges = false
        let rows = try context.fetch(descriptor)
        r.record("fetchedNumbers", rows.map { $0.number })
        r.record("fetchedLabels", rows.map { $0.label })
        r.record("sameObject", rows.map { row in originals.map { $0 === row } })
        r.record("sameIdentifier", rows.map { row in originals.map { $0.persistentModelID == row.persistentModelID } })
        r.record("fetchedInContext", rows.map { $0.modelContext === context })
        r.record("fetchedDetached", rows.map { $0.modelContext == nil })
        r.record("fetchedChanges", rows.map { $0.hasChanges })
        state("after")
    } catch {
        r.record("error", String(describing: type(of: error)))
    }
}
