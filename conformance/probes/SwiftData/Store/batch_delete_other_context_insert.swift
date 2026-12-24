// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit

@Model
private final class Row {
    var number: Int
    init(_ number: Int) { self.number = number }
}

@Model
private final class Note {
    var number: Int
    init(_ number: Int) { self.number = number }
}

@MainActor
private func makeContext(_ name: String, _ types: [any PersistentModel.Type]) throws -> (ModelContainer, ModelContext) {
    let schema = Schema(types)
    let config = ModelConfiguration(name, schema: schema, isStoredInMemoryOnly: true)
    let container = try ModelContainer(for: schema, configurations: [config])
    let context = ModelContext(container)
    context.autosaveEnabled = false
    return (container, context)
}

@MainActor
private func attempt(_ r: Recorder, _ key: String, _ body: () throws -> Void) {
    do {
        try body()
        r.record(key + ".threw", false)
    } catch {
        let nsError = error as NSError
        r.record(key + ".threw", true)
        r.record(key + ".errorType", String(describing: type(of: error)))
        r.record(key + ".errorDomain", nsError.domain)
        r.record(key + ".errorCode", nsError.code)
    }
}

@MainActor
private func numbers(_ context: ModelContext, pending: Bool = true) throws -> [Int] {
    var descriptor = FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.number)])
    descriptor.includePendingChanges = pending
    return try context.fetch(descriptor).map { $0.number }
}

@MainActor
private func observe(_ r: Recorder, _ phase: String, _ context: ModelContext, _ held: Row?) throws {
    r.record(phase + ".fetch", try numbers(context))
    r.record(phase + ".stored", try numbers(context, pending: false))
    r.record(phase + ".count", try context.fetchCount(FetchDescriptor<Row>()))
    r.record(phase + ".otherType", try context.fetchCount(FetchDescriptor<Note>()))
    r.record(phase + ".deletedModels", context.deletedModelsArray.count)
    r.record(phase + ".hasChanges", context.hasChanges)
    if let held {
        r.record(phase + ".heldListed", context.deletedModelsArray.contains { $0 === held })
        r.record(phase + ".heldDeleted", held.isDeleted)
        r.record(phase + ".heldAttached", held.modelContext === context)
        r.record(phase + ".heldDetached", held.modelContext == nil)
    }
}

@MainActor
func probe_SwiftData_Store_batch_delete_other_context_insert(_ r: Recorder) {
    do {
        let (container, context) = try makeContext("batch_delete_other_context_insert", [Row.self, Note.self])
        let seeded = [1, 3].map { Row($0) }
        for row in seeded { context.insert(row) }
        context.insert(Note(9))
        try context.save()
        let held: Row? = seeded.last
        let other = ModelContext(container)
        other.autosaveEnabled = false
        r.record("otherInitial", try numbers(other))
        r.record("contextInitial", try numbers(context))
        other.insert(Row(6))
        try other.save()
        try observe(r, "initial", context, held)
        attempt(r, "call") { try context.delete(model: Row.self, where: #Predicate<Row> { $0.number >= 2 }) }
        try observe(r, "called", context, held)
        r.record("called.otherFetch", try numbers(other))
        attempt(r, "save") { try context.save() }
        try observe(r, "saved", context, held)
        r.record("saved.otherFetch", try numbers(other))
        r.record("saved.freshFetch", try numbers(ModelContext(container)))
    } catch {
        r.record("setupOrFetchError", String(describing: type(of: error)))
    }
}
