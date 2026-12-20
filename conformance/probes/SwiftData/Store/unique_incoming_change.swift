// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    @Attribute(.unique) var code: Int
    var label: String
    init(_ code: Int, _ label: String) { self.code = code; self.label = label }
}

@MainActor
func probe_SwiftData_Store_unique_incoming_change(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("unique_incoming_change", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let original = Row(1, "original")
        context.insert(original)
        try context.save()
        let identifier = original.persistentModelID
        let incoming = Row(1, "replacement")
        context.insert(incoming)
        try context.save()
        func observe(_ phase: String) {
            r.record(phase + ".changes", [context.hasChanges, original.hasChanges, incoming.hasChanges])
            r.record(phase + ".attached", [original.modelContext === context, incoming.modelContext === context])
            r.record(phase + ".deleted", [original.isDeleted, incoming.isDeleted])
            r.record(phase + ".labels", [original.label, incoming.label])
            r.record(phase + ".arrays", [context.insertedModelsArray.count, context.changedModelsArray.count, context.deletedModelsArray.count])
        }
        observe("replacementSaved")
        incoming.label = "later"
        observe("mutation")
        try context.save()
        observe("saved")
        let reader = ModelContext(container)
        let stored = try reader.fetch(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.label)]))
        r.record("storedLabels", stored.map { $0.label })
        r.record("storedIdentity", stored.map { $0.persistentModelID == identifier })
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
