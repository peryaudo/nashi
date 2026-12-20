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
func probe_SwiftData_Store_delete_unsaved_model(_ r: Recorder) {
    do {
        let schema = Schema([Row.self])
        let config = ModelConfiguration("delete_unsaved_model", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let row = Row(7)
        context.insert(row)
        func observe(_ phase: String) {
            r.record(phase + ".attached", row.modelContext === context)
            r.record(phase + ".deleted", row.isDeleted)
            r.record(phase + ".changes", [context.hasChanges, row.hasChanges])
            r.record(phase + ".arrays", [context.insertedModelsArray.count, context.changedModelsArray.count, context.deletedModelsArray.count])
            r.record(phase + ".listed", [context.insertedModelsArray.contains { $0 === row }, context.changedModelsArray.contains { $0 === row }, context.deletedModelsArray.contains { $0 === row }])
        }
        observe("inserted")
        context.delete(row)
        observe("deleted")
        try context.save()
        observe("saved")
        let reader = ModelContext(container)
        r.record("stored", try reader.fetch(FetchDescriptor<Row>()).map { $0.number })
    } catch {
        let nsError = error as NSError
        r.record("errorType", String(describing: type(of: error)))
        r.record("errorDomain", nsError.domain)
        r.record("errorCode", nsError.code)
    }
}
