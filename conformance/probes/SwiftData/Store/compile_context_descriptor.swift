// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var value: Int = 0
    init() {}
}
@MainActor
func probe_SwiftData_Store_compile_context_descriptor(_ r: Recorder) {
    let check: (ModelContext, Row, PersistentIdentifier, FetchDescriptor<Row>) throws -> Void = { context, row, id, descriptor in
        _ = try context.fetch(descriptor, batchSize: 1)
        _ = try context.fetchCount(descriptor)
        _ = try context.fetchIdentifiers(descriptor)
        _ = try context.fetchIdentifiers(descriptor, batchSize: 1)
        try context.enumerate(descriptor) { _ in }
        _ = context.model(for: id)
        let _: Row? = context.registeredModel(for: id)
        context.delete(row)
        try context.delete(model: Row.self)
        try context.save()
        context.rollback()
        context.processPendingChanges()
        _ = context.insertedModelsArray
        _ = context.changedModelsArray
        _ = context.deletedModelsArray
        _ = context.hasChanges
        context.autosaveEnabled = false
        _ = context.container
        context.undoManager = nil
        _ = ModelContext.willSave
        _ = ModelContext.didSave
        _ = context.debugDescription
        context.author = nil
        _ = context.editingState
        var d = descriptor
        d.predicate = nil
        d.sortBy = []
        d.fetchLimit = 1
        d.fetchOffset = 0
        d.includePendingChanges = true
        d.relationshipKeyPathsForPrefetching = []
        d.propertiesToFetch = []
        _ = d == descriptor
    }
    _ = check
    r.record("compiles", true)
}
